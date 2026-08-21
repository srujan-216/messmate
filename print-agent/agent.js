/**
 * MessMate print agent.
 *
 * WHY THIS EXISTS
 * The backend now runs on Render, which is Linux in a data centre. The
 * thermal printer is plugged into the mess counter PC by USB. No cloud
 * server can reach a USB port, so something has to run on that PC.
 *
 * This is that something. It is deliberately small: it holds an outbound
 * connection to the backend and prints what it is told to print. It
 * never listens on a port, so there is no firewall rule, no port
 * forwarding and no tunnel -- the connection is made FROM here, the same
 * way a browser connects to a website.
 *
 * Installed once as a Windows service (see install-service.js), it
 * starts with the PC and shows no window. Nobody ever opens a terminal.
 *
 * All the ESC/POS and spooler code below is lifted unchanged from the
 * original backend printService.js, so slips look exactly as they did:
 * ~6cm, centred, double-height token number, auto-cut.
 */

require("dotenv").config();

const { io } = require("socket.io-client");
const { spawn } = require("child_process");
const fs = require("fs/promises");
const os = require("os");
const path = require("path");

const SERVER_URL = process.env.MESSMATE_SERVER;
const AGENT_TOKEN = process.env.AGENT_TOKEN;

const PRINTER_NAME = process.env.PRINTER_NAME || "POS80";
const PRINTING_ENABLED = process.env.PRINTING_ENABLED !== "false";

/** Raw spooler writes. The default, and what makes the slip short. */
const RAW_MODE = process.env.PRINTER_RAW !== "false";

/**
 * Strips the ESC/POS codes and lays the slip out with spaces instead.
 * Only needed on the Out-Printer fallback, where a driver may mangle the
 * control bytes and eject a blank slip. Ignored in raw mode.
 */
const PLAIN_TEXT = !RAW_MODE && process.env.PRINTER_PLAIN_TEXT === "true";

const isWindows = process.platform === "win32";

const log = (...args) =>
  console.log(new Date().toISOString(), ...args);

const logError = (...args) =>
  console.error(new Date().toISOString(), ...args);

if (!SERVER_URL) {
  logError("MESSMATE_SERVER is not set. Copy .env.example to .env first.");
  process.exit(1);
}

if (!AGENT_TOKEN) {
  logError("AGENT_TOKEN is not set. It must match the backend's AGENT_TOKEN.");
  process.exit(1);
}

// ---------------------------------------------------------------
// ESC/POS
// ---------------------------------------------------------------

const ESC = "\x1B";
const GS = "\x1D";

// In plain-text mode every code becomes an empty string, so the same
// slip builder produces a codeless version without branching everywhere.
const code = (value) => (PLAIN_TEXT ? "" : value);

const INIT = code(`${ESC}@`);

const ALIGN_CENTRE = code(`${ESC}a1`);
const ALIGN_LEFT = code(`${ESC}a0`);

const BOLD_ON = code(`${ESC}E1`);
const BOLD_OFF = code(`${ESC}E0`);

const SIZE_NORMAL = code(`${GS}!\x00`);
const SIZE_TALL = code(`${GS}!\x01`);
const SIZE_HUGE = code(`${GS}!\x11`);

/**
 * Feed n lines, then full cut.
 *
 * Three lines, not four. The cutter sits about 12mm above the print
 * head, so a few lines of feed are needed to clear the last text past
 * the blade — but every extra line is paper on the floor.
 */
const cut = (feed = 7) =>
  PLAIN_TEXT
    ? "\n".repeat(feed)
    : `${ESC}d${String.fromCharCode(feed)}${GS}V\x00`;

/** Centre text with spaces, for when the printer will not do it. */
const centre = (text) => {
  if (!PLAIN_TEXT) return text;

  const pad = Math.max(0, Math.floor((COLUMNS - text.length) / 2));
  return " ".repeat(pad) + text;
};

/** 80mm paper is 72mm printable — 48 characters at normal width. */
const COLUMNS = 48;

const rule = (char = "-") => char.repeat(COLUMNS);

// ---------------------------------------------------------------
// SLIP
// ---------------------------------------------------------------

/**
 * The slip a student is handed at the counter.
 *
 * Deliberately minimal — this is a counter token, not a receipt. The
 * token number is the only thing mess staff need to read at a glance, so
 * it gets double width and height and nothing competes with it.
 *
 * Every line here costs about 3mm of paper (6mm for the tall ones).
 * Keep it that way.
 */
const buildSlip = ({
  mealName,
  tokenNumber,
  studentName,
  rollNumber,
  timestamp,
}) => {
  const lines = [];

  lines.push(INIT);
  lines.push(ALIGN_CENTRE);

  lines.push(BOLD_ON);
  lines.push(`${SIZE_TALL}${centre("MESSMATE")}\n`);
  lines.push(SIZE_NORMAL);
  lines.push(BOLD_OFF);
  lines.push(`${centre(`${String(mealName).toUpperCase()} TOKEN`)}\n`);

  lines.push(`${rule()}\n`);

  lines.push(SIZE_HUGE);
  lines.push(BOLD_ON);
  lines.push(`${centre(`TOKEN  ${String(tokenNumber).padStart(3, "0")}`)}\n`);
  lines.push(BOLD_OFF);
  lines.push(SIZE_NORMAL);

  lines.push(`${rule()}\n`);

  if (studentName) {
    lines.push(BOLD_ON);
    lines.push(`${centre(studentName)}\n`);
    lines.push(BOLD_OFF);
  }

  if (rollNumber) lines.push(`${centre(rollNumber)}\n`);
  if (timestamp) lines.push(`${centre(timestamp)}\n`);

  lines.push(ALIGN_LEFT);
  lines.push(cut());

  return lines.join("");
};

const buildTestSlip = () => {
  const lines = [];

  lines.push(INIT);
  lines.push(ALIGN_CENTRE);
  lines.push(BOLD_ON);
  lines.push(`${SIZE_TALL}${centre("MESSMATE")}\n`);
  lines.push(SIZE_NORMAL);
  lines.push(BOLD_OFF);
  lines.push(`${centre("Printer test")}\n`);
  lines.push(`${rule()}\n`);
  lines.push(`${centre("If you can read this,")}\n`);
  lines.push(`${centre("token printing is ready.")}\n`);
  lines.push(`${centre(`Printer: ${PRINTER_NAME}`)}\n`);
  lines.push(`${centre(RAW_MODE ? "(raw ESC/POS)" : "(Out-Printer fallback)")}\n`);
  lines.push(ALIGN_LEFT);
  lines.push(cut());

  return lines.join("");
};

// ---------------------------------------------------------------
// RAW SPOOLER SCRIPT
// ---------------------------------------------------------------

/**
 * PowerShell that P/Invokes winspool.drv and writes the file's bytes to
 * the queue with datatype RAW.
 *
 * RAW tells the spooler to hand the bytes to the device untouched — no
 * driver rendering, no page geometry, no character translation. It is
 * the difference between a 5cm slip and a 28cm one.
 *
 * Written to a .ps1 and run with -File rather than -Command, because
 * inlining C# through -Command is a quoting nightmare.
 */
const rawScript = (printerName, filePath, dllPath) => `
$ErrorActionPreference = 'Stop'

# Add-Type compiles C# from source on every invocation, which costs about
# a second. At lunch, with a scan every second or two, those compiles
# stack up. Compile once to a DLL in temp and load that instead -- a
# cached load is tens of milliseconds.
$dll = '${dllPath.replace(/'/g, "''")}'

if (Test-Path $dll) {
  Add-Type -Path $dll
} else {
Add-Type -OutputAssembly $dll -PassThru -TypeDefinition @'
using System;
using System.IO;
using System.Runtime.InteropServices;

public class MessMateRawPrint {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
  public class DOCINFO {
    [MarshalAs(UnmanagedType.LPWStr)] public string pDocName;
    [MarshalAs(UnmanagedType.LPWStr)] public string pOutputFile;
    [MarshalAs(UnmanagedType.LPWStr)] public string pDataType;
  }

  [DllImport("winspool.drv", CharSet = CharSet.Unicode, SetLastError = true)]
  static extern bool OpenPrinter(string src, out IntPtr handle, IntPtr defaults);

  [DllImport("winspool.drv", SetLastError = true)]
  static extern bool ClosePrinter(IntPtr handle);

  [DllImport("winspool.drv", CharSet = CharSet.Unicode, SetLastError = true)]
  static extern bool StartDocPrinter(IntPtr handle, int level,
    [In, MarshalAs(UnmanagedType.LPStruct)] DOCINFO info);

  [DllImport("winspool.drv", SetLastError = true)]
  static extern bool EndDocPrinter(IntPtr handle);

  [DllImport("winspool.drv", SetLastError = true)]
  static extern bool StartPagePrinter(IntPtr handle);

  [DllImport("winspool.drv", SetLastError = true)]
  static extern bool EndPagePrinter(IntPtr handle);

  [DllImport("winspool.drv", SetLastError = true)]
  static extern bool WritePrinter(IntPtr handle, IntPtr buffer, int count, out int written);

  public static void Send(string printer, string file) {
    byte[] bytes = File.ReadAllBytes(file);

    IntPtr handle;
    if (!OpenPrinter(printer, out handle, IntPtr.Zero)) {
      throw new Exception("InvalidPrinter: could not open '" + printer + "'");
    }

    IntPtr buffer = Marshal.AllocCoTaskMem(bytes.Length);

    try {
      Marshal.Copy(bytes, 0, buffer, bytes.Length);

      DOCINFO info = new DOCINFO();
      info.pDocName = "MessMate Token";
      info.pDataType = "RAW";

      if (!StartDocPrinter(handle, 1, info)) throw new Exception("StartDocPrinter failed");

      try {
        if (!StartPagePrinter(handle)) throw new Exception("StartPagePrinter failed");

        int written;
        if (!WritePrinter(handle, buffer, bytes.Length, out written)) {
          throw new Exception("WritePrinter failed");
        }

        EndPagePrinter(handle);
      } finally {
        EndDocPrinter(handle);
      }
    } finally {
      Marshal.FreeCoTaskMem(buffer);
      ClosePrinter(handle);
    }
  }
}
'@ | Out-Null
}

[MessMateRawPrint]::Send('${printerName.replace(/'/g, "''")}', '${filePath.replace(/'/g, "''")}')
`;

// ---------------------------------------------------------------
// SENDING
// ---------------------------------------------------------------

/**
 * Send a payload to the printer.
 * Resolves to null on success, or an error message.
 *
 * NEVER THROWS. The meal is already redeemed in the database by the time
 * this runs, so a printer fault must not break the redemption response.
 * A failed print is an inconvenience; a failed redemption is a student
 * standing at the counter with no food.
 */
const send = async (payload) => {
  if (!PRINTING_ENABLED) return "Printing is disabled (PRINTING_ENABLED=false).";

  // A single control byte the driver dislikes can blank an entire job, so
  // the fallback path ships nothing but printable ASCII and newlines.
  // Raw mode wants the control bytes intact and must never be stripped.
  if (PLAIN_TEXT) {
    // eslint-disable-next-line no-control-regex
    payload = payload.replace(/[^\x20-\x7E\n]/g, "");
  }

  if (!isWindows) {
    return `Printing needs Windows (server is on ${process.platform}).`;
  }

  let directory;

  try {
    directory = await fs.mkdtemp(path.join(os.tmpdir(), "messmate-"));
    const file = path.join(directory, "slip.bin");

    // latin1 maps each code unit to one byte, so ESC/POS bytes survive
    // the round trip. Anything UTF-8 would re-encode 0x1B-adjacent
    // characters into multi-byte sequences and corrupt the codes.
    await fs.writeFile(file, Buffer.from(payload, "latin1"));

    const result = RAW_MODE
      ? await sendRaw(directory, file)
      : await sendViaOutPrinter(file);

    if (result.code !== 0) {
      return friendly(result.stderr || `exit code ${result.code}`);
    }

    return null;
  } catch (error) {
    return `Could not reach the printer: ${error.message}`;
  } finally {
    if (directory) {
      fs.rm(directory, { recursive: true, force: true }).catch(() => {});
    }
  }
};

/** The good path: RAW bytes straight to the spooler. */
const sendRaw = async (directory, file) => {
  const script = path.join(directory, "print.ps1");

  // Deliberately OUTSIDE the per-job temp dir, which is deleted after
  // each print -- the whole point is that it survives to the next one.
  const dll = path.join(os.tmpdir(), "messmate-rawprint.dll");

  await fs.writeFile(script, rawScript(PRINTER_NAME, file, dll), "utf8");

  // Add-Type compiles C# on each call, which costs about a second.
  // printToken is fire-and-forget so nobody waits on it, but the
  // timeout below is generous enough to cover a cold compile.
  return runPowerShell(
    ["-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File", script],
    15000
  );
};

/**
 * The old path, kept behind PRINTER_RAW=false.
 *
 * Goes through GDI: pads to a full page and ignores ESC/POS. Only worth
 * using if raw ever fails on some other machine's driver stack.
 */
const sendViaOutPrinter = (file) =>
  runPowerShell(
    [
      "-NoProfile",
      "-NonInteractive",
      "-Command",
      `Get-Content -Path '${file.replace(/'/g, "''")}' | Out-Printer -Name '${PRINTER_NAME.replace(/'/g, "''")}'`,
    ],
    10000
  );

const runPowerShell = (args, timeoutMs = 10000) =>
  new Promise((resolve) => {
    const child = spawn("powershell", args, { windowsHide: true });

    let stderr = "";
    let settled = false;

    // A stuck spooler must not hold a request open.
    const timer = setTimeout(() => {
      if (settled) return;
      settled = true;
      child.kill();
      resolve({ code: 1, stderr: `Printer timed out after ${timeoutMs / 1000}s.` });
    }, timeoutMs);

    const finish = (result) => {
      if (settled) return;
      settled = true;
      clearTimeout(timer);
      resolve(result);
    };

    child.stderr.on("data", (chunk) => {
      stderr += chunk.toString();
    });

    child.on("error", (error) => {
      finish({ code: 1, stderr: error.message });
    });

    child.on("close", (code) => {
      finish({ code, stderr: stderr.trim() });
    });
  });

/** PowerShell errors are long. Say the useful part. */
const friendly = (raw) => {
  if (
    raw.includes("not valid") ||
    raw.includes("InvalidPrinter") ||
    raw.includes("could not open")
  ) {
    return `No printer named '${PRINTER_NAME}'. Check Settings > Printers.`;
  }

  if (raw.includes("Access")) {
    return "Windows blocked the print job.";
  }

  if (raw.includes("WritePrinter") || raw.includes("StartDocPrinter")) {
    return "The spooler rejected the job. Is the printer online and out of error state?";
  }

  return raw.split("\n")[0];
};

// ---------------------------------------------------------------
// PUBLIC
// ---------------------------------------------------------------

/**
 * Print a token slip. Fire-and-forget: callers should NOT await this in
 * the redemption path — log the outcome instead.
 */
// ---------------------------------------------------------------
// QUEUE
//
// Slips print ONE AT A TIME, in the order they were requested.
//
// At lunch a scan lands every second or two. Each print spawns a
// PowerShell process; without a queue, ten students in twenty seconds
// means ten overlapping processes fighting over one printer. Three
// things go wrong: slips interleave so token 7 comes out before token 5,
// memory spikes, and the spooler starts refusing jobs.
//
// Serialising costs nothing here, because printing is already
// fire-and-forget -- the student's response was sent long before the
// paper appears. A queued job delays the slip, never the redemption.
// ---------------------------------------------------------------

let printChain = Promise.resolve();
let queueDepth = 0;

/** Beyond this the printer is not keeping up and we stop pretending. */
const MAX_QUEUE = 40;

const enqueue = (job) => {
  if (queueDepth >= MAX_QUEUE) {
    return Promise.resolve(
      `Print queue is full (${MAX_QUEUE} waiting). Slip skipped.`
    );
  }

  queueDepth += 1;

  // Runs the job whether the previous one resolved or rejected.
  const result = printChain.then(job, job);

  // The chain itself must never reject, or one bad slip would drop every
  // slip after it.
  printChain = result.then(
    () => {},
    () => {}
  );

  return result.finally(() => {
    queueDepth -= 1;
  });
};

/** How many slips are waiting, for the admin printer status card. */
const pendingJobs = () => queueDepth;

const printToken = async (details) =>
  enqueue(async () => {
    const started = Date.now();
    const error = await send(buildSlip(details));
    const ms = Date.now() - started;

    if (error) {
      console.error(`[printer] Token ${details.tokenNumber}: ${error}`);
    } else {
      console.log(
        `[printer] Token ${details.tokenNumber} printed in ${ms}ms` +
          (queueDepth > 1 ? ` (${queueDepth - 1} waiting)` : "")
      );
    }

    return error;
  });

const printTest = () => enqueue(() => send(buildTestSlip()));

/** Printer queues on this machine, for the admin UI. */
const listPrinters = async () => {
  if (!isWindows) return [];

  const child = spawn(
    "powershell",
    [
      "-NoProfile",
      "-NonInteractive",
      "-Command",
      "Get-Printer | Select-Object -ExpandProperty Name",
    ],
    { windowsHide: true }
  );

  return new Promise((resolve) => {
    let out = "";

    child.stdout.on("data", (chunk) => {
      out += chunk.toString();
    });

    child.on("error", () => resolve([]));

    child.on("close", () => {
      resolve(
        out
          .split("\n")
          .map((line) => line.trim())
          .filter(Boolean)
      );
    });
  });
};

// ---------------------------------------------------------------
// CONNECTION
//
// The socket is opened FROM this machine to the backend, so the counter
// PC needs no inbound access of any kind. socket.io reconnects on its
// own with backoff, which covers the mess WiFi dropping, the backend
// redeploying, and the PC waking from sleep.
// ---------------------------------------------------------------

const socket = io(SERVER_URL, {
  transports: ["websocket", "polling"],
  auth: { role: "print-agent", token: AGENT_TOKEN },
  reconnection: true,
  reconnectionDelay: 2000,
  reconnectionDelayMax: 30000,
});

socket.on("connect", () => {
  log(`Connected to ${SERVER_URL} as ${socket.id}`);
  log(`Printer: ${PRINTER_NAME} | raw ESC/POS: ${RAW_MODE}`);
});

socket.on("connect_error", (error) => {
  logError(`Connection failed: ${error.message}`);
});

socket.on("disconnect", (reason) => {
  log(`Disconnected (${reason}). Reconnecting...`);
});

/**
 * Print one token slip.
 *
 * The backend waits for the acknowledgement so it knows whether to log a
 * success or a failure, but it never blocks a student's redemption on
 * it -- by the time this arrives the meal is already redeemed.
 */
socket.on("printToken", async (details, ack) => {
  log(`Print request: token ${details && details.tokenNumber}`);

  const error = await printToken(details || {});

  if (typeof ack === "function") {
    ack({ ok: !error, error: error || null });
  }
});

/** Admin "test print" button. */
socket.on("printTest", async (_payload, ack) => {
  log("Test print requested");

  const error = await printTest();

  if (typeof ack === "function") {
    ack({ ok: !error, error: error || null });
  }
});

/** Lets the admin UI show whether the counter PC is online and ready. */
socket.on("printerStatus", async (_payload, ack) => {
  if (typeof ack !== "function") return;

  const printers = await listPrinters();

  ack({
    online: true,
    printerName: PRINTER_NAME,
    printerFound: printers.includes(PRINTER_NAME),
    printers,
    enabled: PRINTING_ENABLED,
    rawMode: RAW_MODE,
    pending: pendingJobs(),
    platform: process.platform,
  });
});

// A crash inside the service would stop all printing silently, so log
// loudly and let the Windows service wrapper restart the process.
process.on("unhandledRejection", (reason) => {
  logError("Unhandled rejection:", reason);
});

process.on("uncaughtException", (error) => {
  logError("Uncaught exception:", error);
  process.exit(1);
});

log("MessMate print agent starting...");

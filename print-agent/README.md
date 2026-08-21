# MessMate Print Agent

Prints token slips on the mess counter's USB thermal printer.

## Why this exists

The MessMate backend runs on Render — Linux, in a data centre. The
printer is plugged into the counter PC by USB. No cloud server can reach
a USB port, so something has to run on that PC.

This is that something. It holds an outbound connection to the backend
and prints what it is told to print. It never listens on a port, so
there is no firewall rule, no port forwarding and no tunnel — the
connection is made *from* the counter PC, the same way a browser
connects to a website.

Installed once as a Windows service, it starts with the PC and shows no
window. Nobody at the counter ever opens a terminal.

---

## What you need first

- Node.js 18 or newer on the counter PC
- The thermal printer installed and working in Windows, visible in
  Devices and Printers (the queue is normally called `POS80`)
- The MessMate backend already deployed on Render

---

## Part 1 — Backend, on Render

Generate a shared secret. Run this anywhere Node is installed:

```
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

Copy the long string it prints. In the Render dashboard, under your
service → Environment, add:

| Key | Value |
| --- | --- |
| `AGENT_TOKEN` | the string you just generated |
| `PRINTING_ENABLED` | `true` |

`AGENT_TOKEN` is the door key for the print agent. Without it, anyone
who found your server could register as the printer and receive every
student's name and token number.

Deploy. The logs should show a warning that no agent is connected — that
is expected until Part 2 is done.

---

## Part 2 — Agent, on the counter PC

Copy this whole `print-agent` folder onto the PC. Somewhere permanent —
`C:\MessMate\print-agent` is a reasonable choice. **Not** the Desktop,
and **not** anywhere inside OneDrive.

Open PowerShell in that folder:

```
npm install
copy .env.example .env
notepad .env
```

Fill in `.env`:

- `MESSMATE_SERVER` — your Render URL, no trailing slash
- `AGENT_TOKEN` — exactly the same string you put in Render
- `PRINTER_NAME` — the queue name from Devices and Printers

Test it in the foreground first:

```
npm start
```

You want to see `Connected to https://...`. Leave it running and press
the test-print button in the admin app; paper should come out. Then stop
it with Ctrl+C.

---

## Part 3 — Install it as a service

Once the foreground test works:

```
npm run install-service
```

Run that PowerShell window **as Administrator** or the install fails.

**Install it from the account that is logged in at the counter.**
Windows printer queues are per-user. A service running as LocalSystem
often cannot see `POS80` at all, and every print then fails silently —
this is the single most common way this setup goes wrong.

Check it in `services.msc`: **MessMate Print Agent**, status Running,
startup type Automatic.

---

## Everyday use

Nothing. The PC boots, the service starts, slips print.

The counter PC must be on and online during meal times, which it is
anyway to display the QR code.

---

## When something is wrong

**No slips at all.** Open the admin printer status card. If it says the
counter PC is offline, check `services.msc` and the logs in the
`daemon` folder inside this directory.

**Slips stopped mid-service.** The backend queues them while the agent
is away and sends them when it reconnects, oldest first. A brief WiFi
drop delays slips; it does not lose them. The queue holds 100 and is
cleared by a backend restart — a lost slip is recoverable, since the
redemption is already saved and the token number is on the admin
display.

**"Printer not found".** The name in `.env` must match Devices and
Printers exactly, including case.

**Slips print but look wrong** — a full page instead of ~6cm, no
double-height number, no auto-cut. Raw ESC/POS is not reaching the
printer. Confirm `PRINTER_RAW=true` in `.env`.

**Changing settings.** Edit `.env`, then restart the service in
`services.msc`. The agent reads its settings at startup.

---

## Removing it

```
npm run uninstall-service
```

As Administrator. The files stay on disk; only the service registration
is removed.

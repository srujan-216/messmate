/**
 * Registers the print agent as a Windows service.
 *
 * Run this ONCE on the mess counter PC, as Administrator. After that the
 * agent starts with Windows, restarts itself if it crashes, and shows no
 * window -- nobody at the counter ever opens a terminal.
 *
 *   node install-service.js
 *
 * IMPORTANT: it runs under the account you install it from, NOT
 * LocalSystem. Windows printer queues are per-user, so a service running
 * as LocalSystem often cannot see POS80 at all and every print silently
 * fails. Install it from the same account that is logged in at the
 * counter and that can see the printer in Devices and Printers.
 */

const path = require("path");
const { Service } = require("node-windows");

const service = new Service({
  name: "MessMate Print Agent",
  description:
    "Prints MessMate meal token slips on the counter thermal printer.",
  script: path.join(__dirname, "agent.js"),

  // Restart on crash, but back off so a misconfigured agent does not
  // spin in a tight loop.
  wait: 2,
  grow: 0.5,
  maxRestarts: 10,

  env: [
    {
      name: "NODE_ENV",
      value: "production",
    },
  ],
});

service.on("install", () => {
  console.log("Installed. Starting the service...");
  service.start();
});

service.on("start", () => {
  console.log("");
  console.log("MessMate Print Agent is running.");
  console.log("");
  console.log("It will now start automatically with Windows.");
  console.log("Logs: " + path.join(__dirname, "daemon"));
  console.log("");
  console.log("Check it in services.msc, or print a test slip from the");
  console.log("admin app to confirm paper comes out.");
});

service.on("alreadyinstalled", () => {
  console.log("The service is already installed.");
  console.log("Run uninstall-service.js first if you want to reinstall it.");
});

service.on("error", (error) => {
  console.error("Service error:", error);
});

console.log("Installing the MessMate Print Agent service...");
console.log("(If this fails, re-run this window as Administrator.)");

service.install();

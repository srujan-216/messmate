/**
 * Removes the Windows service. Run as Administrator.
 *
 *   node uninstall-service.js
 *
 * The files stay on disk -- this only unregisters the service, so you
 * can reinstall with install-service.js afterwards.
 */

const path = require("path");
const { Service } = require("node-windows");

const service = new Service({
  name: "MessMate Print Agent",
  script: path.join(__dirname, "agent.js"),
});

service.on("uninstall", () => {
  console.log("Uninstalled.");
  console.log("Still installed? " + service.exists);
});

service.on("error", (error) => {
  console.error("Service error:", error);
});

console.log("Removing the MessMate Print Agent service...");

service.uninstall();

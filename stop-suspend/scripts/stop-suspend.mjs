import { execFileSync, spawn, spawnSync } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { homedir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const args = process.argv.slice(2);
const action = args[0];

if (!["start", "stop", "status"].includes(action)) {
  console.error("Usage: node stop-suspend.mjs <start|stop|status> [--reason \"<text>\"]");
  process.exit(1);
}

let reason = "stop-suspend active background run";
const reasonIndex = args.indexOf("--reason");
if (reasonIndex !== -1 && args[reasonIndex + 1]) {
  reason = args[reasonIndex + 1];
}

const scriptDir = dirname(fileURLToPath(import.meta.url));
const isWindows = process.platform === "win32";
const isWsl = process.platform === "linux" && Boolean(process.env.WSL_DISTRO_NAME);

if (isWindows || isWsl) {
  const psScriptLocal = join(scriptDir, "stop-suspend.ps1");
  const psScriptPath = isWsl
    ? execFileSync("wslpath", ["-w", psScriptLocal], { encoding: "utf8" }).trim()
    : psScriptLocal;
  const psArgs = [
    "-NoProfile",
    "-ExecutionPolicy",
    "Bypass",
    "-File",
    psScriptPath,
    "-Action",
    action,
  ];
  if (action === "start") {
    psArgs.push("-Reason", reason);
  }
  const result = spawnSync("powershell.exe", psArgs, { stdio: "inherit" });
  process.exit(result.status ?? 1);
}

const stateDir = process.env.XDG_STATE_HOME
  ? join(process.env.XDG_STATE_HOME, "stop-suspend")
  : join(homedir(), ".local", "state", "stop-suspend");
const statePath = join(stateDir, "state.json");

function isAlive(pid) {
  if (!pid || pid <= 0) return false;
  try {
    process.kill(pid, 0);
    return true;
  } catch {
    return false;
  }
}

if (action === "start") {
  mkdirSync(stateDir, { recursive: true });
  if (existsSync(statePath)) {
    const existing = JSON.parse(readFileSync(statePath, "utf8"));
    if (isAlive(existing.pid)) {
      console.log(`stop-suspend active (pid=${existing.pid}, reused existing inhibitor)`);
      process.exit(0);
    }
  }
  const child = spawn(
    "systemd-inhibit",
    ["--what=sleep:idle", "--who=stop-suspend", `--why=${reason}`, "sleep", "infinity"],
    { detached: true, stdio: "ignore" }
  );
  child.unref();
  const state = { pid: child.pid, reason, started_at: new Date().toISOString() };
  writeFileSync(statePath, JSON.stringify(state, null, 2));
  console.log(`stop-suspend active (pid=${child.pid}, systemd-inhibit sleep:idle)`);
  process.exit(0);
}

if (action === "stop") {
  if (!existsSync(statePath)) {
    console.log(`stop-suspend is not active (no state file at ${statePath})`);
    process.exit(0);
  }
  const state = JSON.parse(readFileSync(statePath, "utf8"));
  if (isAlive(state.pid)) {
    process.kill(state.pid, "SIGTERM");
    console.log(`stop-suspend stopped (killed pid ${state.pid})`);
  } else {
    console.log(`stop-suspend stopped (pid ${state.pid} already exited)`);
  }
  rmSync(statePath, { force: true });
  process.exit(0);
}

if (existsSync(statePath)) {
  const state = JSON.parse(readFileSync(statePath, "utf8"));
  const alive = isAlive(state.pid);
  console.log(`stop-suspend: active, inhibitor ${alive ? `running (pid=${state.pid})` : `not running (stale pid=${state.pid})`}`);
  console.log(`Reason: ${state.reason}`);
} else {
  console.log("stop-suspend: inactive");
}

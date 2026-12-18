---
name: stop-suspend
description: Use stop suspend. Use only when stop suspend is mentioned in the prompt.
---

# Stop suspend

Keep the machine from suspending or hibernating during a long run while letting the display turn off and lock normally.

Run `node <skill-dir>/scripts/stop-suspend.mjs <start|status|stop> [--reason "<text>"]`.

## How it works

On Windows and WSL, `start` handles Modern Standby (S0ix) on both AC and battery in two layers:

1. **Power plan timeouts.** Saves the active scheme's `STANDBYIDLE` and `HIBERNATEIDLE` AC/DC timeouts to `$XDG_STATE_HOME/stop-suspend/state.json` (never clobbering an existing backup), sets both to `0`, and leaves `VIDEOIDLE` untouched so the screen still turns off and locks.
2. **Kernel wake lock.** Starts a hidden background PowerShell daemon (`scripts/keep-awake.ps1`) holding `PowerRequestSystemRequired`, `PowerRequestExecutionRequired`, and `SetThreadExecutionState(ES_CONTINUOUS | ES_SYSTEM_REQUIRED)` without `ES_DISPLAY_REQUIRED`, and confirms both kernel requests succeeded.

On native Linux, it runs a detached `systemd-inhibit --what=sleep:idle` process and tracks its PID in the same state file.

## Lifecycle

- Run `start` with a short `--reason` naming the task and report the backed-up timers, daemon PID, and untouched display-off timer.
- Keep it active until the user asks to remove it or the task finishes.
- Run `stop` when done and confirm the daemon is gone and the exact original sleep and hibernate timers are restored.

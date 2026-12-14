# Driving a browser from WSL

Use when `WSL_DISTRO_NAME` is set and verification needs a browser or desktop window (CLI/TUI/HTTP runs natively in WSL). Proven for Chromium over CDP; Windows rules still apply to other windows.

## Route and Windows rules

Run the browser on Windows; keep builds, servers, CLIs, and drive scripts in WSL (avoids `.wslconfig` memory caps and WSLg focus theft). Windows browsers reach WSL `127.0.0.1` via `http://localhost:<port>`.

- **Isolated profile:** dedicated `--user-data-dir`. Never connect to, stop, or read `DevToolsActivePort` from the user's browser.
- **Storage:** put profiles, unpacked extensions, and downloads under `%LOCALAPPDATA%\<skill>\` (`wslpath "$(cmd.exe /d /c 'echo %LOCALAPPDATA%' | tr -d '\r')"`). Profiles on `\\wsl.localhost` fail with `LockFileEx: Incorrect function` / `database is locked`.
- **Cwd and paths:** run `cmd.exe`, `powershell.exe`, `reg.exe` from `/mnt/c`. Convert paths sent to Windows (uploads, `--load-extension`) via `wslpath -w`; read outputs via `/mnt/c`.

## CDP

WSL NAT cannot reach Windows `127.0.0.1`. Launch with `--remote-debugging-port=0`, parse `DevTools listening`, and relay via [`../scripts/cdp-relay.mjs`](../scripts/cdp-relay.mjs):

```bash
node scripts/cdp-relay.mjs <windows-port> <local-port> &
```

Each connection spawns `powershell.exe` (~1s); reuse connections across commands.

## Focus

Pick the first mode allowed:
1. **Headless** (default).
2. **Hidden desktop** via [`../scripts/hidden-desktop.ps1`](../scripts/hidden-desktop.ps1) when headless fails (Windows Xvfb equivalent; prints Windows PID):
   ```bash
   (cd /mnt/c && powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass \
     -File "$(wslpath -w scripts/hidden-desktop.ps1)" <desktop-name> "$(printf '%s' "$command_line" | base64 -w0)")
   ```
3. **Visible**, only for human steps; warn the user first.

## Sign-in

Copy from the user's Windows profile into the skill profile: `Local State`, `Preferences`, `Secure Preferences`, `Network`, `Local Storage`, `Session Storage`, and site IndexedDB folders. Running browsers lock cookies: ask the user to close theirs, copy, then tell them to reopen. If open at launch, reuse the last copy and warn it may be stale.

## Native messaging

Register under `HKCU\Software\Chromium\NativeMessagingHosts\<name>` pointing to a `.bat` running `wsl.exe -d $WSL_DISTRO_NAME -e node <host>`. Gate it so the user's browser ignores it:

```bat
if not defined <APP>_IPC_PATH exit /b 1
```

Pass via `WSLENV=<APP>_IPC_PATH` (never `/u`, which drops it).

## Cleanup and generated files

Close via CDP `Browser.close`; fallback `taskkill.exe` matching only the skill's profile path (never all `chrome.exe`). Stop relay, delete registry key and downloads, keep profile.

Generated skills keep uniform commands/session vars (branching on `WSL_DISTRO_NAME`), place Windows helpers in `scripts/wsl.sh`, document paths/sign-in/failures in sibling `wsl.md` (linked in one line from `SKILL.md`), and copy `cdp-relay.mjs` / `hidden-desktop.ps1` if used.

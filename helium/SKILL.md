---
name: helium
description: Drive the user's real Helium browser through the browse CLI (OpenCode Browse). Prefer T3's preview browser (preview_*) first; use this skill when preview is absent or insufficient, or when a task needs the user's existing logins, real browser session, or a human handoff.
---

# Helium

The `browse` CLI drives the user's real Helium browser through the OpenCode Browse extension and its local Windows relay at `http://127.0.0.1:19988`. Tabs open in collapsed background groups without stealing focus or asking for connection approval.

## Browser choice

Pick in this order:

1. **T3 preview browser (`preview_*`)** whenever it is available and fits the task.
2. **`browse` CLI** when preview is absent or insufficient, or when the task needs the user's existing logins, real browser state, or a human handoff.

## Core loop

Run `browse status` first if unsure whether the extension is connected. When disconnected or unpaired, stop and report its `nextStep` to the user instead of retrying.

```bash
browse status                                    # check relay, extension, and open agent tabs
browse navigate <url> --group=<name>             # open a background tab; returns JSON with tab id
browse snapshot --tab=<id>                       # compact outline with refs (e12), iframes included
browse snapshot --tab=<id> --within=body         # include content outside <main> or an open modal
browse click e12 --tab=<id>                      # click a ref; fails fast if another element covers it
browse fill e5 --value="text" --tab=<id>         # replace field text with trusted input
browse select e8 --values="Label" --tab=<id>     # native <select>; for custom dropdowns click then click option
browse press Enter --tab=<id>                    # send a key press
browse dialog accept --tab=<id>                  # or dismiss; answers alert, confirm, or prompt
browse eval '<js>' --tab=<id>                    # run JavaScript in the page and return JSON
browse screenshot --tab=<id>                     # capture viewport; prints saved image path
browse handoff "<message>" --tab=<id>            # pause for login, 2FA, captcha, or payment; waits for Continue
browse tabs                                      # list agent tabs and user-lent tabs
browse tabs close --tab=<id>                     # close a tab when done, or --group=<name> for the whole group
```

Batch multi-step flows in one call with `browse execute`:

```bash
browse execute --tab=<id> 'await ref("e12").click(); return await snapshot();'
```

Inside `execute`, Playwright-style `page`, `snapshot()`, `ref("e12")`, `handoff()`, `state`, and `browse.<tool>()` are available. Run `browse tools` or `browse <tool> --help` for `wait_for`, `network`, `console`, `recording`, `emulate`, and extra flags.

## Rules and gotchas

- **Pass tool options with `=`.** Use `--group=work`, `--within=body`, `--value="hi"`, or `--json '<object>'`. Space-separated `--flag value` fails on tool-specific options in `browse`.
- **Re-snapshot after state changes.** Refs come from the latest snapshot and invalidate on navigation. Always re-snapshot after `handoff` returns.
- **Uploads only read from Windows `%TEMP%`.** `browse upload` reads paths inside `C:\Users\arnab\AppData\Local\Temp` (`/mnt/c/Users/arnab/AppData/Local/Temp` from WSL). Copy files outside that folder into `%TEMP%` first and pass the Windows path (`wslpath -w` from WSL), or pass inline base64 through `--json` up to 10 MB.
- **Stay in your own tabs.** Act only on tab ids you opened or tabs the user lent via the toolbar button (`browse tabs`). Close every tab you opened when finished.
- **WSL shares the Windows relay.** On WSL, `~/.local/bin/browse` wraps `browse.exe` on Windows so WSL and Windows agents share one relay and one paired Helium browser.

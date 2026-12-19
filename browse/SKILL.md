---
name: browse
description: Drive the user's real browser (Ardia) via the browse CLI (OpenCode Browse). Prefer T3 preview_* first; use when preview is absent/insufficient or a task needs existing logins, real browser state, or human handoff.
---

# Browse

`browse` drives the user's real browser via the OpenCode Browse extension and Windows relay (`http://127.0.0.1:19988`). Tabs open in collapsed background groups without stealing focus.

## Browsers

- **Ardia** is the default and preferred browser. It is Helium-based (Chromium), installed at `C:\Users\arnab\AppData\Local\Programs\Ardia\Ardia.exe`. Because it is Helium-based, browse labels it `helium-this-computer-2` ("Helium on this computer"). That id is Ardia.
- **Helium** (`helium-this-computer`) is the old browser, still paired. Use it only when the user names it, via `navigate --browser=helium-this-computer`.

Run `browse status` if unsure of connection; if disconnected/unpaired, stop and report `nextStep` (do not retry).

## Commands

Pass `--tab=<id>` to tab commands. Tool options MUST use `=` (`--group=work`, `--within=body`, `--value="hi"`, or `--json '<obj>'`; space-separated flags fail):

- `browse status` / `browse tabs` / `browse tabs close --tab=<id>` (or `--group=<name>`)
- `browse navigate <url> --group=<name>` (returns JSON tab id)
- `browse snapshot --tab=<id>` (refs like `e12`, includes iframes; `--within=body` for modals/outside `<main>`)
- `browse click e12` (fails fast if covered), `fill e5 --value="text"`, `select e8 --values="Label"` (native `<select>`; custom: click then click option), `press Enter`
- `browse dialog accept|dismiss`, `eval '<js>'`, `screenshot` (prints path)
- `browse handoff "<msg>"` (pauses for login/2FA/captcha/payment until Continue)
- `browse execute --tab=<id> 'await ref("e12").click(); return await snapshot();'` (has `page`, `snapshot()`, `ref()`, `handoff()`, `state`, `browse.<tool>()`)

Run `browse tools` or `browse <tool> --help` for `wait_for`, `network`, `console`, `recording`, `emulate`.

## Gotchas

- **Re-snapshot** after state changes, navigation, and `handoff`.
- **Uploads:** `browse upload` only reads Windows `%TEMP%` (`C:\Users\arnab\AppData\Local\Temp`; `/mnt/c/...` from WSL). Copy files there and pass the Windows path (`wslpath -w`), or send base64 via `--json` (<=10 MB).
- **Tab hygiene:** act only on tabs you opened or user-lent tabs (`browse tabs`); close opened tabs when done.
- **WSL:** `~/.local/bin/browse` wraps Windows `browse.exe` on the same relay.

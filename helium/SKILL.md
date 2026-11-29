---
name: helium
description: Drive a real, non-headless Helium browser over DevTools from Linux, WSL or Windows, either as a fresh isolated instance (default) or attached to the user's own Helium. Prefer T3's preview browser (`preview_*`) first; use Helium when preview is absent or insufficient, or when a task needs a real browser, the user's existing logins, or a page handed to the user.
---

# Helium

`scripts/helium.mjs` in this skill's folder drives Helium over DevTools as a real, non-headless browser (useful when captchas reject headless browsers or a page must be shown to the user). From WSL it reaches Windows Helium through a PowerShell relay.

## Browser choice

Pick in this order:

1. **T3 preview browser (`preview_*`)** - first choice whenever it is available and fits the task.
2. **Isolated Helium (`node $H start`)** - default when using this skill. Spins up a dedicated Helium with a temporary profile and closes it on `stop`. Needs no approval and runs unattended, without disturbing the user's browser.
3. **User's running Helium (`node $H start --user`)** - last resort. Attaches to the user's own profile with their logins, in minimized windows kept apart from their tabs. Because Helium prompts the user to approve every new connection and the user is not always at the keyboard, use `--user` only when the task strictly needs their existing logins or their own browser session.

## Commands

`start` holds one DevTools connection in a background daemon until `stop`. Each tab you `open` gets its own minimized window, and in `--user` mode commands act only on tabs opened by that connection, never on the user's. Every command prints one JSON line. The commands here are bash; on Windows, run them in Git Bash.

```bash
H=<this skill's folder>/scripts/helium.mjs
node $H start                 # spin up an isolated Helium with a temporary profile (unattended, no approval prompt)
node $H start --user          # attach to the user's Helium, opening it if closed; waits up to 2 minutes for approval, and after 3 seconds shows a desktop notification and raises Helium
node $H open <url>            # new tab, becomes current
node $H snapshot              # page text plus numbered visible elements, shadow DOM included; scoped to an open modal, --all for the whole page
node $H click <ref>           # prints dialog: true when a modal is open after the click
node $H fill <ref> <text>     # replaces the field's text, prints the value it now holds; a month input takes 2027-07
node $H select <ref> <label>  # native <select> only; for custom dropdowns click, snapshot, click the option
node $H upload <ref> <file>   # file inputs show in snapshots even when hidden
node $H press Enter           # also Tab, Escape, ArrowDown, ArrowUp, Backspace
node $H tabs                  # a link that opens a new tab lands here; switch with: node $H use <id>
node $H goto <url>
node $H eval '<js>'           # read what a snapshot misses, such as an iframe's src
node $H dialog accept         # or dismiss; answers a page's alert, confirm or prompt, which fails every other command with its text until answered
node $H shot                  # screenshot path, for showing the user
node $H show                  # bring the current tab's window up for the user; hide minimizes it again
node $H close
node $H stop                  # in isolated mode, close Helium and delete its temporary profile; in --user mode, close every tab this connection opened and leave Helium open
```

When `start` fails, do no browser work and report its error, such as an unapproved connection or remote debugging turned off.

Refs come from the latest snapshot. Take a new one after every click that changes the page. A typeahead field, such as a city, wants you to fill it, snapshot, and click a suggestion. Snapshots reach into same-origin iframes. When a form sits in a cross-origin iframe, `eval` its `src` and `goto` it.

By default one daemon serves the whole machine, so concurrent runs share tabs and `stop` ends the shared session. Set `HELIUM_SESSION=<name>` to run an isolated session alongside another run without colliding.

## Setup

Helium is expected at `/opt/helium/helium` on Linux or under `%LOCALAPPDATA%\imput\Helium` on Windows and WSL; set `HELIUM_BROWSER` when it lives elsewhere. `--user` mode also needs remote debugging on at `chrome://inspect/#remote-debugging`, and honors `HELIUM_USER_DATA` when the user data folder lives elsewhere. State, logs and screenshots go in `~/.local/state/helium/`.

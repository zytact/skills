---
name: computer-use-linux
description: Drive the Linux GNOME desktop via computer-use-linux tools. Load before the first computer-use-linux call.
---

# computer-use-linux

Ignore any `computer-use` skill referencing `mcp__computer-use__*` (Claude Desktop only); use these tools instead.

## Loop

One action, then look:

1. Launch apps via `systemd-run --user --collect --quiet <app>` (no launch tool; GNOME overview typing is unreliable).
2. Find `window_id` via `list_windows` and pass it to every subsequent call.
3. Inspect with `get_app_state` scoped to `window_id` or `wm_class` (unscoped floods context).
4. Act with `screenshot_after: "window"`.
5. Check the returned screenshot before the next action (`ok: true` only means input was sent). If unchanged, look once more before retrying. Done when the last look matches the requested state.

## Input rules

- **Keyboard first:** in Files, `ctrl+l` + full path + `enter` opens a folder; scroll GTK views with `pagedown`/`pageup`/`home`/`end` (mouse wheel fails).
- **Click by `element_index`** when `actions` is non-empty, or `actions` is empty with non-zero `bounds` (Firefox, Chromium). Re-run `get_app_state` after any UI change before reusing indices.
- **Click by coordinates** when `actions` is empty and `bounds` is `0,0` (GTK4 rows/sidebars like Files, Text Editor, Calculator), or when the tree is flat (Qt/KDE). Pass `window_id`, `x`, `y`, `relative: true` for window screenshots (divide by `scale` if not 1). Without `relative: true`, coordinates are full-screen even with `window_id`.
- **Overview:** if GNOME Activities overview is open, press `escape` first; clicks miss while it is open.
- **Waiting:** use `screenshot_after` or another look (no `setTimeout` in code-mode).

## When it breaks

Leave every `computer-use-linux` process running (the harness owns it; killing disconnects tools). If tools are missing, stop and tell the user.

Run `computer-use-linux doctor | jq .readiness` to check state. A portal timeout on `screenshot` means a GNOME permission prompt is open; ask the user to click Allow, then retry.

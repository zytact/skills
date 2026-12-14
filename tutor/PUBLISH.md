# Publish

Publishes a vault as one Postplan HTML page, always rebuilt from the vault (never hand-edited).

## Steps

1. **Build.** Run `node .site/build.mjs` from vault root to write `.site/<vault-name>.html`. Write the builder there first if missing (keep it in the vault, not scratch).
2. **Verify in browser** at desktop and phone width: open a lesson, unfold a question, and run every exercise to its graded result.
3. **Upload.** Follow `postplan`: first run `npx postplan upload .site/<vault-name>.html` and save draft id + URL in `NOTES.md`; later runs use `--draft <draft-id>`. If API key is missing, ask user to run `npx postplan auth login`.

Done when the user has the URL and step 2 passed on the uploaded version.

## Builder spec

Single Node script (`.site/package.json` with `marked` only) emitting one self-contained page:
- **Contents.** "Start here" from `INDEX.md`, lessons in order, reference notes, exercises, with a collapsible mobile menu.
- **Obsidian.** `[!question]-` -> `<details>`, other callouts -> styled blocks, `[[wiki-links]]` -> in-page anchors.
- **Renderers.** `mermaid` and `katex` via CDN; exercises inlined in isolated `<iframe srcdoc>`.
- **Design.** Follow `html-communication` (visuals, light/dark T3 Chat theme via `prefers-color-scheme`, timestamp), outputting to `.site/<vault-name>.html`.

Extend the builder when new content types appear; never patch output HTML.

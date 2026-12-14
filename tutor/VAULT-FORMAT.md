# Vault format

One Obsidian vault per mission, created on session one.

## Layout

```
MISSION.md  RESOURCES.md  GLOSSARY.md  INDEX.md  NOTES.md  PROGRESS.md
lessons/0001-dash-case-name.md
reference/dash-case-name.md
exercises/       # interactive HTML visuals and drills
attachments/     # user-supplied images/diagrams
.obsidian/       # vault config, committed
```

Create folders lazily.

## Setup

1. Create `$TEACH_HOME/<dash-case-topic>/`.
2. Write `MISSION.md` (interview first if unclear), `INDEX.md` (planned lessons in order), and empty `PROGRESS.md` ([PROGRESS-FORMAT.md](./PROGRESS-FORMAT.md)).
3. Write `.obsidian/app.json` (no community plugins or CSS snippets unless asked):

```json
{
  "attachmentFolderPath": "attachments",
  "newLinkFormat": "shortest",
  "useMarkdownLinks": false,
  "alwaysUpdateLinks": true
}
```

4. Tell the user to open the folder in Obsidian (**Open folder as vault**; download at https://obsidian.md/download).

**Adopting an existing vault** (`.obsidian/` present, no `MISSION.md`): add teaching files alongside without reorganizing, renaming, or restyling. Read `.obsidian/app.json` instead of overwriting, ask before edits, and match `useMarkdownLinks` if enabled.

## Syntax

- **Links.** Use `[[wiki-links]]` (`[[note]]`, `[[note|label]]`, `[[note#Heading]]`, `![[note#Heading]]` to embed shared reference blocks). External citations use standard Markdown links.
- **Callouts.** `> [!type]` (`-` folded, `+` expanded): `[!question]-` retrieval prompts, `[!tip]` key win, `[!warning]` misconception, `[!quote]` cited verbatim source, `[!example]` worked example. Use sparingly.
- **Diagrams and math.** Small phone-readable `mermaid` blocks (no hardcoded colors); inline `$E = mc^2$` and block `$$...$$` MathJax.
- **Tasks.** `- [ ]` checkboxes for real-world practice steps.
- **Frontmatter.** Minimal YAML on lessons and references (`tags: [lesson]` or `[reference]`, `created: YYYY-MM-DD`). Add topic tags only when vaults grow large.
- **Exercises.** One self-contained, phone-width HTML file per visual/drill in `./exercises/` (no build step or external deps), linked via standard Markdown: `[Open drill](exercises/0004-interval-drill.html)`.

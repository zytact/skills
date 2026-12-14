---
name: vendor-repo
description: Add or update an external Git repo as a squashed subtree under .repos/, inspect it, and document it in AGENTS.md/CLAUDE.md as agent reference material. Use when asked to vendor a repo, add a reference repo, or subtree a dependency for agent reference.
---

# Vendor reference repo

Add an external Git repo under `.repos/` as read-only agent reference material using `git subtree` (never `git submodule`).

## Inputs

Git repo URL, optional branch/tag/commit (infer default branch if omitted), and optional kebab-case name under `.repos/<name>`.

## Process

1. Verify cwd is a Git repo and choose `.repos/<name>`.
2. Add with `--squash` (unless user asks for full history), or pull if `.repos/<name>` already exists:

```sh
git subtree add --prefix=.repos/<name> <repo-url> <branch-or-ref> --squash
# update existing:
git subtree pull --prefix=.repos/<name> <repo-url> <branch-or-ref> --squash
```

3. Inspect `README.md`, `docs/`, package manifests, examples, tests, and agent docs (`AGENTS.md`, `CLAUDE.md`, `LLMS.md`). Note the domain, concrete read triggers (never vague "when needed"), and first-read files.
4. Update every existing `AGENTS.md` and `CLAUDE.md` (or create `AGENTS.md` if neither exists). Refresh existing entries on re-runs without duplicating sections or overwriting user guidance.
5. Configure editor exclusions below.
6. Report: repo added/updated, path, ref, what it is for, updated instruction files, and first-read files.

## Agent instruction section

Add or update this section:

```markdown
## Vendored repositories

External repos under `.repos/` are read-only reference material.

- Prefer vendored source over guesses or web search for related dependencies.
- Do not edit `.repos/` unless explicitly asked, import from it, or treat it as app source.
- Read any vendored `AGENTS.md`, `CLAUDE.md`, or `LLMS.md` first when relevant.

Vendored references:
- `.repos/<name>`: <short description>. Read when <specific trigger>. Start with <important files>.
```

Example: ``- `.repos/effect`: Effect source. Read when writing or reviewing Effect APIs, schemas, layers, streams, errors, or tests. Start with `LLMS.md`, `README.md`, examples, and tests.``

## Editor configuration

### VS Code (`.vscode/settings.json`)

```json
{
  "js/ts.preferences.autoImportFileExcludePatterns": [".repos/**"],
  "files.exclude": { ".repos/**": true },
  "files.watcherExclude": { ".repos/**": true },
  "search.exclude": { ".repos/**": true }
}
```

### Zed (`.zed/settings.json`)

```json
{
  "file_scan_exclusions": [".repos/**"],
  "lsp": {
    "vtsls": { "initialization_options": { "preferences": { "autoImportFileExcludePatterns": [".repos/**"] } } },
    "typescript-language-server": { "initialization_options": { "preferences": { "autoImportFileExcludePatterns": [".repos/**"] } } }
  }
}
```

`file_scan_exclusions` covers file tree, search, and watcher and overrides Zed's defaults, so include Zed's default entries alongside `.repos/**`.

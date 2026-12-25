---
name: file-pr
description: File a concise pull request. Use when asked to file, open, or create a PR.
---

# File PR

- Check for an existing PR on this branch; review diff against `origin/main` or `origin/master`.
- Aim under 600 changed lines. If larger and cleanly splittable into standalone parts, stack via `gh-stack` (never split just for line count).
- Match repo title conventions (recent merged PRs/git log) and state why it matters:
  - BAD: `perf (server): negotiate permessage-deflate on the websocket`
  - GOOD: `perf(server): cut websocket frame size by 70%+ with gzipping`
- Follow `.github/PULL_REQUEST_TEMPLATE.md` (or `.github/PULL_REQUEST_TEMPLATE/`) if present. Otherwise lead with the user's problem, then brief fix (no implementation inventory):
  - BAD: `Removed workspace carry-over from every "new thread" entry point and deleted buildContextualThreadOptions and seed-context helpers.`
  - GOOD: `My "new worktree" default was ignored on existing worktrees. Now preferences always apply.`
- Attach before/after videos (`.mp4` preferred; `.webm` and `.mov` also render inline) and screenshots via `gh pr create --attach` / `gh pr edit --attach` (never commit media). Keep video clips tight and under GitHub's upload limit (10 MB free repos, 100 MB paid orgs). Open the PR to confirm media renders (local paths fail). If blocked, name the blocker in PR and report.
- Include a concise `## Merge readiness` section when a `merge-readiness` assessment was run, written in plain engineering prose with no internal agent jargon.
- Add `Closes #<n>` for closed issues. Open a regular PR (not draft) for review bots, except in work repos (below); babysit if asked.
- **Work repo check:** normalize `git remote get-url origin` (strip scheme, `git@`, and `.git`, replace `:` with `/` to get `host/org/repo`) against `${AGENT_REPOS_DIR:-~/.local/share/agent-repos}/work.json` (`orgs` as `host/org`, `repos` as `host/org/repo`). When matched, open every PR as a draft (`gh pr create --draft`). If not already approved in this turn, first show the draft title, body (with `## Merge readiness`), and media in chat and wait for user approval before creating the PR.

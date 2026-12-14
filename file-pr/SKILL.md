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
- Lead with the user's problem, then brief fix (no implementation inventory):
  - BAD: `Removed workspace carry-over from every "new thread" entry point and deleted buildContextualThreadOptions and seed-context helpers.`
  - GOOD: `My "new worktree" default was ignored on existing worktrees. Now preferences always apply.`
- Attach before/after media via `gh` (never commit media); open the PR to confirm it renders (local paths fail). If blocked, name the blocker in PR and report.
- Add `Closes #<n>` for closed issues. Open a real PR (not draft) for review bots; babysit if asked.

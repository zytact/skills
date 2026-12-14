---
name: full-stop
description: Use only when "full stop" is mentioned in prompt.
---

# Full stop

Take a task from code to merged PRs (single or stack): implement, review, prove live, file, and merge if the gate passes. Advance only when each step finishes.

Run step 4 in a fresh T3 Code `delegate_task` child on DeepSeek V4.1 Flash Free via OpenCode (`orchestrator_capabilities` for model ID/options). Outside T3 or if unavailable, run it yourself and note it in the report.

## 0. Locate verification skill

Find the project-local verification skill (`.agents/skills/verify-*/` or `.claude/skills/verify-*/`, with launch/drive and feature map). Multiple: ask which. None: stop and ask whether to run `/create-verification-skill` first or ship without live verification. If user-visible, capture "before" evidence now.

## 1. Implement

If the diff will exceed ~600 lines and splits into standalone parts, create a stack via `gh-stack` before editing; else branch off default. In a stack, all later steps cover every layer. Pass project checks (typecheck, lint, tests) on every branch.

## 2. Review

Run `code-review` yourself (uses its own finder models) against the default-branch merge-base (stack: each layer against the layer below). Fix every confirmed finding or record why it stays.

Max 3 `code-review` runs per PR total (including pre-PR). After 3, later fixes (steps 3, 4, 6) skip review and are reported as unreviewed.

## 3. Maintain verification skill

Invoke `maintain-verification-skill` against step 0's skill with overrides:
- Scope source read, live pass, and missing-surface sweep to added/changed features (add new ones; index hygiene still covers the whole map).
- `clean`/`changed` require source and live coverage of all in-scope features (`blocked` stops the ship; report blocker).
- Commit fixes as their own commit on this branch (no separate PR).
- Branch-caused product gap: fix and rerun step 2. Pre-existing: step 7.

## 4. Verify

Have the step 4 child drive every changed behavior like a user via the refreshed skill and save "after" evidence (pass skill path, behaviors, evidence path). Inspect the evidence yourself before trusting a pass. Failures are bugs: fix, rerun step 2, re-drive.

## 5. File PR

Invoke `file-pr` with before/after evidence. Stack: open PRs via `gh stack submit --auto --open`, then set each title, body, and layer evidence per `file-pr`. Confirm every PR is open with rendered media.

## 6. Merge

Check `gh pr checks` and `gh pr view --comments`. If CI finished, act now; else call `watch_pull_request` on open PRs and end turn (outside T3: `gh pr checks --watch`, then read comments). A wake is news, not approval. Repo review bots = bots on recent merged PRs (CodeRabbit, Copilot, Greptile); no CI and no bots goes straight to the gate.

On each wake, re-check status and comments:
- Failed check, conflict, or review comment: fix, rerun step 2, push (or reply with reason), resolve thread; keep watch on and end turn.
- Pending checks or bot hasn't reviewed latest push: end turn.
- Otherwise evaluate the gate.

Enforce the gate yourself (even without branch protection) and merge only when all hold:
- All checks green (no CI: step 1 checks pass on final branch).
- Every repo review bot reviewed latest push.
- Every confirmed finding fixed or convincingly justified; no unreviewed fixes.
- Every changed behavior passed live in step 4.
- No unresolved review comments.
- Full diff re-read passes your own bar.

Merge via the repo's method (from recent merged PRs) and delete the branch. Stack: every layer passes; merge bottom-up with `gh stack merge <top PR> --yes`. On unfixable failure, leave PR open naming the failed condition. Always call `unwatch_pull_request`.

## 7. File pre-existing issues

For issues not caused by this branch (product gaps, failing checks, default-branch bugs): confirm repro on default branch, search open issues first, file a GitHub issue with repro, evidence, and fitting labels from `gh label list` (`bug`, `enhancement`, etc.). Never fix them on this branch.

## Report

PR URLs, merged status or failed gate condition, unfixed findings + reasons, unreviewed fixes, maintain outcome, live-verified behaviors, pre-existing issues filed/found.

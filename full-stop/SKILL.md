---
name: full-stop
description: Use only when "full stop" is mentioned in prompt.
---

# Full stop

Take a task from code to a merge-ready PR (single or stack): implement, review, prove live with video, assess merge readiness, file, and watch until ready. Never auto-merge. Advance only when each step finishes.

## Work-repo mode

Normalize `git remote get-url origin` (strip scheme, `git@`, and `.git`, replace `:` with `/` to get `host/org/repo`) and check `${AGENT_REPOS_DIR:-~/.local/share/agent-repos}/work.json` (`orgs` as `host/org`, `repos` as `host/org/repo`). If matched (work mode):
- Stay on the current provider for steps 2, 4, and 5 (no cross-provider delegation to Antigravity or OpenCode unless the user explicitly asks).
- Store and read verification skills under `${AGENT_REPOS_DIR:-~/.local/share/agent-repos}/<org>/<repo>/verify-*/` (dropping `host`); never commit them.
- Pause before step 6 (File PR): embed before/after videos, draft PR title and body (including `## Merge readiness`), and risk verdict in chat, and wait for user approval before filing (or accept a user-filed PR number to watch).
- File PRs as drafts, single or stack. Never mark them ready for review; that is the user's call.
- Step 8 reports pre-existing issues to the user instead of filing them.

Run step 4 in a fresh child: on personal repos, a T3 Code `delegate_task` child on DeepSeek V4.1 Flash Free via OpenCode (`orchestrator_capabilities` for model ID/options); in work mode, a fresh child on the active provider. Outside T3 or if unavailable, run it yourself and note it in the report.

## 0. Locate verification skill

Find the verification skill (`.agents/skills/verify-*/` or `.claude/skills/verify-*/` on personal repos, treating same-named copies across both dirs as one skill; `${AGENT_REPOS_DIR:-~/.local/share/agent-repos}/<org>/<repo>/verify-*/` in work mode, with launch/drive and feature map). Multiple distinct skills: ask which. None: stop and ask whether to run `/create-verification-skill` first or ship without live verification. If user-visible, capture "before" video (`.mp4` for interactive flows, screenshot for static changes) now.

## 1. Implement

If the diff will exceed ~600 lines and splits into standalone parts, create a stack via `gh-stack` before editing; else branch off default. In a stack, all later steps cover every layer. Pass project checks (typecheck, lint, tests) on every branch.

## 2. Review

Run `code-review` yourself against the default-branch merge-base (stack: each layer against the layer below). Fix every confirmed finding or record why it stays.

Max 3 `code-review` runs per PR total (including pre-PR). After 3, later fixes (steps 3, 4, 7) skip review and are reported as unreviewed.

## 3. Maintain verification skill

Invoke `maintain-verification-skill` against step 0's skill with overrides:
- Scope source read, live pass, and missing-surface sweep to added/changed features (add new ones; index hygiene still covers the whole map).
- `clean`/`changed` require source and live coverage of all in-scope features (`blocked` stops the ship; report blocker).
- Personal repos: commit fixes as their own commit on this branch (no separate PR). Work mode: update in place without committing.
- Branch-caused product gap: fix and rerun step 2. Pre-existing: step 8.

## 4. Verify

Have the step 4 child drive every changed behavior like a user via the refreshed skill and save "after" evidence (pass skill path, behaviors, evidence path). Capture short `.mp4` videos for interactive/stateful flows and screenshots for static states. Inspect the evidence yourself before trusting a pass. Failures are bugs: fix, rerun step 2, re-drive.

## 5. Merge readiness

Invoke `merge-readiness` against the default-branch merge-base (stack: each layer) to produce the PR-ready risk assessment (verdict, core safety proof, confirmed risks, reversibility, verification gaps, unreviewed changes, cleared checks).

## 6. File PR

In work mode, stop here first: embed before/after videos, draft PR title and body (including `## Merge readiness`), and risk verdict in chat, then wait for approval before filing (or take a user-filed PR number to watch).

Invoke `file-pr` with before/after video/evidence and the `## Merge readiness` section. Stack: open PRs via `gh stack submit --auto --open` (work mode: `gh stack submit --auto`, which creates drafts; never pass `--open`, which also marks existing PRs ready), then set each title, body, layer evidence, and merge-readiness section per `file-pr`. Confirm every PR is open (work mode: open as a draft) with rendered media.

## 7. Watch until merge-ready

Check `gh pr checks` and `gh pr view --comments`. If CI finished, act now; else call `watch_pull_request` on open PRs and end turn (outside T3: `gh pr checks --watch`, then read comments). A wake is news, not approval. Repo review bots = bots on recent merged PRs (CodeRabbit, Copilot, Greptile); no CI and no bots goes straight to the gate.

**Draft PRs:** many repos skip CI and review bots on drafts. Allow about a minute after each push for checks to register, then wait only for checks and bot reviews that have started on the latest push. Treat the rest as skipped: they don't block the gate, and the report lists them as not run on the draft. If the user marks the PR ready, the full gate applies.

On each wake, re-check status and comments:
- **Human reviewer comment:** never auto-reply, auto-push, or resolve the thread. Wake the user with a summary and proposed fix or reply, keeping watch on until they decide.
- **Failed check, conflict, or bot review comment:** fix, rerun step 2, re-verify step 4 if behavior changed, push (or reply to bot with reason), resolve bot thread; keep watch on and end turn.
- **Pending checks or bot hasn't reviewed latest push (drafts: only those that have started):** end turn.
- Otherwise evaluate the ready gate:
  - All checks green (no CI, or CI skipped on a draft: step 1 checks pass on final branch).
  - Every repo review bot reviewed latest push (drafts: every bot that started).
  - Every confirmed finding fixed or convincingly justified; no unreviewed fixes.
  - Every changed behavior passed live in step 4 with video/evidence.
  - No unresolved review comments.
  - Full diff re-read passes your own bar.

If fixes were pushed after step 6, rerun `merge-readiness` and update the PR's `## Merge readiness` section (and attached media if re-recorded) before finishing.

Never merge. Call `unwatch_pull_request` once ready or on unfixable failure (naming the failed condition).

## 8. Pre-existing issues

For issues not caused by this branch (product gaps, failing checks, default-branch bugs): confirm repro on default branch, search open issues first. Personal repos: file a GitHub issue with repro, evidence, and fitting labels from `gh label list` (`bug`, `enhancement`, etc.). Work mode: report them to the user instead of filing issues. Never fix them on this branch.

## Report

PR URLs (noting drafts), ready-gate status or failed gate condition, checks and bots not run on a draft, merge-readiness verdict and what needs human eyes, unfixed findings + reasons, unreviewed fixes, maintain outcome, live-verified behaviors + video paths, pre-existing issues filed/found.

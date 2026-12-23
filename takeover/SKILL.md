---
name: takeover
description: Use only when "takeover" is mentioned in prompt.
---

# Takeover

Carry an external PR to ready-to-merge without merging. Advance only when a step's criterion holds.

Run step 4 in a fresh T3 Code `delegate_task` child on DeepSeek V4.1 Flash Free via OpenCode (get model ID/options via `orchestrator_capabilities`). Outside T3 Code or if unavailable, run it yourself and note it in the report.

## 0. Inspect and gate

Read the PR (`gh pr view` commits, comments, reviews, linked issues, checks, `maintainerCanModify`) and full diff.

- Audit `package.json` scripts, build configs, CI workflows, and test harnesses before installing or running code. Stop if unsafe.
- If the default branch already fixes it or the direction conflicts with the repo, stop and ask whether to close.
- Pick path: **In-place (default)** when `maintainerCanModify` is true and the fork accepts pushes (watch org/protected forks); **Replacement PR** when fork push is blocked, or diff exceeds ~600 lines and splits into `gh-stack` layers.
- Locate the project verification skill (launch/drive + feature map, usually `.agents/skills/verify-*/` or `.claude/skills/verify-*/`). If multiple, ask which. If none, stop and ask whether to run `/create-verification-skill` or skip live verification.
- For user-visible changes, drive the default branch now for "before" evidence.

Done when cleared, path and verification skill are chosen, and "before" evidence exists (or skipped).

## 1. Update and clean up

- **In-place.** `gh pr checkout <number>`, merge `origin/<default-branch>`, add follow-up commits on top (keep contributor history; no rebase or force-push).
- **Replacement.** Branch off `origin/<default-branch>` (or build a `gh-stack` first), cherry-pick usable commits, and add `Co-authored-by: <Name> <email>` from contributor git metadata to every commit. Later steps cover every stack layer.

Match repo standards (`AGENTS.md`, `CLAUDE.md`). Remove out-of-scope edits, unrelated formatting churn, and unnecessary tests; keep focused regression tests and leave clean code alone.

Done when the goal is met, conventions match, and local checks (typecheck, lint, tests) pass on every branch.

## 2. Review

Run `code-review` yourself against the default-branch merge-base (in a stack, each layer against the layer below), passing the PR body and linked issues as spec. Fix every confirmed finding or record why it stays.

Cap is 3 `code-review` runs per PR (counting pre-takeover runs). Later fixes (steps 3, 4, 6) go unreviewed and are listed in the report.

Done when every confirmed finding is fixed or justified.

## 3. Maintain verification skill

Invoke `maintain-verification-skill` on step 0's skill with these overrides:
- Scope source read, live pass, and missing-surface sweep to features this branch adds or changes (index hygiene stays full-map; add new features).
- `clean`/`changed` require source and live coverage for all in-scope features.
- Commit skill updates on this branch (no separate PR).
- Branch-caused product gaps go back to code + step 2; pre-existing gaps go to step 7.

Done on `clean` or `changed`. Stop and report on `blocked`.

## 4. Verify

Have step 4's child drive every changed behavior with the refreshed verification skill and save "after" evidence (pass skill path, behaviors, evidence path). Inspect the evidence yourself before trusting a pass. On failure, fix, re-run step 2, and re-drive.

Done when all changed behaviors pass live with evidence.

## 5. Push, update PR, and announce

- **In-place.** Push to the fork (if rejected, fall back to replacement with `Co-authored-by`). Append `## Takeover` to the PR body with changes, `gh`-uploaded before/after evidence, and unverified items (rewrite full body per `file-pr` only if missing/inaccurate, labeling contributor evidence historical). Post the in-place comment.
- **Replacement.** File via `file-pr` crediting the author, with takeover changes, uploaded evidence, and unverified items. For stacks, run `gh stack submit --auto --open`, then title/describe each layer per `file-pr` with matching evidence. Close the original PR with the replacement comment.

Keep templates verbatim in tone (plain, no emojis, no filler praise; drop unused bullets):

In-place comment:

```markdown
Taking this over to get it ready to merge. Thanks for the PR, @<author>.

Pushed on top of your commits:
- Merged `<default-branch>`.
- <concrete change, one bullet per real edit>

Verified with <checks and live verification summary>.
```

Replacement closing comment:

```markdown
Thanks for putting this together, @<author>. <Reason a replacement was needed>, so I opened #<new-pr> with your authorship preserved via `Co-authored-by`.

Changes from this PR:
- <concrete difference, or "Updated against `<default-branch>` with no behavioral changes.">

Closing this in favor of #<new-pr>.
```

Done when pushed, evidence renders, and comment is posted.

## 6. Watch until ready

Read `gh pr checks` and `gh pr view --comments` first; act immediately if CI already finished. Call `watch_pull_request` on open PRs and end turn (outside T3 Code, `gh pr checks --watch`, then read comments). Review bots are those on recent merged PRs (CodeRabbit, Copilot, Greptile); with no CI and no bots, go straight to the gate.

On each wake, re-read checks and comments:
- Human reviewer comment: never auto-reply, auto-push, or resolve the thread. Wake the user with a summary and proposed fix or reply, keeping watch on until they decide.
- Failed check, conflict, or bot review comment: fix, run step 2, push (or reply to bot with reason), resolve bot thread, keep watching, end turn.
- Pending checks or missing bot review on latest push: end turn.
- Otherwise evaluate the ready gate: all checks green (or step 1 local checks if no CI), all repo review bots reviewed latest push, all confirmed findings fixed or convincingly justified with no unreviewed fixes, step 4 passed live, zero unresolved comments, final full-diff read looks ready.

Never merge. Call `unwatch_pull_request` when ready or when an unfixable condition fails.

Done when ready or failed with cause named, and watch is off.

## 7. File pre-existing issues

Confirm repro on default branch, search open issues to avoid duplicates, and file with repro, evidence, and matching `gh label list` labels. Never fix them in this branch.

Done when every pre-existing problem has a labeled issue.

## Report

PR URLs, path, ready gate pass/fail reason, unfixed findings and why, unreviewed fixes, maintain outcome, live-verified behaviors, unverified items, and pre-existing issues filed or found.

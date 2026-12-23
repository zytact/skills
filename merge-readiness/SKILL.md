---
name: merge-readiness
description: Assess whether a branch or PR is ready to merge by proving safety beyond the diff, checking reversibility, verification gaps, and unreviewed changes.
---

# Merge readiness

Judge how safe a branch or PR is to merge, beyond green checks. Isolate the core facts safety depends on, prove them by running real code, and surface reversibility, verification gaps, and unreviewed changes.

Check normalized `git remote get-url origin` (strip scheme, `git@`, and `.git`, replace `:` with `/` to get `host/org/repo`) against `${AGENT_REPOS_DIR:-~/.local/share/agent-repos}/work.json` (`orgs` as `host/org`, `repos` as `host/org/repo`). In a work repo, stay on the active provider with no cross-provider fan-out unless the user asks.

## Evidence ladder

Push each safety fact as far down this scale as is cheap, report where it stopped, and mark anything below 4 `unproven`.

1. Claim only (worthless alone).
2. Cited `file:line` or pinned library source.
3. Traced failure path showing it cannot trigger.
4. Executed script or test calling real code, failing loud if wrong.
5. Reproduced in the running app.

## Steps

1. Read the full diff, PR, commits, and implicit behavior changes.
2. Isolate the core fact safety depends on. Prove it first by running real code or checking the running app instead of listing maybes.
3. Look past grep for breakage outside the diff: pinned library source and local patches, timing (microtasks, teardown, framework lifecycle), wire/JSON contracts, DB columns and migrations, cross-language readers, feature flags, multi-hop callers. Confirm risks with real `file:line` citations, likelihood, and impact. Never invent callers or APIs; an empty search is still a finding. List cleared checks separately.
4. Check **reversibility**. Note whether a plain `git revert` undoes the change cleanly, or if migrations, persisted state, wire/API contracts, or external side effects complicate rollback.
5. Check **verification gaps**. List code paths, edge cases, environments, or platforms that were mocked, skipped, unreachable, or only checked by static read.
6. Check **late or unreviewed changes**. Note any edits pushed after the last code review or after the last live/video verification.
7. Run a minimal script or test calling real code or library internals to prove the core fact and keep the output. For wide changes on personal repos, optionally fan out across multiple models and merge findings.

## Output

Write in plain engineering prose suitable for a PR body, with no internal agent jargon and no private details in public repos.

- **Verdict.** `Low`, `Medium`, or `High` risk, plus the 2 to 3 specific things a human should inspect before merging.
- **What it changes.** Behavior changes, including non-obvious ones.
- **Core safety fact.** Statement, ladder level (1-5), and proof summary/output (or `unproven`).
- **Confirmed risks.** Confirmed only: how it breaks, `file:line`, likelihood, impact, and proof.
- **Reversibility.** Clean revert or exact rollback constraints.
- **Verification gaps and unreviewed changes.** What was not exercised live, plus any edits since the last review or verification.
- **Cleared.** Checked and ruled out, with why.

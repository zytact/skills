---
name: blast-radius
description: Find what a change could break beyond the diff and prove safety by running real code.
disable-model-invocation: true
---

# Blast radius

Find breakage outside the diff that grep misses. A plausible writeup is not proof: isolate the one or two facts safety depends on and prove them by running real code.

## Evidence ladder

Push each safety fact as far down this scale as is cheap, report where it stopped, and mark anything below 4 `unproven`:

1. Claim only (worthless alone).
2. Cited `file:line` or pinned library source.
3. Traced failure path showing it cannot trigger.
4. Executed script or test calling real code, failing loud if wrong.
5. Reproduced in the running app.

## Steps

1. Read the diff, PR, commits, and implicit behavior changes.
2. Isolate the core fact safety depends on. Prove it first instead of listing maybes.
3. Look past grep: pinned library source and local patches, timing (microtasks, teardown, framework lifecycle), wire/JSON contracts, DB columns, cross-language readers, feature flags, multi-hop callers.
4. Confirm risks with real `file:line` citations, likelihood, and impact. Never invent callers or APIs; an empty search is still a finding. List cleared checks separately.
5. Run a minimal script or test calling the app's real code or library to prove the core fact and paste the output.
6. For wide changes, run across multiple models and merge findings.

## Output

- **What it does.** Behavior changes, including non-obvious ones.
- **Core safety fact.** Statement, ladder level (1-5), and proof output (or `unproven`).
- **Risks.** Confirmed only: how it breaks, `file:line`, likelihood, impact, and proof.
- **Cleared.** Checked and ruled out, with why.
- **Before merge.** Cheapest test or repro, including your script.

Strip private details before posting anywhere public.

# PROGRESS.md format

Lives at vault root. Sole cross-compaction session state; read every session start.

## Structure

```md
# Progress

## Re-checks

- [ ] {YYYY-MM-DD} [[0005-trace-a-promise-chain#Part 3]]: thinks `race` means first success. Ask with first promise rejecting.
- [x] {YYYY-MM-DD} [[0005-trace-a-promise-chain#Part 2]]: `typeof` a promise is "object". Passed {YYYY-MM-DD}.

## Log

- {YYYY-MM-DD} [[0005-trace-a-promise-chain#Part 1]]: 1/1. Throw skips to `.catch`, chain recovers.
- {YYYY-MM-DD} [[0005-trace-a-promise-chain#Part 3]]: 0/1. Timeline missed, cab analogy landed. Re-check added.
```

## Rules

- Append one line per graded part before replying: score, error and reason, winning explanation.
- Add a re-check for every miss (misconception + next prompt); tick with pass date and keep in place.
- Log skipped material, mission changes, and fixed teaching errors.
- Promote recurring mistakes (2+ parts) to `LEARNER.md`.

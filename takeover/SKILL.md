---
name: takeover
description: Use only when "takeover" is mentioned in prompt.
---

# Takeover

Take over an external pull request and carry it to a ready-to-merge state: inspect and gate it, update and clean it up, review it, prove it live, push and announce, then watch until every gate passes without merging. Each step below ends on its completion criterion. Move to the next step only once it holds.

Step 4 runs in a T3 Code `delegate_task` child on DeepSeek V4.1 Flash Free through the OpenCode provider, a new task for each run. Find the model ID and options with `orchestrator_capabilities`. Outside T3 Code, or if the model is unavailable, run the step yourself and say so in the report.

## 0. Inspect the PR and locate the verification skill

Read the full PR (`gh pr view` with commits, comments, reviews, linked issues, checks and `maintainerCanModify`) and its complete diff.

- Inspect changes to `package.json` scripts, build configs, CI workflows and test harnesses before installing dependencies or running any code from the branch. Stop and report if anything looks unsafe.
- Check whether the default branch already fixes the problem, or whether the PR's direction conflicts with the repository. If closing fits better than salvaging, stop and ask the user.
- Choose the takeover path:
  - **In-place (default).** `maintainerCanModify` is true and the fork branch accepts maintainer pushes (watch for org-owned forks or protected fork branches that reject pushes).
  - **Replacement PR.** Fork push is blocked, or the diff runs past about 600 changed lines and splits into independent layers best handled as a stack with the `gh-stack` skill.
- Find the project's verification skill: the project-local skill with launch/drive sections and a feature map (usually `.agents/skills/verify-*/` or `.claude/skills/verify-*/`). Several candidates, ask which one. None, stop and ask the user whether to run `/create-verification-skill` first or continue without live verification.
- If the change is user-visible, drive the current app on the default branch now and capture the "before" evidence for the PR.

Done when the diff is cleared to run, the takeover path and verification skill are named, and the "before" evidence exists (or the user chose to continue without one).

## 1. Update and clean up

- **In-place.** Check out the PR branch (`gh pr checkout <number>`) and merge `origin/<default-branch>` so the contributor's commits stay intact. Put your changes in follow-up commits on top, preserving the contributor's commit history instead of rebasing or force-pushing.
- **Replacement.** Branch off `origin/<default-branch>` (or create the stack with `gh-stack` before editing), cherry-pick usable commits, and add `Co-authored-by: <Name> <email>` from the contributor's git commit metadata on every replacement commit.

In a stack, every later step covers every layer, and "this branch" means the whole stack.

Bring the full diff up to repository standards (`AGENTS.md`, `CLAUDE.md`, coding conventions). Remove out-of-scope edits, unrelated formatting churn and unnecessary tests where present, keeping focused behavior regressions that fail without the fix and pass with it. Leave already-clean code and focused tests alone.

Done when the change solves the PR's goal, matches repo conventions and the project's own checks (typecheck, lint, tests) pass on every branch.

## 2. Review

Run the `code-review` skill yourself, which picks its own finder models, with the merge-base against the default branch as the fixed point so it audits the contributor's code and your cleanups together. Supply the PR description and any linked issue as the spec. In a stack, review each layer on its own, with the layer below it as the fixed point. Fix every confirmed finding, or record why it stays.

The `code-review` skill allows 3 runs per PR, counting runs from before the takeover push. Once they are spent, later fixes, including those from steps 3, 4 and 6, go in without another review, and the report lists them as unreviewed.

Done when every confirmed finding is fixed or has a recorded reason.

## 3. Maintain the verification skill

`maintain-verification-skill` is user-invoked, so the Skill tool cannot fire it. Read its `SKILL.md` (usually `~/.agents/skills/maintain-verification-skill/SKILL.md`) and run its pass against the skill from step 0, with these overrides:

- Scope the source read, live pass and missing-surface sweep to the features this branch adds or changes. Leave other features alone. Index hygiene still covers the whole map. If the map lacks a feature this branch adds, add it.
- `clean` and `changed` mean every in-scope feature got source and live coverage.
- Its corrections ride in this branch as their own commit. It files no PR of its own.
- A product gap caused by this branch's change gets fixed in the code, then goes back through step 2. Any other product gap is a pre-existing issue. Handle it as step 7 says.

Done when the pass reaches its `clean` or `changed` outcome. A `blocked` outcome stops the takeover. Report the blocker.

## 4. Verify

Have the child named above use the refreshed verification skill to drive every behavior this branch changes, the way a user would, and capture the "after" evidence. Give it the skill's path, the behaviors to drive and where to save evidence. Check its evidence yourself before you trust a pass.

A failure is a bug in the change. Fix it, send the fix through step 2, and drive again.

Done when every changed behavior passed live and its evidence exists.

## 5. Push, update the PR and announce

- **In-place.** Push to the contributor's fork branch. If GitHub rejects the push unexpectedly, fall back to the replacement path with `Co-authored-by` preserved before continuing. Append a `## Takeover` section to the PR body with what changed during takeover, fresh before and after evidence uploaded with `gh`, and anything not verified on this head. Rewrite the full body in `file-pr` style only if the original description is missing or inaccurate, keeping any contributor evidence labeled as historical. After pushing and updating the body, post the in-place comment below.
- **Replacement.** Invoke the `file-pr` skill to file the replacement PR with credit to the original author, what changed during takeover, uploaded evidence and anything not verified on this head. In a stack, open every layer's PR with `gh stack submit --auto --open`, then give each one its title and description per `file-pr`, with the evidence on the layer whose change it shows. Once the replacement is open, close the original PR with the replacement comment below.

Use these comment templates verbatim in tone (plain, no emojis, no filler praise; drop bullets that do not apply):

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

Done when the PR is pushed, renders its uploaded evidence and the takeover comment is posted.

## 6. Watch until ready

Before watching, read the full state with `gh pr checks` and `gh pr view --comments`. If CI has already finished, act on it now, as the list below says, instead of waiting for a wake. Then call T3 Code's `watch_pull_request` on every PR still open and end your turn. T3 wakes you when a check fails, checks pass, a comment or review lands, or the PR conflicts. Outside T3 Code, wait with `gh pr checks --watch` and then read the comments.

The repo's review bots are the ones that reviewed its recent merged PRs, such as CodeRabbit, Copilot or Greptile. A repo with no CI and no review bots has nothing to wait for, so go straight to the gate.

On each wake, read the full state the same way, then act on it:

- A failed check, a conflict or a review comment: fix it, send the fix through step 2 and push, or reply with the reason it stays. Resolve the thread. A push does not end the watch. Keep it on, do not unwatch, and end the turn.
- Checks still pending, or a review bot has not reviewed the latest push: end the turn.
- Otherwise, judge the ready gate.

The PR is ready when all of these hold:

- The PR has checks, and every one is green. A repo with no CI passes this check only when the project's own checks from step 1 pass on the final branch.
- Every review bot the repo uses has reviewed the latest push.
- Every confirmed review finding is fixed, or its recorded reason would convince a maintainer. No fix is unreviewed.
- Every changed behavior passed live in step 4.
- No review comment on the PR is unresolved.
- Reading the full diff once more, you are confident it is correct and ready.

Leave the PR open for the user to merge. Never merge it yourself. Call `unwatch_pull_request` once the ready gate passes, or if a condition fails and nothing on the branch can fix it.

Done when the PR passes the ready gate, or is left open with the failed condition named, and the watch is off.

## 7. File pre-existing issues

Problems found along the way that this branch did not cause, such as product gaps, failing checks or bugs already on the default branch, go to GitHub as issues. Confirm each one reproduces on the default branch, and search open issues first so you do not file a duplicate. Give each issue the steps to reproduce and the evidence you have, and label it with every fitting label from `gh label list`, such as `bug` or `enhancement`. Do not fix them in this branch.

Done when every pre-existing problem has a labeled issue, new or already open.

## Report

End with the PR URLs, the takeover path used (in-place or replacement), whether the PR passed the ready gate or which condition failed, review findings left unfixed and why, fixes left unreviewed, the maintain outcome, the behaviors verified live, anything not verified on this head and the issues filed or found for pre-existing problems.

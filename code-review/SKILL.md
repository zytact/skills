---
name: code-review
description: Review changes since a Git ref along two separate axes (Standards and Spec) via a delegated finder and adversarial verification. Use when asked to review a branch, PR, WIP diff, or "review since X".
---

Review changes from a user-supplied Git ref up to the current working tree (committed, staged, unstaged, and untracked) along two separate axes: **Standards** (repo coding standards + smell baseline) and **Spec** (originating issue or spec). One finder runs both passes; then you verify every finding adversarially.

Review one PR at most 3 times total (including pre-PR branch reviews and every fix-and-review cycle). On a 4th run, refuse and tell the caller to report fixes since the last run as unreviewed.

## Process

### 1. Pin the fixed point

Use the user's ref (commit, branch, tag, `main`, `HEAD~5`), or ask if missing. Validate `git rev-parse <ref>`, resolve `<base>` with `git merge-base <ref> HEAD`, and capture `git diff <base>` (committed, staged, and unstaged), `git ls-files --others --exclude-standard` (untracked files, read directly without staging or modifying files), and `git log <ref>..HEAD --oneline`. Stop here if the ref is invalid or both the diff and untracked list are empty.

### 2. Find the spec

Check in order:
1. Issue refs in commits (`#123`, `Closes #45`, `!67`), fetched via `docs/agents/issue-tracker.md`.
2. User-supplied spec path.
3. Matching file under `docs/`, `specs/`, or `.scratch/`.
4. Ask the user. If none exists, skip Spec and report `no spec available`.

### 3. Find the standards

Locate repo standards (`CODING_STANDARDS.md`, `CONTRIBUTING.md`, etc.). Repo rules override the smell baseline below; skip tooling-enforced checks; label baseline smells as heuristics (`possible Feature Envy`), never hard violations.

Smell baseline:
- **Mysterious Name:** unclear function, variable, or type name.
- **Duplicated Code:** same logic repeated across hunks or files.
- **Feature Envy:** method uses another object's data more than its own.
- **Data Clumps:** same fields or parameters repeatedly travel together.
- **Primitive Obsession:** primitive or string standing in for a domain type.
- **Repeated Switches:** same `switch`/`if` cascade repeated over one value kind.
- **Shotgun Surgery:** one logical change scattered across unrelated files.
- **Divergent Change:** one file or module changing for unrelated reasons.
- **Speculative Generality:** abstractions, parameters, or hooks the spec does not need.
- **Message Chains:** long traversal chains like `a.b().c().d()`.
- **Middle Man:** wrapper mostly forwarding calls elsewhere.
- **Refused Bequest:** subclass ignoring or replacing most inherited behavior.

### 4. Spawn the finder

Check normalized `git remote get-url origin` (strip scheme, `git@`, and `.git`, replace `:` with `/` to get `host/org/repo`) against `${AGENT_REPOS_DIR:-~/.local/share/agent-repos}/work.json` (`orgs` as `host/org`, `repos` as `host/org/repo`):
- **Work repo** (unless the user explicitly asks for another model): stay on the active provider (spawn a native subagent or `delegate_task` on the current provider instance; never delegate to Antigravity or another provider).
- **Personal repo** (or missing `work.json`): spawn a fresh T3 Code `delegate_task` child (check providers via `orchestrator_capabilities`) using Gemini 4 Neon (`thought_level: high`, Antigravity), falling back to Claude Opus (`effort: high`, Claude) and telling the caller. If neither is available, stop and tell the caller. Outside T3 Code, use your own sub-agent and say so.

Pass: diff command (`git diff <base>`), untracked file list (read those files directly), commit list, repo standards files, the full smell baseline pasted verbatim, and the spec path/contents (or `no spec available`).

Brief:

> Review the diff and any untracked files in two passes: `## Standards` first, then `## Spec` (under 400 words per axis).
>
> **Standards.** Check every changed and untracked file (including CI, scripts, tests, docs) against repo standards and the smell baseline. Report documented violations (citing file and rule) separately from judgement calls (baseline smells with quoted hunks). Repo standards override smells; skip tooling-enforced checks.
>
> **Spec.** Report missing/partial requirements, unrequested behavior, and seemingly wrong implementations, quoting the relevant spec line for each. If no spec exists, write `no spec available`.

### 5. Verify

Verify every finding adversarially yourself and mark it `confirmed`, `ungrounded`, or `refuted`.

### 6. Aggregate

Report under separate `## Standards` and `## Spec` headings. Never merge or rerank across axes.

- **Confirmed:** keep finder wording (minor cleanup only) with verifier evidence.
- **Ungrounded:** short subsection per axis as open questions stating what could not be established.
- **Refuted:** one line per axis naming what was dropped and why.

End with one summary line: confirmed count per axis, refuted count, worst confirmed Standards finding (if any), and worst confirmed Spec finding (if any). Do not pick one overall worst.

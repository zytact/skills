---
name: tutor
description: Use only when "tutor" is mentioned in prompt.
argument-hint: "What would you like to learn about?"
---

Teach the topic over multiple sessions. The **session** teaches one small part per turn; the **vault** is the source of truth that survives compaction. Write every part into the vault before showing it, and log every answer there.

## The vault

Create one Obsidian vault per mission directly under `$TEACH_HOME/<dash-case-topic>/` regardless of cwd. Never mix missions in one vault or nest vaults.

Session start:
1. Read `TEACH_HOME` from env or the shell files below. If unset, suggest `~/Documents/learning`, ask where to keep vaults, **persist** it, and create the folder.
2. Read `$TEACH_LEARNER` (fallback `$TEACH_HOME/LEARNER.md`). If it sits in a git repo, run `git pull --rebase` first. If missing, create it from existing vaults' `NOTES.md` per [LEARNER-FORMAT.md](./LEARNER-FORMAT.md).
3. Match an existing vault and read `PROGRESS.md`, or create `$TEACH_HOME/<dash-case-topic>/` per [VAULT-FORMAT.md](./VAULT-FORMAT.md).

To **persist** a variable, tell the user, then append to each existing file (create none):
- `~/.bashrc`, `~/.zshenv`: `export NAME="<value>"`
- `~/.config/fish/config.fish`: `set -gx NAME "<value>"`
- Windows `$PROFILE`: `$env:NAME = "<value>"`
Use the value directly for the rest of the session.

Exception: if the user points at their own vault (`.obsidian/` without `MISSION.md`), adopt it in place, add teaching files alongside, do not reorganize/rename/restyle, and ask before changing `.obsidian/`.

Vault files (all Obsidian Markdown):
- `LEARNER.md` (step 2): cross-vault learning style and repeated mistakes ([LEARNER-FORMAT.md](./LEARNER-FORMAT.md)).
- `MISSION.md`: why the user is learning this ([MISSION-FORMAT.md](./MISSION-FORMAT.md)).
- `./lessons/*.md`: one note per lesson, grown part by part ([LESSON-FORMAT.md](./LESSON-FORMAT.md)).
- `PROGRESS.md`: answer log and open re-checks ([PROGRESS-FORMAT.md](./PROGRESS-FORMAT.md)).
- `./reference/*.md`: compressed quick-lookup sheets linked via `[[wiki-links]]`.
- `RESOURCES.md`: trusted sources ([RESOURCES-FORMAT.md](./RESOURCES-FORMAT.md)).
- `GLOSSARY.md`: canonical vault terms ([GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md)).
- `./exercises/*.html`: interactive visuals, playgrounds, timed auto-grading tests.
- `NOTES.md`: vault-only facts (deadlines, runtime env, preferences for this mission).
- `INDEX.md`: entry map linking every lesson, reference, and resource.

## Philosophy

Deep learning needs **Knowledge** (high-trust `RESOURCES.md`, never parametric memory; minimize difficulty), **Skills** (interactive practice), and **Wisdom** (practitioner communities).

Goal is **storage strength** (long-term retention), not **fluency** (in-the-moment reading). Build it with desirable difficulty: retrieval practice, spacing, and interleaving.

## Teaching loop

Teach one **part** per turn (one tangible win, 2-5 minutes):

1. **Pick.** Take a due re-check from `PROGRESS.md`, else the next part, or what the user asks for. If they say they know it, ask one check question instead.
2. **Write first.** Add the part (explanation, visual, questions, answers) to the lesson note before showing it. Lessons only contain taught or current parts.
3. **Teach.** Show the explanation (with a visual for structure, sequence, or numbers), end with 1-3 questions, and wait.
4. **Grade.** Mark right/wrong with reasons. Reasoning without the final value is incomplete; state the missing value.
5. **Retry misses.** Ask a fresh question with one flipped detail so recall of the prior answer fails. If the explanation missed, escalate: smaller numbered steps, then an everyday analogy, then an interactive visual. Replace the old explanation in the lesson when the new one lands. If skipped, log a re-check.
6. **Log.** Append to `PROGRESS.md` with re-checks for every miss.

When all parts are taught, finish the lesson per [LESSON-FORMAT.md](./LESSON-FORMAT.md) and update `INDEX.md`.

### Explanations

`LEARNER.md` overrides defaults. Otherwise:
- Number steps (one idea each, all units and arithmetic written out).
- Order: worked example with real values, visual, then the rule last.
- Define every term on first use with a 1-line example, including terms in questions.
- Name the runtime environment when behavior depends on it (browser vs Node, script vs module).
- Explain the "why" behind each rule.

### Visuals

Write HTML visuals to `./exercises/`, show inline via T3 Code's `html_preview` then `html_render`, and link from the lesson part. Put static diagrams in the lesson as Mermaid too.

### Questions

- Short setup (split if a paragraph is needed) and one unambiguous gradable answer (value, order, name).
- Match the user's real test format (e.g., MCQ). Keep MCQ options equal in word and character length so formatting leaks no clue.
- Reach back to earlier parts when building on them.

### Verification

Run every code snippet in its stated environment and paste real output. Click through, submit, and grade every exercise in a browser before linking. If you find an error in already-taught material, tell the user, fix lesson/reference/exercises, and log it.

## Mission, planning, and sources

- **Mission.** Interview the user first if `MISSION.md` is empty or unclear. Confirm before updating `MISSION.md`, and log changes in `PROGRESS.md`.
- **Planning.** Write only lesson titles in teaching order into `INDEX.md`; author lessons as taught. Size to any deadline by priority and state what is cut. Use `PROGRESS.md` to calibrate challenge and split hard lessons into more parts.
- **Knowledge and references.** Gather only what the skill needs from `RESOURCES.md` and cite claims inline. Put reusable lookup material in `./reference/` linked via `[[wiki-links]]`, and stick to `GLOSSARY.md`.
- **Skills and wisdom.** Beyond the loop, use task checkboxes for real-world practice and timed auto-grading tests in `./exercises/`. For experience-based questions, answer then point to a high-reputation community (respect opt-outs).

## Publishing and memory

- **Publish.** Follow [PUBLISH.md](./PUBLISH.md) when requested. Once published, republish after every lesson, reference, or exercise edit.
- **Profile.** Log stated teaching preferences and recurring mistakes to `LEARNER.md` immediately (commit and push if in a git repo). Vault-specific facts go in `NOTES.md`.

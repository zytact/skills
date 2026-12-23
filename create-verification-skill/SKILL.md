---
name: create-verification-skill
description: Generate a project-local verification skill that drives an app like a real user and captures proof. Use when asked to create a verification or control skill, or when a repo lacks scripted end-to-end verification.
---

# Create a verification skill

Generate a verification skill that launches the app, drives it like a user, and captures proof. Write for a cold agent mid-task, not a human.

Check normalized `git remote get-url origin` (strip scheme, `git@`, and `.git`, replace `:` with `/` to get `host/org/repo`) against `${AGENT_REPOS_DIR:-~/.local/share/agent-repos}/work.json` (`orgs` as `host/org`, `repos` as `host/org/repo`):
- **Personal repo** (or missing `work.json`): write `.agents/skills/verify-<app>/` and `.claude/skills/verify-<app>/` inside the repo.
- **Work repo:** write only to `${AGENT_REPOS_DIR:-~/.local/share/agent-repos}/<org>/<repo>/verify-<app>/` (dropping `host`; never inside the repo, never touch `.gitignore`).

## 1. Interview the repo

Answer from the codebase; ask the user only what you cannot observe:

- **Surface:** web UI, CLI/TUI, desktop, API, mobile, library. Cover all feasible surfaces; report unfeasible ones.
- **Run:** documented dev command, ports, env vars, seed data, auth.
- **Drive:** existing harnesses first (Playwright/Cypress, expect, PTY, HTTP endpoints, debug port), else generic recipes (browser/CDP for web/Electron, tmux/PTY for CLI/TUI, HTTP for services).
- **Observe:** short `.mp4` video clips, screenshots, transcripts, response bodies, logs, exit codes, DB state.
- **Isolate:** check side-by-side safety (ports, data dirs, profiles); if unsafe, refuse to double-drive a shared instance. Driven browsers use a separate process/profile without stealing focus.
- **Machine** (browser/desktop only): Linux runs natively (headed with display, headless without, Xvfb if headless fails). On WSL (`WSL_DISTRO_NAME` set), read [`references/wsl.md`](references/wsl.md) first. CLI/TUI/HTTP matches on both.

Fix or precisely report a broken build/start first. If an irrelevant missing asset blocks startup, the skill may create marked verification scaffolding and remove it in cleanup.

## 2. Generate the skill

Write `SKILL.md` in the target skill directory (both `.agents/skills/verify-<app>/` and `.claude/skills/verify-<app>/` on personal repos; `${AGENT_REPOS_DIR:-~/.local/share/agent-repos}/<org>/<repo>/verify-<app>/` on work repos) with YAML frontmatter (`name: verify-<app>`, `description` naming app, surface, trigger) and grounded sections (no placeholders):

- **Launch:** exact start command, readiness signal (log, port, prompt), teardown. Short-lived CLI/TUI: build/install once, run each drive in its own PTY/tmux session.
- **Doctor:** read-only check (process up, right build, port owned, auth valid) run first when anything looks off.
- **Drive:** real repo selectors/commands; prefer stable handles (ARIA, data attrs, prompts, routes) over coordinates or tab order.
- **Evidence:** what to capture and where. Drive real user paths (no internal setters/test-only endpoints); capture action and result; verify side effects (files, DB, messages); mock only at existing production boundaries. For interactive or stateful UI/desktop flows, capture short video clips (before and after for fixes/changes) and screenshots for static states. Transcode video captures (e.g. Playwright `.webm`) to H.264 `yuv420p` `.mp4` in the helper script via `ffmpeg` (prefer `h264_nvenc` when an Nvidia GPU is available, falling back to `libx264 -preset fast`), keeping clips tight and under GitHub's upload limit (10 MB free, 100 MB paid org). For dry-run/test modes, observe what they actually skip (files, network, git refs) instead of trusting the name.
- **Cleanup:** stop only instances you started (never kill by process name); remove scratch state while keeping evidence at its named path.
- **Machines** (browser/desktop only): uniform commands everywhere, scripts branch inside. List only proven machines (Linux/WSL); put single-machine detail in a sibling file linked in one line.
- **Helpers:** shipped scripts must be executable with exact invocations shown in `SKILL.md`.

## 3. Seed the feature map

Create `features/README.md` and top 3-5 feature files in the target skill dir(s) matching [`references/feature-map-example/`](references/feature-map-example/), with H2s: `Sub-features`, `How to get to it (user POV)`, `Driving it with <harness>`, `Gotchas`. A proof covering one entry point is incomplete if the map lists others.

## 4. Prove it end to end

Run the generated skill once: launch, doctor, drive one mapped feature, capture evidence, clean up, and verify evidence survives cleanup. Fix failures and run cleanup after failed attempts too. List only this machine in `Machines` (`/maintain-verification-skill` adds others later).

## 5. Maintenance

Point the user to `/maintain-verification-skill`. Suggest a cadence only if asked.

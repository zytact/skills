---
name: maintain-verification-skill
description: "Keep a project's verification skill and feature map honest via source reads, one live pass, and at most one PR of proven fixes. Use for /maintain-verification-skill or \"audit the verify skill\"."
---

# Maintain a verification skill

Upkeep loop for a project-local verification skill with a feature map (e.g. from `/create-verification-skill`). Unit of rigor is the feature: read every feature file from source and exercise each live.

## Outcomes

- **clean.** Source and live covered; nothing to ship. No branch or PR.
- **changed.** One PR of proven doc, harness, or map fixes (or in-place edits for external work-repo skills).
- **blocked.** Coverage incomplete or fix unsafe; name the exact blocker.

## Edit scope

Edit only the verification skill directory (`SKILL.md`, `features/`, owned scripts). Never edit product code; changed behavior is doc drift (fix map) or a product regression (report).

## Pass

0. **Locate.** Find the verification skill with launch/drive sections and a feature map: check project-local `.agents/skills/verify-*/` and `.claude/skills/verify-*/` (same-named copies across both dirs count as one skill), and check `${AGENT_REPOS_DIR:-~/.local/share/agent-repos}/<org>/<repo>/verify-*/` (normalize `git remote get-url origin` by stripping scheme, `git@`, and `.git`, replacing `:` with `/`, and dropping `host`). Multiple distinct skills: ask. None: stop and point to `/create-verification-skill`.
1. **Index hygiene.** Reconcile feature map README with sibling files; fix missing, extra, duplicate, or dead entries (no generated inventory).
2. **Machine route.** Browser/desktop skills only. If `Machines` omits your OS (Linux/WSL), build the route before the live pass (WSL: [`../create-verification-skill/references/wsl.md`](../create-verification-skill/references/wsl.md)), preserving existing routes. List it in `Machines` only after live proof.
3. **Source read.** Per feature file (no driving/editing): summary, source entry points, likely drift with citations (or none), one concise live recipe.
4. **Reconcile.** Merge overlapping recipes into minimal app states. Spot-check cited drift only. Sweep recent churn for unmapped surfaces (require a concrete source path).
5. **Live pass.** Required even if source looks clean. One session drives per the skill's Launch model (long-lived serial instance for servers/UIs; fresh isolated session per drive for CLIs). Exercise every feature at least once under three invariants:
   1. Health-check before driving (doctor before first drive, per fresh session, after any failed drive; reset/relaunch wedged UI on a healthy process).
   2. Captured evidence (including `.mp4` video clips where interactive flows are covered) survives cleanup, verified at its path.
   3. Clean failed-drive residue regardless of session state (on shared instances, clean residue, not the instance).
   Doctor failure from skill drift: fix in edit scope and retry once (restarting only what changed) before calling `blocked`. Mark `verified-unreachable` only with concrete prerequisite (auth, entitlement, OS, external state) and attempted route (omitted prerequisite in map = drift). Re-drive harness fixes live before shipping. Run final teardown after the last drive (including re-proofs), keeping evidence.
6. **Triage.** Wrong/missing user-POV doc -> doc drift (fix). Working behavior harness cannot drive -> harness gap (fix; scripts executable, invocation in `SKILL.md`). Broken app -> product gap (report, keep out of PR).
7. **Ship or stop.** `changed`: re-read edited files; open one PR for repo-local skills, or leave updated in place with no git branch/commit/PR for external work-repo skills (`~/.local/share/agent-repos/...`). `clean`/`blocked`: no PR, report outcome and coverage honestly.

Keep brief uncommitted run notes (coverage, unreachable prerequisites, drift, outcome) in scratch.

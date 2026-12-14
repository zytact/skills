---
name: night-shift
description: Schedule a queue of tasks to run unattended, each in its own T3 Code thread and worktree at a set time, while the user is away.
disable-model-invocation: true
---

# Night shift

Schedule a task queue (issues/tasks, start times, skill like `/full-stop`, models) so each thread runs **unattended**. Settle every decision upfront.

## 1. Settle the queue

Read each task. Run `orchestrator_capabilities` to map named models to provider instance, model ID, and effort.

Check fresh-worktree gaps: gitignored local state (e.g. verification browser profile; check skill copy steps), uncommitted default-branch changes (not inherited), and local default branch behind origin (branch from origin).

Ask open items in one batch: fixed clock start times (convert relative ones), latest start time (no launches after), main-thread model/effort if unnamed, shared external resources across providers, and usage gate threshold (default 60% of 5-hour window, reset > 45 min away) plus guarded tasks.

Done when every task has time, branch, and model, and the queue has a latest start time.

## 2. Schedule

Schedules only recur, so each deletes itself on fire. Create one `schedule_task` per task: `fixed_time` and `weekdays` from local fire time (failed delete repeats next week, not tomorrow), bound to this thread, title `<Skill> #<n>`, stable `clientRequestId`.

Fire prompt steps:

1. Find by title via `list_scheduled_tasks` and delete it.
2. **Queue rule.** Run before usage gate. Defer 30 min if `t3_thread_list` shows an unfinished queue thread on the same provider (including usage-paused threads T3 resumes) or a lower-numbered same-provider task has a pending schedule. Provider = billing account (max one active thread per provider in queue order; other providers run in parallel).
3. **Usage gate.** If applicable and tripped, defer to reset + 5 min.
4. Launch via `t3_thread_launch` (title, worktree `baseRef` default branch, new branch, `startFromOrigin: true`, model, `runtimeMode: full-access`, verbatim message between `BEGIN`/`END` markers).
5. Confirm via `t3_thread_read`; on failure, check `t3_thread_list` before retrying.

Deferral: launch nothing; add `<task number>` minutes to deferred time (avoids slot collisions). Past latest start time -> skip; else create a new self-deleting schedule with same title/prompt. Log reason (running thread title, or utilization and reset).

### Fire times

Compute full timestamp (Claude `resets_at` ISO; Codex `reset_at` epoch s), convert to local time, set `fixed_time` and `weekdays` from it (avoids midnight rollover).

### Usage gate

Check billing account's 5-hour window once:

- **Claude.** `claudeAiOauth.accessToken` from `~/.claude/.credentials.json`; GET `https://api.anthropic.com/api/oauth/usage` (`Authorization: Bearer <token>`, `anthropic-beta: oauth-2025-04-20`) for `five_hour.utilization` (%) and `five_hour.resets_at`.
- **Codex GPT.** `tokens.access_token` + `tokens.account_id` from `~/.codex/auth.json`; GET `https://chatgpt.com/backend-api/wham/usage` (`Authorization: Bearer <token>`, `chatgpt-account-id: <account_id>`); read `used_percent` and `reset_at` from `rate_limit.primary_window`/`secondary_window` with `limit_window_seconds` `18000` (neither -> pass).

Read failure passes (note at launch).

### Thread message

Start with `/<skill> <task>` + skill path fallback. Cover: unattended rules (no questions; log decisions in PR/report; stop on real blocker), step-1 worktree setup, per-step models via `delegate_task` (new task + `clientRequestId` per round), shared-resource limits (minimal request budget, report failures instead of retry loops, real data only), sibling tasks + rebase onto origin default branch with checks rerun before final push, and `link_pull_request`.

## 3. Check-in

Add self-deleting `Night shift check-in` at latest start time + 1 typical run (catches failed usage resumes or mid-run stops). Max one thread per task:

- Unfired original schedule: delete, report skipped.
- Pending deferred schedule: leave, report deferred + last reason.
- Deferral past cutoff: leave skipped for user.
- No schedule or thread: report lost (deleted before deferring).
- Running: leave.
- Finished: report PR or blocker.
- Stopped partway: one `t3_thread_send` to resume from stop point; confirm pickup.

End check-in with table (task, thread state, deferrals/reasons, PR, action taken). Done scheduling once all tasks and check-in show in `list_scheduled_tasks` with expected `nextRunAt`.

## Report

Table of time, task, provider, branch, plus latest start time, check-in time, and user prerequisites (e.g. machine awake).

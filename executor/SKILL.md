---
name: executor
description: Read and act on Gmail, Todoist, and Google Calendar via the Executor CLI. Use only when a task needs email, tasks, or calendar.
---

# Executor

Use `executor` in the shell (no MCP or browser) for Gmail, Google Calendar, and Todoist. Commands output JSON. Namespaces: `gmail`, `google-calendar`, `todoist`.

## Commands

- **Discover:** `executor search "<query>" --namespace <ns>` for exact `path` (never guess paths/args). Read app rules once per task: `executor skills --app <ns> --name tools`.
- **Inspect:** `executor describe <path> ...` (up to 20 paths; TS signatures).
- **Call:** `executor call <path> --input '<json>'` (check `.execution.ok`; data in `.execution.value.value`).
- **JS script** (large/chained calls; data in `.execution.value`; quote dashes as `tools["google-calendar"]`):
  ```bash
  executor execute --code 'const r = await tools.gmail.api.users.gmailUsersMessagesList({ accountId: "acc_…", input: { path: { userId: "me" }, query: { q: "is:unread" } } }); return r.messages;'
  ```

## Rules

- **Gmail accounts:** two exist. `executor search --namespace gmail --limit 1` lists `acc_…` IDs and addresses in `.namespaces[].accounts`. Match the named address or ask.
- **Writes:** reads need no approval. Before sending, creating, editing, or deleting, show the exact call and wait (no dry run). On paused `requestId`, show the user then run `executor resume <requestId>` (never retry).
- **Failures:** `NotSignedIn`/`executor whoami` fails: run `executor login` in background, share URL + code, wait for `Connected`. Missing/expired account: reconnect at https://app.executor.sh (Accounts tab), then retry. Missing CLI: tell user; do not install.

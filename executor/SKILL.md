---
name: executor
description: Read and act on the user's Gmail, Todoist and Google Calendar through the Executor CLI. Use only when a task needs the user's emails, Todoist tasks or Google Calendar events.
---

# Executor

The `executor` CLI calls Gmail, Google Calendar and Todoist with the user's accounts, which are connected in hosted Executor. Run it in the shell. Do not use an MCP server or a browser for these apps. Every command prints JSON.

## Find the tool

```bash
executor search "<what you want to do>" --namespace gmail
```

The namespaces are `gmail`, `google-calendar` and `todoist`. Each item has an exact `path`. Never guess a path or argument name. Each app also ships a short skill with its own rules. Read it once per task:

```bash
executor skills --app <namespace> --name tools
```

## Check its inputs

```bash
executor describe <path>
```

This prints the TypeScript signature. Pass `describe` up to 20 paths at once.

## Run it

```bash
executor call <path> --input '<json>'
```

The result is under `.execution.value.value`. Check `.execution.ok` first. For a large result, or when one call's output feeds the next, write a JavaScript program instead and return only what you need:

```bash
executor execute --code 'const r = await tools.gmail.api.users.gmailUsersMessagesList({ accountId: "acc_…", input: { path: { userId: "me" }, query: { q: "is:unread", maxResults: 10 } } }); return r.messages;'
```

The program's return value is under `.execution.value`. A path with a dash is written `tools["google-calendar"]` inside a program.

## Pick the account

The user has two Gmail accounts. `executor search --namespace gmail --limit 1` lists them in `.namespaces[].accounts` as `acc_…` IDs with their addresses. Tools that take an `accountId` need one of those IDs. Match the address the task names. If the task does not say which address, ask the user.

## Ask before writing

Reading is fine. Before anything that sends, creates, edits or deletes, such as sending an email or adding, moving or completing a task or event, show the user the exact call and wait for approval. Executor has no dry run.

If a call returns a paused request with a `requestId`, show it to the user, then run `executor resume <requestId>`. Never repeat the original call.

## When it fails

- Not signed in (`NotSignedIn`, or `executor whoami` fails): run `executor login` in the background, give the user the URL and code it prints, and wait until it says `Connected`.
- An app has no account, or its account expired: tell the user to reconnect it at https://app.executor.sh under that app's Accounts tab, and retry after they finish.
- `executor` is not installed: tell the user. Do not install it.

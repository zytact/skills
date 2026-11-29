---
name: composio
description: Read and act on the user's Gmail, Todoist and Google Calendar through the Composio CLI. Use only when a task needs the user's emails, Todoist tasks or Google Calendar events.
---

# Composio

The `composio` CLI calls Gmail, Todoist and Google Calendar with the user's connected accounts. Run it in the shell. Do not use an MCP server or a browser for these apps.

## Find the tool

```bash
composio search "<what you want to do>" --toolkits gmail,todoist,googlecalendar
```

The JSON output names the tool slugs, a recommended plan and known pitfalls. Follow the plan. Do not pass `--human`, which prints nothing.

## Check its inputs

```bash
composio execute <TOOL_SLUG> --get-schema
```

## Run it

```bash
composio execute <TOOL_SLUG> -d '<json arguments>'
```

A large result goes to a file instead of stdout. The output then has `"storedInFile": true` and an `outputFilePath`. Read that file with `jq` instead of printing all of it.

## Pick the account

The user has more than one Gmail account. Run `composio connections list` and match the `display_name` of each `ACTIVE` account against the address the task names. Pass that account's `word_id` with `--account <word_id>`. If the task does not say which address, ask the user. Ignore accounts whose status is not `ACTIVE`.

## Ask before writing

Reading is fine. Before anything that sends, creates, edits or deletes, such as sending an email or adding, moving or completing a task or event, show the user what will happen and wait for approval. Run the call with `--dry-run` first to preview it.

## When it fails

- Not logged in: run `composio login --no-wait --no-skill-install`, give the user the URL, then run `composio login --poll --timeout 120 --yes --no-skill-install`. Rerun the poll if it times out while the user is still logging in.
- An app is not connected or its account expired: run `composio link <toolkit> --no-wait --no-browser`, give the user the URL, and retry after they finish.
- `composio` is not installed: tell the user. Do not install it.

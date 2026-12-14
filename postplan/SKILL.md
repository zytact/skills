---
name: postplan
description: Upload one HTML file to Postplan when asked, or read a postplan.dev URL.
---

# Postplan

## Upload

```bash
npx postplan upload <plan.html>
```

Return the output URL. Re-running on an edited file updates the same URL and bumps the version (`--draft <draft-id>` targets a specific draft; `--new` creates a new one).

## Read

Fetch via shell only (never web search or browser). Strip any trailing slash, append `/raw` if absent, and run:

```bash
curl --fail --silent --show-error --location --max-time 30 --output /tmp/postplan.html '<raw-url>'
```

Read `/tmp/postplan.html` and continue the user's task. If `curl` fails, report the status/error; do not fall back to search.

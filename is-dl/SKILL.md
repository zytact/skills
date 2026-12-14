---
name: is-dl
description: Drive the is-dl CLI to scrape LinkedIn, Unstop, Y Combinator, and Wellfound, filter and triage listings, track applications and notes, and build tailored 1-page resume PDFs.
disable-model-invocation: true
---

# is-dl

`is-dl` searches LinkedIn, Unstop, Y Combinator, and Wellfound, filters on facts, logs applications/notes, and builds tailored resume PDFs. It never submits applications; the human presses send.

Always pass `--json` (one JSON doc on stdout, logs on stderr; parse stdout only). Use `is-dl --help` for current syntax and `is-dl doctor --json` when anything looks wrong.

## Exit codes

| Code | Meaning | Action |
|---|---|---|
| 0 | ok | continue (still check `meta.sources[]`) |
| 1 | error | read message |
| 2 | usage | fix flags |
| 3 | auth | stop; ask human to run `is-dl login` (or sign in under `--cdp`) |
| 4 | dependency | run `npx playwright install chromium` |
| 5 | aborted | cancelled |
| 6 | config | fix config or profile name |

Never loop-retry exit 3 or 4. In mixed searches, LinkedIn auth/dependency errors appear in `meta.sources[]` while the command exits 0.

## Sources

`search` queries all four boards by default (`--source linkedin,unstop,ycombinator,wellfound` scopes it). `--limit` is per source.

**Exit 0 does not mean every source succeeded.** Check `meta.sources[]` (older runs only have `meta.source`) and tell the human whenever a board failed or was skipped.

- **Unstop:** no auth/browser, ~1s. Always pass `--unstop-roles` (e.g. `software-development,frontend-development,backend-development,full-stack-development`); without it sales/BD dominate. `--unstop-opportunity` picks separate sets (`jobs`, `internships`, `hackathons`, `competitions`; student roles are in `internships`). Drop live test rows ("DO NOT REGISTER" / "Unstop Testing").
- **Y Combinator:** no auth/browser; ignores keywords. `--ycombinator-roles` picks category pages (default `software-engineer`, ~35 listings/page). Filters: `--job-type`, `--remote-only` (separate remote page), `-l`, `--ycombinator-max-experience <years>`, `--ycombinator-skip-us-only`. Carries `companyName`, `locationText`, `descriptionText`, `requirementsText`, `applyUrl` (needs signed-in Work at a Startup account), mostly Full-time with US salary in `pay.amount`. Missing `data-page`/`jobPostings` fails with `Y Combinator may have changed its page format.`
- **Wellfound:** no auth/browser; ignores keywords. `--wellfound-roles` (default `software-engineer`, <=3 pages of ~35; slugs in `--help`). `-l` maps to URL slug (`-l India`, `-l Bangalore`, `-l Remote`; unknown places like `Bangalore, India` fail Wellfound with exit 2). `--remote-only` without `-l` reads the remote page. Supports `--job-type`, `--remote-only`, exclude flags, `blocked-companies`, `--wellfound-max-experience <years>` (unstated minimum counts as 0, so senior roles pass; check titles). `pay.amount` stores yearly figures (`₹9.6L – ₹12L` -> INR 960000-1200000); `requirementsText` holds experience/equity/company; applying needs a Wellfound account. Defaults via config `wellfound-roles`/`wellfound-max-experience` or `IS_DL_WELLFOUND_ROLES`/`IS_DL_WELLFOUND_MAX_EXPERIENCE`.

## Finding listings and LinkedIn

```bash
is-dl search -k "backend developer intern" -l India --limit 50 \
  --remote-only --experience-level Internship \
  --exclude-unpaid --exclude-applied --exclude-seen --json
```

- **LinkedIn soft filters:** `-l`, `--remote-only`, `--experience-level`, and `--job-type` are appended to the query text, so LinkedIn interprets them loosely (verify location/type in results). Always pass `-l` (else LinkedIn reuses last location). Only `--posted-within` is exact.
- **Exclude flags:** `--exclude-unpaid` drops `unpaid`/`token`; `--exclude-applied` drops logged applications; `--exclude-seen` drops jobs shown in earlier saved runs (use on repeat searches; fewer than `--limit` means no new jobs left). `-o -` and `--out <dir>` bypass the run store and never mark jobs seen. Missing-id jobs and reposts (fresh ids) resurface.
- **Profiles and blocks:** use `is-dl search --profile <name> --json`. Config `blocked-companies` skips while paging without using `--limit` slots.
- **LinkedIn pacing and timeouts:** ~10s/listing (8+ min for 50; mixed runs move at LinkedIn's pace). Run one LinkedIn search at a time in the background with a 2-hour timeout (concurrent runs time out / trigger bot checks). `--timeout <ms>` defaults to 30000 (`timeout` config / `IS_DL_TIMEOUT`). On `LinkedIn's job list did not appear within 30s` or nav timeout (common on `-l Europe`), retry once with `--timeout 60000`, else report broken. With `--exclude-seen`, repeats skip known jobs faster. `Giving up after 5 jobs in a row failed to open` = broken layout (report, do not retry); stderr description-timeout warnings mean the same for descriptions.

## Reading output and judging fit

Each listing has:
- `pay: { kind, evidence, amount }`: `kind` is `paid`, `token`, `unpaid`, or `unstated` (`unstated` is neutral and never filtered). `amount` appears on ~43% of Unstop listings, never LinkedIn (LinkedIn pay tags like `7,500 INR/month` may land in `jobType`). Quote `evidence`; read full descriptions rather than trusting tags.
- `locationConflict: { tagged, claimed }`: board tagged Remote but body requires attendance. Never filtered; always flag.
- `source`: board name.

There is no scoring command by design: read descriptions, weigh real experience, shortlist with reasons (never pad), lead with role/company/pay kind/link, flag unpaid/token/location conflicts, and list rejected roles with why.

## Past runs and application log

- `runs rm` deletes the run file only; it does NOT clear `--exclude-seen`.
- Application log is append-only JSONL keyed by `(source, id)` (last record wins). Log immediately after human confirms submission, never before.
- First `apps add` saves `listing.json` in the job's notes dir (`apps show` prints it). If a job is absent from saved runs (exit 2 `No run holds <id>`), write verbatim `title`, `companyName`, `jobUrl`, `descriptionText` to JSON and pass `--listing <file> --source <board>`.
- Follow-ups: `apps list --older-than 10d --status applied`; read the job's notes first.

## Notes

Prefer stdin over `--text` or `--file` (avoids quoting/newline mangling):

```bash
is-dl notes add 4055 --title "Comp and process" --url https://docs.google.com/... --json <<'NOTE'
Stipend 40k/month, 6 months. Three rounds: DSA, system design, culture.
NOTE
```

- **Save verbatim content, not just URLs.** Never summarize or tidy recruiter text or docs (add your own analysis as a separate titled note).
- **`notes edit`** fixes mistakes (truncated paste, wrong title), not process updates (later emails/calls are new notes). **Never call `notes edit` without `--text`, `--file`, or stdin** (it opens `$EDITOR` and hangs). `--title` updates front matter only; single-note jobs need no `--note`.
- **`notes attach`** stores binary/non-text files unchanged (PDF, docx, screenshot); only `notes add` bodies show in `notes show`.
- Omit `--source` for jobs from saved runs; pass `--source` for external ids. Notes live under `notes/<source>/<jobId>/` independently of the app log (`apps show <id>` lists, `notes show` prints bodies, `notes path` prints path; use CLI instead of writing files directly).
- **When to write:** whenever the human shares text or asks, plus ALWAYS write a `Job details` note upon logging an application containing verbatim passages from employer pages, forms, linked docs, and missed listing fields (one heading per page with URL; exclude nav, cookie banners, legal boilerplate, and form Q&A). Do not note merely shortlisted jobs unless asked. Offer to save (with proposed title) when given off-listing terms (pay, duration, bond, equity, location, interview process, take-home, deadline).

## Resume

Call `resume path` for config (`resume/`) and output (`resume/build/<variant>/resume.pdf`); never hardcode. Failed builds preserve the last good PDF. Variant names: `[A-Za-z0-9._-]`, case-insensitively unique.

- `resume.yaml` holds the superset of facts (every bullet has an `id`).
- `variants.yaml` selects via `lead`, `drop`, `tags`. **`drop` takes individual bullet ids**: cut weak bullets or per-entry `Technologies:` lines before dropping whole entries. Add new variants as an 8-line block rather than overloading existing ones.
- Overflow fails loudly (`error: Variant "..." is 2 pages...`): add ids to `drop` and rebuild. Never edit preamble or shrink type.
- **Hard rule: the pipeline selects, never writes.** Every PDF sentence comes verbatim from `resume.yaml`. Reorder, omit, re-tag freely; never invent, embellish, or paraphrase. If a role wants something not in `resume.yaml`, say so instead of changing facts.

## Typical loop and setup

1. `is-dl search --profile <name> --exclude-unpaid --exclude-applied --exclude-seen --json`
2. Check `meta.sources[]`, read descriptions, shortlist with reasons, flag pay/location conflicts.
3. `is-dl notes add <jobId>` / `is-dl notes attach` for hiring docs or briefs.
4. `is-dl resume build --variant <ai|research|fullstack>` for roles worth applying to.
5. Human applies.
6. `is-dl apps add <jobId> --variant <name>`, then write the `Job details` note.

Fresh machine LinkedIn setup: `npx playwright install chromium`, `is-dl login` (requires a real TTY), `is-dl doctor --json`, or pass `--cdp <url|port>` (`IS_DL_CDP`) to reuse a signed-in browser. Unstop, YC, and Wellfound work bare. Resume builds require `tectonic` on PATH (checked by `doctor`; never auto-install or run sudo).

---
name: job-apply
description: Find internships and entry-level jobs with is-dl and apply in the user's browser with tailored resumes, answer-bank fills, and is-dl logging. Use when asked to apply to jobs or on scheduled runs.
disable-model-invocation: true
---

# Job apply

Find fresh listings with `is-dl`, apply to up to 10, and log each. Involve the user only for draft approvals or missing facts.

Read `~/.agents/skills/is-dl/SKILL.md` and `~/.agents/skills/browse/SKILL.md` first. All `is-dl` rules hold (especially: only select resume bullets, never add sentences), except you submit and log instead of waiting for a human unless this is a trial.

## Browser

Drive the browser via `browse`, grouping all run tabs under `--group=job-apply` and passing `--tab=<id>` to follow-up calls. LinkedIn descriptions load late: wait ~6s after `navigate`, click `… more` if shown, then `snapshot --within=body`.

## First run on a machine

Set up any missing private files before continuing.

- **`~/.config/is-dl/answers.md`.** Copy `references/answers-template.md` there. Ask all `<placeholder>`s in one message, fill in the user's words, and leave "Learned answers" empty. Pull existing facts (degree, graduation) from `resume.yaml` to confirm only. Never commit this file; verify git ignores it if `~/.config/is-dl` is tracked.
- **`$APPLICANT_PHONE`.** Ask with country code, add `export APPLICANT_PHONE=<number>` to `~/.secrets` (create if missing), and ensure `. "$HOME/.secrets"` runs in `~/.zshenv` and the Windows PowerShell profile. Store nowhere else.
- **Browser.** Confirm `browse status` is connected. User signs in to LinkedIn, Gmail, Wellfound, and workatastartup.com.
- **is-dl.** Run `is-dl doctor`. If `~/.config/is-dl/resume/resume.yaml` is missing, stop and ask for it.

## Usage gate

Scheduled runs (when the prompt says so, including continuations) check 5-hour and 7-day usage first. Gate trips when 5h >= 80% or 7d >= 93% and reset > 45 min away (if both trip, use later reset).

- **Claude.** If `ANTHROPIC_BASE_URL` is set (CLIProxyAPI; `~/.claude/.credentials.json` returns 401), read `access_token` from every `claude-*.json` with `disabled: false` in the proxy auth dir (`~/.cli-proxy-api`, or `/mnt/c/Users/<user>/.cli-proxy-api` on WSL); trips only if every account trips, using earliest reset. Else use `claudeAiOauth.accessToken` from `~/.claude/.credentials.json`. GET `https://api.anthropic.com/api/oauth/usage` (`Authorization: Bearer <token>`, `anthropic-beta: oauth-2025-04-20`) for `five_hour`/`seven_day` `utilization` (%) and `resets_at`.
- **Codex GPT.** Read `tokens.access_token` and `tokens.account_id` from `~/.codex/auth.json`. GET `https://chatgpt.com/backend-api/wham/usage` (`Authorization: Bearer <token>`, `chatgpt-account-id: <account_id>`). Match `rate_limit.primary_window`/`secondary_window` by `limit_window_seconds` (`18000` = 5h, `604800` = 7d) for `used_percent` and `reset_at` (epoch s). Missing window passes.

Read failure passes (note in report). When tripped:

1. `browse tabs close --group=job-apply` if any run tabs are open.
2. Create one `schedule_task` titled `Job apply continuation` bound to this thread (`fixed_time` = reset + 5 min, `weekdays` = that timestamp's local weekday). Its prompt deletes itself via `list_scheduled_tasks`, then runs `/job-apply` (fallback: this skill path) as a scheduled non-trial continuation for at most `<n>` remaining of 10.
3. End with the report.

Manual runs and trials never defer; if >= threshold, report both windows and ask to proceed.

## Before anything

1. Scheduled runs: run Usage gate first; stop if tripped.
2. `is-dl doctor --json` (uses its own LinkedIn browser/session). Exit 3 = expired: skip all LinkedIn searches and tell the user to run `is-dl login`. Never ask for credentials.
3. Read `~/.config/is-dl/answers.md` and `$APPLICANT_PHONE`; run First run setup if missing.
4. Check the browser before searches: `browse status` (silent > 30s but `browse tabs` replies = connected). If disconnected, stop and report `nextStep`. Navigate `https://www.linkedin.com/feed/ --group=job-apply`, `snapshot`, close tab. Must show feed, not "Sign in"/"Join now". If signed out, still run all searches, apply only to non-LinkedIn jobs, leave LinkedIn jobs `queued`, and ask user to sign in.
5. Run Find searches. Open no browser page while a LinkedIn search runs.

## Find

```bash
is-dl search -k "<role>" --source linkedin -l "<location>" --remote-only \
  --experience-level "Internship,Entry level" --posted-within "Past week" --exclude-unpaid --exclude-applied --exclude-seen --json
```

Run each search in the background with a 2-hour timeout (50 listings can take 50 min; 30-min default kills it) and read its output file.

LinkedIn has no worldwide filter (`-l Worldwide` falls back to account country). Search `India`, `United States`, `Europe` serially, extra roles included (concurrent runs share the account and time out; open no LinkedIn page in the browser during searches).

On navigation or job-list timeout, retry once with `--timeout 60000`, then skip and report that location. Never retry a 3rd time, or exit 3 or 4. Exit 3 stops further LinkedIn searches; tell the user to run `is-dl login`.

Search `software engineer` in all three locations first. Only if short of candidates, search one more role across all three in order: `full stack developer`, `AI engineer`, `forward deployed engineer`. Skip Unstop. Dedupe `jobId`, and keep one listing per company and role (best match, remote first).

Every run, also search Y Combinator and Wellfound (no browser; may run alongside LinkedIn):

```bash
is-dl search -k software --source ycombinator --ycombinator-skip-us-only \
  --ycombinator-max-experience 1 --exclude-unpaid --exclude-applied --exclude-seen --json
```

```bash
is-dl search -k engineer --source wellfound -l India --wellfound-max-experience 1 \
  --exclude-seen --exclude-applied --exclude-unpaid --json
```

Judge YC and Wellfound from `descriptionText`/`requirementsText` without opening pages. Most are full-time with yearly `pay.amount` (use job pay rule) and count as after-graduation when on-site/hybrid. On Wellfound, unstated experience counts as 0, so drop senior/lead/staff titles; always use returned `jobUrl` with slug (`https://wellfound.com/jobs/<id>` 404s).

Keep `--posted-within` with `--exclude-seen` so search does not page into old on-site results. Write kept candidates to `pending.json` before applying.

### Keep rules

Read descriptions (pay label misses text-stated pay). Keep only if all hold:

- **Remote or after-graduation.** `--remote-only` only ranks, so drop `jobType` `On-site`/`Hybrid` unless after-graduation. Reject required office attendance, work auth/residence/enrollment outside India, non-English working language, or forms asking to work from a named office. Optional perks (`locationConflict` from an office gym) pass.
- **After-graduation.** On-site/hybrid starting July 2027 (all on-site/hybrid YC/Wellfound listings, plus LinkedIn roles hiring 2027 grads or starting after June 2027). Replaces remote and hours rules. Keep if in India, or abroad without `US citizen/visa only` or local citizenship/residence rules. Dual roles (`Bangalore / Remote (India)`) stay if either rule passes; if only after-graduation passes, apply for July 2027 start using `answers.md` after-graduation start/relocation lines.
- **Pay.** Paid or unstated. Internships >= INR 5,000/month (including "up to", performance, incentive). Non-internships >= INR 40,000/month base or >= INR 8 LPA CTC (never treat CTC as base unless stated). Unpaid, lower pay, or forms asking to work unpaid -> reject.
- **Resume fit.** Skip roles needing years of experience or languages/fields absent from resume (Java, embedded). Missing framework is fine if language matches (Django fits Python + FastAPI).
- **Named real employer.** Skip unnamed companies, internship mills (India-only interning/skilling/mentoring outfits like internmo, Skillzenloop, Unified Mentor, or "structured internship program" templates with certificates and performance "up to" stipends), and aggregators ("apply with AI" like Remote Hunter, TalentHop, or agency reposts like Superworq leading to another board/signup). Block rejected mills/aggregators in `blocked-companies`: read `is-dl config get blocked-companies --json` (exit 6 = empty), then `is-dl config set blocked-companies "<a>,<b>,<new>"`.
- **Hours.** Must fit `answers.md` (flexible/async, part-time, or <= ~40h/wk). Skip higher hours or fixed weekday class-time hours ("8 hours a day on weekdays", frequent daytime live check-ins). Unstated or plain `Full-time` stays.

Fewer than 10 kept listings is fine; never pad.

## Browser checks

After all LinkedIn searches finish:

1. Re-check LinkedIn in the browser (Before anything step 4).
2. Read `~/.local/state/job-apply/pending.json`. Apply first to `queued` and user-answered `stopped` entries (count toward 10). Leave `drafted` for the user; never resubmit `interrupted`.
3. After the last application, check remaining `pending.json` entries for closed listings.

LinkedIn rate-limits or signs out the browser (sometimes 429) on rapid opens or Easy Apply. Open LinkedIn pages only when needed, waiting 15 to 20s between opens. If signed out mid-run ("We couldn't submit your application" or sign-in form), skip remaining LinkedIn jobs (including external-apply links, which need login), leave them `queued`, finish non-LinkedIn jobs (YC, Wellfound, email), and tell the user to sign in.

### Closed listings

Closed means the page says closed/no longer accepting or is gone, or a YC `id` is missing from company `jobPostings` (check via `curl`, not browser). On a LinkedIn same-company same-role repost, update `jobId` and `url` and keep; else remove as rejected without asking.

## Apply

Process kept listings one at a time.

1. **Variant.** Add `<company>-<role>` to `variants.yaml` (copy existing block; change only `headline`, `lead`, `drop`). Build with `is-dl resume build --variant <name> --json` and take output PDF path; fix overflow by dropping bullets per `is-dl`.
2. **Open.** `browse navigate <url> --group=job-apply` and `snapshot`; handle closed listings. For YC, open `https://www.workatastartup.com/jobs/<jobId>` (`applyUrl` hits the profile wizard). LinkedIn Apply pointing to `ycombinator.com`/`workatastartup.com` is a YC job: fetch `https://www.ycombinator.com/companies/<slug>` (`data-page` JSON `jobPostings`) for `id` -> `jobId`, set `source` to `ycombinator` (reject if absent).
3. **Enter apply flow.** Click Easy Apply or Apply. External sites allowed without new accounts (already-signed-in sites like Google Forms are fine). Google sign-in (e.g. Google Careers) must use `resume.yaml`'s contact email only; stop if absent in the browser. Append `?authuser=<email>` to Google Forms URLs. If the employer's site differs from the board on location, pay, or hours, employer site wins; re-judge and reject if needed. Email-only listings -> Email drafts.
   - **YC.** Signed-in shows user's name beside "My profile"; if "Sign in", stop all YC jobs and ask user to sign in to workatastartup.com. Snapshots miss Apply; click `a` with exact text `Apply` via `eval`. Dialog takes >= 50-char founder message. On qualifications warning, re-check keep rules and continue if passing. Never click Send (Drafts).
   - **Wellfound.** If `Log In` and `Sign Up` show, stop all Wellfound jobs and ask user to sign in.
   - **Easy Apply.** If no dialog opens immediately, wait 3s and snapshot before clicking again (second click closes it and prompts "Save this application?"; pick Discard and restart).
4. **Fill.**
   - Copy facts verbatim from `answers.md` (overrides `resume.yaml` in forms; never edit `resume.yaml`). Never round, stretch, or guess.
   - `$APPLICANT_PHONE` starts with `+91`; with a separate country code field, pick India and omit `+91`.
   - Upload built PDF from `%TEMP%` per `browse`. On LinkedIn, click "Upload resume" first, `upload`, snapshot to verify new radio is selected. For sites creating file inputs on click (native picker), override `HTMLInputElement.prototype.click` via `eval` to append input to DOM, click upload via `eval`, then `upload`. For Google Forms (`docs.google.com/picker` iframe), set hidden `input[type=file]` via `DataTransfer` created inside that iframe.
   - LinkedIn Easy Apply snapshots truncate at 80 items (past resumes); read fields via `eval` on `dialog[open]`. Yes/No radios have empty `<label>`s; read parent element.
   - Reject job if site upload/submit errors twice.
   - Skill years come only from resume (coursework/personal projects < 1 yr; number-only fields take whole completed years -> `0`). Overwrite LinkedIn prefills.
   - Uncheck "Follow company" and other non-application prechecked boxes.
   - Short free-text (<= ~3 sentences): write from `resume.yaml` and listing facts only. Longer -> Drafts.
   - Multi-page Easy Apply: fill, Next/Review, snapshot, repeat.
5. **Review.** Snapshot final page and check all fields. In a trial, stop here, show `screenshot`, list filled values, wait for user (`--keepOpen`). On captcha ("I'm not a robot", puzzle), do not submit; stop for captcha handoff.
6. **Submit.** Note `performance.getEntriesByType('resource').length` via `eval`, click Submit, snapshot confirmation (take `screenshot` if shadow DOM hides it). If unchanged and count did not grow, run `requestSubmit()` on button's form via `eval` once. If sent with no confirmation in 60s, do not resubmit; if `script[src]` matches `recaptcha`, `hcaptcha`, or `turnstile`, stop for captcha handoff, else mark `interrupted`.
7. **Log.** Run Log commands below.
8. **Close.** `browse tabs close --tab=<id>`. On scheduled runs, re-run Usage gate before next listing.

Close remaining `--group=job-apply` tabs at run end unless a captcha handoff waits.

### Scripts

One-offs go in session scratchpad (or `/tmp/job-apply/`). Reusable scripts go in `~/.local/share/job-apply/scripts/`, taking job-specific values as args, with a 1-line summary and usage in its `README.md`. Read `README.md` first to reuse or improve existing scripts. Report added/changed reusable scripts.

### When to stop on a job and ask

Stop and move on for:

- Cover letter, or question absent from `answers.md` and `resume.yaml`.
- Personal info (health, disability, family, salary history, references).
- New account, assessment, test, video, payment, or joining a group/community (WhatsApp).
- Captcha/security check. Never retry or solve; save all filled field/value pairs in `question` prefixed `Captcha:`.

Save exact question and link in `pending.json`; list at run end. When answered, append reusable facts (not cover letters) under "Learned answers" in `answers.md` in user's words.

#### Captcha handoff

When asked for a stopped captcha job, refill from saved values, leave final page unsolved, call `browse handoff "Solve the captcha and submit, then click Continue." --tab=<id>`, and wait. On return, `snapshot` confirmation, log, and close tab (if closed unsent, keep stopped).

### Drafts

Draft unsent for user approval: every YC founder message, every email application, and form answers > ~3 sentences. Save in `pending.json` as `drafted` with `message` (plus `question` for forms, or `to` and `subject` for email). Counts toward 10.

YC needs only the founder message (profile holds resume): skip variant build/upload, close dialog unsent. Forms: fill rest unsent.

Read `~/.agents/skills/write-message/SKILL.md` before drafting. Write 4 to 6 sentences (~80 to 120 words), listing asks first: open with why this role or company fits, explain the most relevant project in plain speech rather than resume bullets, and group school/graduation, start date, and relocation/visa together at the end. For form answers, answer the question asked using the same facts. Use only `resume.yaml` and `answers.md` facts; make no new claims.

#### Email drafts

Use `resume.yaml` contact email. Navigate `https://mail.google.com/mail/?authuser=<address>` (`--group=job-apply`); title must end `<address> - Gmail`, else stop all email jobs and ask user to sign in.

1. Navigate `https://mail.google.com/mail/?authuser=<address>&view=cm&fs=1&to=<to>&su=<subject>&body=<body> --tab=<id>` (URL-encoded, `%0A` newlines; default subject `<role> application - <name>`).
2. `snapshot` once settled, copy built PDF to `%TEMP%`, `browse upload` to `Filedata`.
3. Snapshot until `Attachment resume.pdf added` and `Draft saved`, then `browse tabs close --tab=<id>` (Discard freezes tab).
4. Check `https://mail.google.com/mail/?authuser=<address>#drafts` lists subject; redo from step 1 if lost.

#### Approval

Act immediately on user's reply. Approved (with edits): open job, refill, submit/Send, confirm sent, log. Email: open `#drafts`, click subject, apply edits, verify `resume.pdf` attached, Send, wait for `Message sent` (channel `Email to <to>`). Rejected: delete from `pending.json`. Unanswered: keep.

## Log

`~/.local/state/job-apply/pending.json` holds unlogged jobs as a JSON array: `jobId`, `source`, `url`, `company`, `role`, `variant`, `pdf`, `status` (`queued`, `stopped`, `drafted`, `interrupted`), `question` (stopped/form draft), `message` (drafted), `to`/`subject` (email draft), `sent` (interrupted: site + all submitted fields). Keep current; remove once logged or rejected. When rejecting a job with a variant, delete its `variants.yaml` block and build folder (parent of `pdf`) unless `is-dl apps list --json` has a logged app using `variant`. Stopped jobs keep variants.

Never resubmit `interrupted` jobs (excluded from 10); wait for user. If sent, log from `sent` and remove; if not, set `queued`.

Right after confirmation (adding `--source ycombinator` or `--source wellfound` when applicable):

```bash
is-dl apps add <jobId> --variant <name> --json
is-dl notes add <jobId> --title "Job details" --url <listing url> --json <<'NOTE'
...
NOTE
is-dl notes add <jobId> --title "Application answer and resume sent" --json <<'NOTE'
...
NOTE
```

Exit 2 (`No run holds`, e.g. reposts, LinkedIn-found YC jobs) -> pass `--listing` per `is-dl`.

`Job details` note follows `is-dl`, covering listing, employer site/form, and linked role pages; write immediately when marking `interrupted`. `Application answer and resume sent` note records verbatim for interviews: date applied, channel (Easy Apply or site), every screening Q&A, variant name/headline/PDF path/`lead`/`drop`, and 1-line fit.

## Report

End every run with:

- Applied jobs: company, role, link, variant, self-written answers.
- Waiting jobs once each (all `stopped`/`drafted`/`interrupted` in `pending.json`): unchanged carryovers get 1 line (company, role, link, need); new/changed get:
  - **Stopped.** What is needed.
  - **Drafted.** Above draft: 2 to 3 sentences on company (stage, funding, size if stated) + links to job, website, LinkedIn (YC: `curl https://www.ycombinator.com/companies/<slug>` `data-page` JSON `one_liner`, `website`, `linkedin_url`; LinkedIn: listing company link + website). Then company, role, question or `to`/`subject`, verbatim draft, approval ask.
  - **Interrupted.** Link, what was sent, ask whether it went through.
- Rejected listings (1-line reason each) and closed/reposted pending entries.
- Applied count out of 10.
- Added/changed scripts in `~/.local/share/job-apply/scripts/`.
- Usage gate deferral details (utilization, reset, continuation time) if deferred.
- Feedback file link and count of notes added.

## Feedback

When this skill or `browse` is unclear, wrong, or missing something, append a 1-line note under a date heading in `~/.local/state/job-apply/feedback.md` naming the job or command (skip substantive duplicates).

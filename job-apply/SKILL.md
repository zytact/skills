---
name: job-apply
description: Find internships and entry-level jobs with is-dl and apply to them in the user's Helium, uploading a tailored resume, answering screening questions from the user's answer bank, and logging each submission in is-dl. Use when asked to apply to jobs, or when a scheduled application run fires.
disable-model-invocation: true
---

# Job apply

One run finds fresh listings with is-dl, applies to up to 10 of them, and logs each one. The user is only needed to approve drafts and when a form asks for something you cannot answer from what you have.

This skill builds on `is-dl`. Read its skill file (`~/.agents/skills/is-dl/SKILL.md`) before the first command. Its rules hold here, above all that a resume only selects bullets and never gains a sentence. One rule is overridden: is-dl says a human presses send. Here you submit and log, except in a trial.

## The browser

Applications go through the user's own Helium, driven by the `browse` CLI through the `helium` skill, which carries their LinkedIn, Google and other logins. Read its skill file (`~/.agents/skills/helium/SKILL.md`) before the first browser command. Group every tab a run opens under `--group=job-apply` and pass `--tab=<id>` to every follow-up command on that tab.

A LinkedIn listing loads its description late. Wait about 6 seconds after `navigate`, click "… more" if the description shows one, then snapshot with `--within=body`.

## First run on a machine

A new machine lacks the user's private files. Set up whatever is missing, then continue with the run.

- **`~/.config/is-dl/answers.md`.** Copy `references/answers-template.md` from this skill's folder there. Ask the user for every `<placeholder>` in one message, fill in their answers in their words, and leave "Learned answers" empty. Take anything the resume already states, such as degree and graduation, from `resume.yaml` and ask only to confirm it. Never put the file in a git repository; if `~/.config/is-dl` is a dotfiles-managed folder, check that the repo ignores `answers.md`.
- **`$APPLICANT_PHONE`.** Ask the user for the number with country code. Add `export APPLICANT_PHONE=<number>` to `~/.secrets`, creating it if needed, and make sure every shell loads it: `. "$HOME/.secrets"` in `~/.zshenv`, and on Windows the PowerShell profile too. Never write the number anywhere else.
- **Helium.** Confirm `browse status` reports the extension connected. The user signs in to LinkedIn, Gmail, Wellfound and workatastartup.com in Helium.
- **is-dl.** `is-dl doctor` covers it. A missing resume (`~/.config/is-dl/resume/resume.yaml`) is the user's to supply; stop and say so.

## Usage gate

A run lasts 30 minutes or more and uses a few percent of the weekly limit, so a scheduled run first checks the model's 5-hour and 7-day usage windows. A scheduled run is one whose prompt says so, including a continuation. The gate trips when the 5-hour window is at 80% or more, or the 7-day window at 93% or more, and that window resets more than 45 minutes from now. When both trip, the later reset counts.

Read the window of the account the run's own model bills to:

- **Claude models.** When `ANTHROPIC_BASE_URL` is set, the run goes through CLIProxyAPI, and `~/.claude/.credentials.json` holds a stale token that returns 401. Read the proxy's accounts instead: every `claude-*.json` in its auth folder whose `disabled` is false, taking `access_token`. The folder is `~/.cli-proxy-api` on the machine that runs the proxy, which is Windows for a WSL run (`/mnt/c/Users/<user>/.cli-proxy-api`). The proxy spreads load across accounts, so the gate trips only when every account trips, and the earliest of their reset times counts. Without `ANTHROPIC_BASE_URL`, take `claudeAiOauth.accessToken` from `~/.claude/.credentials.json`. Either way, GET `https://api.anthropic.com/api/oauth/usage` with `Authorization: Bearer <token>` and `anthropic-beta: oauth-2025-04-20`. Use `utilization` (a percentage) and `resets_at` from `five_hour` and from `seven_day`.
- **GPT models through Codex.** Take `tokens.access_token` and `tokens.account_id` from `~/.codex/auth.json` and GET `https://chatgpt.com/backend-api/wham/usage` with `Authorization: Bearer <token>` and `chatgpt-account-id: <account_id>`. Of `rate_limit.primary_window` and `rate_limit.secondary_window`, the one with `limit_window_seconds` 18000 is the 5-hour window and the one with 604800 is the 7-day window. Use each one's `used_percent` and `reset_at` (epoch seconds). A window that is missing has no limit and passes.

If the read fails, the gate passes and the report notes the failure.

When the gate trips:

1. Close open run tabs with `browse tabs close --group=job-apply` if any are open.
2. Create one `schedule_task` titled `Job apply continuation`, bound to this thread: `fixed_time` at the reset time of the window that tripped plus 5 minutes, with `weekdays` set to that time's local weekday, not today's. Its prompt tells the run to find the task by title with `list_scheduled_tasks` and delete it, then run `/job-apply` (fallback: this skill file's path) as a scheduled, non-trial continuation that applies to at most `<n>` jobs, where `<n>` is what remains of the original run's 10.
3. End with the report.

A run the user starts by hand, and every trial, does not defer. At or over either threshold, it reports both windows and asks whether to go ahead.

## Before anything

1. On a scheduled run, the usage gate. If it trips, do nothing else.
2. `is-dl doctor --json`. is-dl searches LinkedIn in its own browser with its own stored session, separate from Helium. Exit 3 means that session expired: run no LinkedIn searches this run, and tell the user to run `is-dl login` in a terminal. Never ask for credentials.
3. Read `~/.config/is-dl/answers.md`. It holds every fact you may put in a form. The phone number is in `$APPLICANT_PHONE`. If either is missing, set it up as "First run on a machine" says.
4. Check Helium before the first search, while no search holds the LinkedIn account. Run `browse status`. If it gives no answer within 30 seconds but `browse tabs` answers, the extension is connected. Then `browse navigate https://www.linkedin.com/feed/ --group=job-apply`, `snapshot`, and close the tab. The page must show the feed, not "Sign in" or "Join now". If Helium is disconnected, stop the run and report the `nextStep` `browse status` gave. If LinkedIn is signed out, still run every search, then apply only to jobs that need no LinkedIn page, leave the LinkedIn ones `queued`, and tell the user to sign in to LinkedIn in Helium.
5. Run the searches in Find. Open no browser page while a LinkedIn search runs; see Browser checks.

## Find

```bash
is-dl search -k "<role>" --source linkedin -l "<location>" --remote-only \
  --experience-level "Internship,Entry level" --posted-within "Past week" --exclude-unpaid --exclude-applied --exclude-seen --json
```

A search takes 2 to 5 minutes, sometimes more, and a full 50-listing run can take 50. Run each search as its own background job with a 2-hour timeout, and read its output file when the job finishes. A foreground or default-timeout job gets killed at 30 minutes and loses the listings it had collected.

LinkedIn searches one place at a time. It has no worldwide option, and `-l Worldwide` falls back to the account's country. Use these locations, one search each: `India`, `United States`, `Europe`. Run LinkedIn searches one at a time, extra roles included: start the next only after the previous one finishes. Each opens its own logged-in browser on the same LinkedIn account, and concurrent ones fail with job-list and `page.goto` timeouts. Helium is signed in to that account too, so it opens no LinkedIn page while a LinkedIn search runs.

When a search fails with a navigation or job-list timeout, run it once more with `--timeout 60000`. If the retry fails too, skip that location for this run and say so in the report. Never retry a third time, and never retry exit 3 or 4. Exit 3 means is-dl's LinkedIn session expired: run no more LinkedIn searches this run, and tell the user to run `is-dl login`.

Search software engineer in all three locations first. LinkedIn's search matches meaning, so a second role in the same location mostly repeats the first search's listings and then returns on-site ones. Only if you are still short of candidates, search one more role across the three locations, in this order: full stack developer, AI engineer, forward deployed engineer. Skip Unstop. A search can return the same `jobId` twice; keep one. A company can also post one role under several ids, for other cities or contract types. Keep one listing per company and role: the one the keep rules favor most, remote first.

Also run one Y Combinator search every run. It may run alongside a LinkedIn search:

```bash
is-dl search -k software --source ycombinator --ycombinator-skip-us-only \
  --ycombinator-max-experience 1 --exclude-unpaid --exclude-applied --exclude-seen --json
```

It needs no browser and finishes in under a minute. Its listings are mostly full-time jobs with an annual USD range in `pay.amount`, so judge pay by the job rule below. Judge each one from its `descriptionText` and `requirementsText` instead of opening the page. It returns on-site and hybrid listings too, because Y Combinator is where the user also looks for a job after graduating (see below).

Run one Wellfound search every run too. It may also run alongside a LinkedIn search:

```bash
is-dl search -k engineer --source wellfound -l India --wellfound-max-experience 1 \
  --exclude-seen --exclude-applied --exclude-unpaid --json
```

It needs no browser. Most of its listings are full-time and on-site in India, with a yearly range in `pay.amount`, and they count as after-graduation listings the same way Y Combinator's do. A listing that states no minimum experience counts as 0 years, so read the title and drop senior, lead and staff roles. Judge each one from its `descriptionText` and `requirementsText`. Its `url` is the `jobUrl` the search returns, with the slug; `https://wellfound.com/jobs/<id>` is a 404.

`--exclude-seen` hides every listing a search has returned before, opened or not. Keep `--posted-within`: without it, the search pages past the seen listings into months-old on-site results. Before you start applying, write the kept candidates to `pending.json` (see Log), so an interrupted run does not lose them.

Judge each listing by reading its description, as the is-dl skill describes. The pay label misses pay stated in the text, so read for it. Keep a listing only if all of these hold:

- Actually remote, or an after-graduation listing (see below). `--remote-only` only adds "remote" to the query text, which LinkedIn ranks by but does not enforce, so first drop listings whose `jobType` says `On-site` or `Hybrid`. Among the rest, required office attendance rules it out. So does anything the user cannot meet from India: work authorization or residence in another country, enrollment at a university there, or a working language other than English. Many United States and Europe listings have one of these. A listing that states none of them stays in. A form question asking whether you can work from a named office also rules the job out; reject it then. A `locationConflict` raised by an optional perk, such as an office gym, does not.
- Paid or pay unstated. An internship counts when its stated pay is at least INR 5,000 a month, including "up to", performance-based and incentive stipends. A job that is not an internship (contract, part-time, full-time) counts at INR 40,000 a month or more in base pay, or INR 8 LPA or more in CTC. Indian listings often quote CTC; never read a CTC as base pay unless the listing says so. Unpaid and smaller amounts are out. A form question asking whether you will work unpaid means the job is unpaid; reject it.
- A fit for the resume. Skip roles that need years of experience, or a language or field the resume does not show, such as Java or embedded systems. A framework the resume lacks is not a reason to skip when the resume shows its language. A Django role fits a resume with Python and FastAPI.
- A named company. Skip a listing with no company name.
- A real company hiring for its own product or clients. Skip internship mills: India-only outfits whose name is built around interning, skilling or mentoring (internmo, Skillzenloop, Unified Mentor), and listings that sell a "structured internship program" for freshers with a certificate, a performance-based "up to" stipend and the same template posted for many roles. Skip aggregators too: "apply with AI" services such as Remote Hunter and TalentHop, and agency reposts such as Superworq, whose Apply leads to another job board or a sign-up instead of the employer. Add each mill and aggregator you reject to is-dl's `blocked-companies`, so no later search returns it. `config set` replaces the whole list, so read it with `is-dl config get blocked-companies --json` first (exit 6 means it is empty), then pass the old names plus the new one as one comma-separated string: `is-dl config set blocked-companies "<a>,<b>,<new>"`.

An after-graduation listing is an on-site or hybrid role the user would start in July 2027, after graduating. Every on-site or hybrid Y Combinator or Wellfound listing counts as one, and so does a LinkedIn listing that says it hires 2027 graduates or starts after June 2027. It replaces the remote rule: keep it when the office is in India, or abroad with a visa line that does not say `US citizen/visa only` and nothing else that needs citizenship or residence there. The hours rule below does not apply to it. A listing that offers both, such as `Bangalore / Remote (India)`, is kept when it passes either rule; when only the after-graduation rule passes, apply for a July 2027 start. On its form, answer start date and relocation from the after-graduation lines in `answers.md`.

Hours decide. Keep a listing when its hours fit the user's, as `answers.md` states them: flexible or async hours, part-time, or up to about 40 hours a week. Skip it when it needs more, or fixed working hours during the user's weekday classes. Hours pinned to each weekday, such as "8 hours a day on weekdays", and live check-ins every few hours through the day both count as fixed daytime hours. A listing that states no hours, or only says `Full-time`, stays in. If a form asks about hours or a start date, answer from `answers.md`.

Fewer good listings than the limit is fine. Never pad.

## Browser checks

Once every LinkedIn search has finished, extra roles included:

1. Check LinkedIn in Helium again, as Before anything step 4 does. Never ask for credentials.
2. Read `~/.local/state/job-apply/pending.json` if it exists. Apply first to the `queued` jobs and to `stopped` jobs the user has since answered. They count toward the run's 10. A `drafted` job waits for the user; see Drafts. Never resubmit an `interrupted` job; see Log.
3. After the run's last application, check every other entry in `pending.json` for a closed listing, as Closed listings describes.

LinkedIn signs Helium out, sometimes with a 429, after many LinkedIn pages in a row or during an Easy Apply flow. Open a LinkedIn page only when a step needs it, and wait 15 to 20 seconds between LinkedIn page opens. If it signs out mid-run, a submit fails with "We couldn't submit your application" or a page shows a sign-in form. Then skip every remaining LinkedIn job, including those whose Apply goes to the company's website, since those links work only while signed in, and leave them `queued`. Keep going with the jobs that need no LinkedIn page, such as Y Combinator, Wellfound and email jobs, and finish the run. The report tells the user to sign in to LinkedIn in Helium.

### Closed listings

A listing has closed when it or its apply page says it is closed or no longer accepting applications, or is gone. A Y Combinator job has closed when its `id` is missing from the company's `jobPostings` (see Apply step 2); check that with `curl`, not the browser. When LinkedIn has a repost by the same company with the same role, put the repost's `jobId` and `url` in the entry and keep it. Otherwise remove the entry as Log describes for a rejected job, without asking the user.

## Apply

For each kept listing, one at a time:

1. Add a variant to `variants.yaml` named `<company>-<role>`, by copying an existing block and changing only `headline`, `lead` and `drop`. Build it with `is-dl resume build --variant <name> --json` and take the PDF path from its output. Fix overflow by dropping bullets, as the is-dl skill says.
2. `browse navigate <url> --group=job-apply` for the listing and `snapshot`. If it has closed, handle it as Closed listings says and move on. For a Y Combinator job, navigate to `https://www.workatastartup.com/jobs/<jobId>` instead. Its `applyUrl` only leads to the profile wizard. A LinkedIn listing whose Apply goes to `ycombinator.com` or `workatastartup.com` is a Y Combinator job too: find the role on the company's page (`https://www.ycombinator.com/companies/<slug>`, its `jobPostings` in the `data-page` JSON) and continue with its `id` as the `jobId` and `source` set to `ycombinator`. If the role is not there, it has closed; reject it.
3. Click Easy Apply, or Apply when it leads to the employer's site. External sites are fine, but only those that need no new account. A site you are already signed in to, such as Google Forms, is fine. A site's Google sign-in, such as Google Careers, uses only the Google account whose address is the contact email in `resume.yaml`, never another account Helium has. If Helium is not signed in to that account, stop on the job. Open a Google Form with `?authuser=<that address>` added to its URL, or it records whichever account Helium picks. When the employer's site describes the role, read that description before the form. Where it differs from the board listing on location, pay or hours, the employer's site wins: judge the job again by the keep rules and reject it if it fails. If the listing only gives an email address, write a Gmail draft; see Email drafts. On a Y Combinator job page, a signed-in user's name shows next to "My profile". If the page shows "Sign in" there instead, stop on every Y Combinator job this run and tell the user to sign in to workatastartup.com in Helium. Snapshots miss its Apply link, so click it with `eval`: the `a` element whose text is exactly `Apply`. It opens a dialog with one message to the founder, at least 50 characters, and a Send button. Write the message as Drafts describes. When the dialog says the qualifications might not match, re-check the listing against the keep rules and go ahead if it still passes. Never click Send on a run; see Drafts. A Wellfound job page that shows `Log In` and `Sign Up` is signed out: stop on every Wellfound job this run and tell the user to sign in to wellfound.com in Helium. If Easy Apply does not open a dialog right away, wait 3 seconds and snapshot before clicking again. A second click on an open form closes it and asks "Save this application?"; answer Discard and start over.
4. Fill the form:
   - Contact fields and screening questions come from `answers.md`. Copy the facts. Do not round, stretch or guess. Where `answers.md` and `resume.yaml` disagree, `answers.md` wins in forms. Never edit `resume.yaml` to match.
   - `$APPLICANT_PHONE` already starts with `+91`. When the form has its own country code field, pick India there and enter the number without `+91`.
   - Upload the built PDF from `%TEMP%`, as the helium skill says. On LinkedIn, click "Upload resume" first so the file input exists, then `upload`. Snapshot and check the new file's radio is the selected one. Some sites create the file input only on click and open the native file chooser instead, so no `input[type=file]` exists to `upload` to. Override `HTMLInputElement.prototype.click` with `eval` so it appends the input to the page, click the upload button from `eval`, then `upload` to the new input. A Google Forms file question opens a `docs.google.com/picker` iframe; set its hidden `input[type=file]` with a `DataTransfer` built inside that iframe.
   - A LinkedIn Easy Apply snapshot lists every past resume and stops at 80 items, hiding the questions. Read the fields with `eval` on `dialog[open]` instead. Its Yes/No radios have empty `<label>`s; the answer text sits in the parent element.
   - When a site's own upload or submit fails with an error twice, the site is broken. Reject the job.
   - Years of experience with a skill: count only what the resume shows. Coursework and personal projects count as under one year. A field that only takes a number gets whole completed years, so `0` for under one year. LinkedIn prefills these from past applications; overwrite every prefilled answer with what the resume shows.
   - Uncheck "Follow company" and any other prechecked box that is not part of the application.
   - Short free-text answers, up to about 3 sentences, you write yourself from facts in `resume.yaml` and the listing. Never claim anything the resume does not show. A longer one, such as "explain the projects you have done", you draft for the user; see Drafts.
   - Easy Apply runs over several pages. Fill, click Next or Review, snapshot, repeat.
5. On the last page before submit, snapshot and check every field against what you meant to send. If it shows a captcha, such as an "I'm not a robot" checkbox or a puzzle, do not submit. Stop on the job for a captcha handoff.
6. Submit, then snapshot and confirm the page says the application was sent. Without that confirmation it did not happen. A snapshot misses text inside shadow DOM, so when it shows no confirmation, take a `screenshot` before deciding. A Submit `click` can do nothing: note `performance.getEntriesByType('resource').length` with `eval` before it, and if the page is unchanged and the count has not grown, `eval` `requestSubmit()` on the button's form once. If nothing confirms within 60 seconds of a submit that did send, do not resubmit. If the page loads a captcha script (`eval` for a `script[src]` containing `recaptcha`, `hcaptcha` or `turnstile`), the captcha most likely rejected it. Stop on the job for a captcha handoff. Otherwise mark the job `interrupted`, as Log describes.
7. Log it, as described below.
8. Close the tab with `browse tabs close --tab=<id>`. On a scheduled run, run the usage gate before the next listing.

Close any remaining tabs with `browse tabs close --group=job-apply` when the run ends, unless a captcha handoff is waiting on the user.

### Scripts

Write a script when it saves work, in one of two places:

- The session's scratchpad folder for a one-off: anything tied to one job or this run. Use `/tmp/job-apply/` when the session gives no scratchpad. Either may be gone by the next run.
- `~/.local/share/job-apply/scripts/` for a script future runs will reuse. It must take every job-specific value as an argument. List it in that folder's `README.md`, one line on what it does and its usage, and keep that line current when you change it.

Read that `README.md` before writing a new script, and use or improve a script it lists instead of writing a second one. The report names every script you added or changed there.

When the user's prompt says this is a trial, stop at step 5 for every job instead. Show a `screenshot`, list what you filled in, and wait for the user to say submit. Keep the tab open with `--keepOpen` while you wait.

### When to stop on a job and ask

Stop on a job and move to the next one when it needs any of these:

- A cover letter.
- A question whose answer is not in `answers.md` and not in the resume.
- Something personal: health, disability, family, salary history, references, or anything you would not say on the user's behalf.
- A new account, an assessment, a test, a video, a payment, or joining a group or community such as WhatsApp.
- A captcha or security check. Do not retry it, and never try to solve one. Record every field you filled and its value in the entry's `question`, starting with `Captcha:`, so the job can be handed off.

Record it in `pending.json` with the exact question and a link. At the end of the run, list each stopped job.

#### Captcha handoff

When the user asks for a stopped captcha job, navigate to it and redo every fill from the values recorded in its entry. Leave the tab on the last page with the captcha unsolved and nothing submitted, call `browse handoff "Solve the captcha and submit, then click Continue." --tab=<id>`, and wait for it to return. Once the user continues, `snapshot` that tab, confirm the page says the application was sent, log it as below, then close the tab with `browse tabs close --tab=<id>`. If they close the tab without submitting, the job stays stopped.

When the user answers, add each reusable fact under "Learned answers" in `answers.md` in their words, so the same question never reaches them twice. A cover letter is not a reusable fact.

### Drafts

The user approves three kinds of text before it goes out: every Y Combinator founder message, every email application, and any form answer longer than about 3 sentences. Draft it, do not send it, and record the job in `pending.json` as `drafted` with the `message`, plus the form's `question` for a form answer, or `to` and `subject` for an email. It counts toward the run's 10.

A Y Combinator application is the founder message alone; the founder sees the resume on the user's Work at a Startup profile. So skip the variant build and the upload for these jobs. Close the dialog without sending. For a form answer, fill the rest of the form but do not submit it.

Write 4 to 6 sentences, about 80 to 120 words. What the listing asks the message to cover comes first:

- Who the user is, from `resume.yaml`.
- Why this company: one specific thing from the listing or the company's page, such as its product, its problem or how the role works, tied to something the user has built or cares about. A sentence that would fit any company does not count.
- The most relevant thing the user built, told so it connects to that reason.
- When they can start, and relocation or visa needs when the role is on-site.

Claim only what `resume.yaml` and `answers.md` show. For a form answer, answer the question that is asked, with the same facts. Write it in the user's voice, as `~/.config/is-dl/voice.md` describes, when that file exists. Its beliefs and stories may supply the reason and the framing, never a fact the resume lacks.

#### Email drafts

Draft from the account whose address is the contact email in `resume.yaml`. Run `browse navigate "https://mail.google.com/mail/?authuser=<address>" --group=job-apply`; the tab title must end with `<address> - Gmail`. If it does not, that account is not signed in: stop on every email job this run and tell the user to sign in to it in Helium.

1. Run `browse navigate "https://mail.google.com/mail/?authuser=<address>&view=cm&fs=1&to=<to>&su=<subject>&body=<body>" --tab=<id>`, each value URL-encoded, newlines as `%0A`. The subject follows the listing's instructions; without any, use `<role> application - <name>`.
2. `snapshot` once the page settles, copy the built PDF into `%TEMP%`, and `browse upload` it to the `Filedata` file input.
3. Snapshot until the page text shows `Attachment resume.pdf added` and `Draft saved`, then close the tab with `browse tabs close --tab=<id>` to leave the compose; its Discard button freezes the tab.
4. Open `https://mail.google.com/mail/?authuser=<address>#drafts` and check the draft is listed by its subject. Closing the tab has lost a saved draft before. If it is missing, make it again from step 1.

#### Approval

When the user replies to a report about its drafts, act on the reply right away instead of waiting for the next run. For each draft they approve, with their changes applied: open the job page, fill the form again by the rules above with the approved text, submit or Send, confirm the page shows the application as sent, then log it as below. For an email, open `https://mail.google.com/mail/?authuser=<address>#drafts`, click the draft by its subject, apply the changes, check `resume.pdf` is still attached, click Send and wait for `Message sent`. Its log channel is `Email to <to>`. A draft the user rejects is removed from the file. A draft the user has not answered stays as it is.

## Log

`~/.local/state/job-apply/pending.json` is a JSON array, one entry per job not yet logged: `jobId`, `source`, `url`, `company`, `role`, `variant`, `pdf`, `status` (`queued`, `stopped`, `drafted` or `interrupted`), `question` when stopped or drafted for a form answer, `message` when drafted, `to` and `subject` for an email draft, and `sent` when interrupted: the site and every field you submitted. Keep it current as you go. Remove an entry once its job is logged, or once you reject it; rejected jobs go in the report, not the file. When you reject a job that already has a variant, delete its block from `variants.yaml` and its build folder (the parent of `pdf`), unless `is-dl apps list --json` shows a logged application with that `variant`. A stopped job keeps its variant.

An interrupted job may have gone through, so no run submits it again, and it does not count toward a run's 10. It stays in the file until the user says what happened. If it went through, log it as below from its `sent` and remove the entry. If it did not, set it back to `queued`.

Run these commands right after the confirmation page. For a Y Combinator or Wellfound job, add `--source ycombinator` or `--source wellfound` to each:

```bash
is-dl apps add <jobId> --variant <name> --json
is-dl notes add <jobId> --title "Job details" --url <listing url> --json <<'NOTE'
...
NOTE
is-dl notes add <jobId> --title "Application answer and resume sent" --json <<'NOTE'
...
NOTE
```

When `apps add` exits 2 with `No run holds`, as it does for a repost or a Y Combinator job found through LinkedIn, pass `--listing` as the is-dl skill describes.

The `Job details` note follows the is-dl skill's rules for it. Its pages are the ones this application passed through: the listing, the employer's site or form, and any page they link that describes the role. An interrupted job gets its `Job details` note when you mark it, while those pages are still in front of you.

The `Application answer and resume sent` note records, word for word:

- The date applied, and whether it went through Easy Apply or which external site.
- Every screening question and the answer you submitted.
- The variant name, its headline, the built PDF path, and its `lead` and `drop` lists.
- One line on why this selection fits the role.

The user defends these answers in interviews, so the note has to say exactly what was sent.

## Report

End every run with:

- Each application: company, role, link, variant, and any answer you wrote yourself.
- Each job waiting on the user, listed once: every `stopped`, `drafted` and `interrupted` entry in `pending.json`. One carried over unchanged from an earlier run gets one line: company, role, link and what it needs. One added or changed this run gets the detail below.
- A new stopped job: what it needs from the user.
- A new drafted job: company, role, the question for a form answer or the recipient and subject for an email, and the draft word for word. Ask the user to approve or change it. Above the draft, so the user can judge the company, put 2 or 3 sentences on what it does, with its stage, funding or size when stated, and links to the job, the company's website and its LinkedIn page. For a Y Combinator company, fetch `https://www.ycombinator.com/companies/<slug>` with `curl`; its `data-page` JSON has `one_liner`, `website` and `linkedin_url`. For a LinkedIn job, use the company link on the listing and the website its page states.
- A new interrupted job: link and what was sent. Ask whether it went through.
- Listings you rejected, with one line each on why, and each pending entry removed or moved to a repost because its listing closed.
- How many of the run's 10 you applied to.
- Each script you added to or changed in `~/.local/share/job-apply/scripts/`.
- When the usage gate deferred the run: the utilization, the reset time, and when the continuation fires.
- A link to the feedback file and how many notes this run added.

## Feedback

Whenever this skill or `browse` usage is unclear, wrong or missing something, append a note to `~/.local/state/job-apply/feedback.md`: one line under a heading with the run's date, naming the job or command it came from. Skip a note the file already has in substance. Agents that fix the skill work through this file and remove each note they resolve.

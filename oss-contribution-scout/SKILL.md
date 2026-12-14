---
name: oss-contribution-scout
description: Scout high-value open-source contribution opportunities for a contributor
disable-model-invocation: true
---

# Open-source contribution scout

Find the highest-value open-source contribution opportunities for one contributor. Optimize for career conversion (strong technical evidence, external validation, useful maintainer relationships, coherent reputation, hiring/internship signal), not PR count, streaks, easy merges, repo fame, or stack matching. Return 6 excellent opportunities rather than 15 padded ones.

## Inputs

- **Project set.** Candidate repos (list, URL, inventory, prior report, or multiple sources). Keep each project's source.
- **Contributor profile.** Skills, languages, experience, personal projects, prior OSS, career/internship goals, active/target tech, constraints. Ask only if not supplied. Treat unfamiliar tech as an onboarding cost, not a disqualifier, if the contributor can enter unfamiliar codebases.

## Core principles

1. **Conversion over activity.** One substantive, well-reviewed contribution beats ten trivial merges.
2. **Career signal over difficulty or diff size.** Ask: "If merged and explained in an interview, what does this prove?" Strong evidence includes compiler/parser semantics, concurrency, protocol translation, production performance, OS/platform protocols, state sync, subtle runtime/streaming/networking bugs, or tested architectural fixes. Small deep fixes count.
3. **Acceptance is a multiplier, not the goal.** A 95% trivial merge does not beat a 65% substantive one, though unreviewed work yields little validation.
4. **Separate Maintainer Accessibility from Professional Network Value.** Accessibility is how likely an outside contributor gets review, feedback, discussion, and trust. Network value is how useful recognition in that community is (ecosystem relevance, maintainer roles, companies, hiring/referral orbit). Do not merge them or derive network value from fame alone.
5. **Reconcile written policy with observed behavior.** Neither CONTRIBUTING/README nor merge history alone is truth; always reconcile both and explicitly state any conflict.
   - Restrictive wording + frequent substantive external merges: keep, classify honestly (`High Competition / External PRs Accepted`, `Discuss First`, `Opportunistic`, `Small Focused PRs Preferred`), and explain the gap.
   - Explicit ban on unsolicited code PRs (invitation-only, closed without review): never treat as a normal PR target even if past external PRs exist; classify as `Invitation-Only`, `Issue Analysis / Diagnosis First`, or `Opportunistic by Invitation`, and only recommend code if an invitation is realistically obtainable.
   - When they conflict: trust current behavior for friendliness/review odds, preserve explicit policy rules governing unsolicited code.
6. **Separate proactive hunting from opportunistic targets.** Classify every repo as one of: `Repeat-Contributor Target`, `Proactive Target`, `Stretch Target`, `Opportunistic Only` (crowded/fast-claimed repos where personal bug hits work better than browsing), `Invitation-Only / Diagnosis First`, or `Skip`.
7. **Reward coherent trajectories.** Repeated work in one ecosystem (bounded entry -> follow-up -> recognized contributor, or ecosystem tool -> core) beats scattered one-offs.
8. **Avoid fake personalization.** Only count personal advantage that materially improves reproduction, implementation, or explanation (uses exact feature, hit the bug, built a similar subsystem, knows protocol/adjacent tooling). Weak links ("uses Linux") get minimal weight.

## Workflow

### 1. Collect projects

Build a canonical repo list recording URL, source, active user usage, local clone presence, main languages, and category. Dedupe forks, mirrors, renames, and repeated entries.

### 2. Cluster and triage

Group repos into non-overlapping clusters (AI dev tooling, editors, terminals/shells, compilers/language tooling, browser tooling, infra/networking, CLIs, Python, Rust systems, web frameworks, desktop Linux, media, etc.). Estimate Domain Fit, Onboarding Cost, and Potential Career Value using the profile. Do not reject merely for unfamiliar language, large codebase, or monorepo; reject only on poor opportunity cost.

### 3. Investigate clusters with subagents

Spawn one subagent per non-overlapping cluster (concurrently when supported) to run Steps 4 through 9. Each returns repo findings, issue findings, rejected repos, unresolved uncertainties, evidence URLs, and confidence.

### 4. Evaluate repository reality

Use current GitHub data (`gh repo view`, `gh pr list`, `gh issue list`, `gh api`; use `gh search` sparingly), focusing on the last **30 to 90 days** (label older evidence historical).

- **4A. Policy.** Read CONTRIBUTING, README contribution sections, issue/PR templates, discussions, and recent maintainer comments for outside-PR acceptance, discuss-first norms, size limits, new-contributor rules, and invitation requirements.
- **4B. Behavior.** Inspect ~40 to 100 recent merged PRs for internal/core, bot, external, first-time, and substantive external merge shares, plus review/merge latency and review quality. Exclude dependency bots and typo-only merges as friendliness evidence.
- **4C. Reconcile (mandatory).** Record `Written policy:`, `Observed behavior:`, and `Conclusion:`.
- **4D. Repo scores.** Assign External Contribution Health (`Excellent` / `Good` / `Mixed` / `Poor` / `Effectively Closed`), `0-10` scores for Maintainer Accessibility, Professional Network Value, Technical Reputation Potential, Competition, and Onboarding Cost, plus Recommended Role (the 6 roles in Principle 6).

### 5. Reject or downgrade poor targets

Reject/downgrade when unsolicited PRs are normally closed, substantive external merges are rare, merges are almost all bots/core, outside PRs sit unreviewed, required infra is inaccessible, issues are claimed immediately, triage is dead, or the project is abandoned. Never reject solely for high PR volume, size, difficulty, unfamiliar language, or stale restrictive wording contradicted by behavior.

### 6. Find candidate issues

Look beyond `good first issue` and `help wanted` for correctness/regression/performance/concurrency/state-sync/protocol/provider-translation/networking/parser-compiler/platform/integration/architecture bugs and reproducible maintainer-backed requests.

- **Reject** if actively assigned (unless maintainers welcome another implementation), an open PR exists, claimed, stale/uninterested maintainers, vague scope, inaccessible infra, speculative without maintainer support, typo/docs/mechanically trivial, or requires months before reviewable value.
- **Prefer** maintainer-confirmed issues, clear repro/expected behavior/fix shape, nearby tests, no competing PR, genuine product intuition, strong engineering story, or repeat-contribution path.

### 7. Feasibility reconnaissance

Inspect code before ranking highly (reconnaissance only; do not implement): likely subsystem/files, current execution path, local vs architectural fix, nearby tests, hidden complexity, infra requirements, likely review concerns. Estimate Onboarding Cost, Scope Risk, Implementation Shape, and Confidence (lower score/confidence if scope stays unclear).

### 8. Score each candidate

Use whole numbers or half-points (no fake precision):

- **Career Signal (30%).** Interview proof value: technical substance, production relevance, architectural depth, generalizability, credibility, and non-redundant portfolio evidence (never inflate trivial work for repo fame).
- **PR Acceptance Probability (25%).** Chance a high-quality fix merges (recent external merges, policy, maintainer endorsement, ownership, competing PRs, philosophy, scope clarity, review speed, testability). Optionally note a broad range (e.g. `7/10, roughly 60-75% if approach is accepted`).
- **Maintainer Accessibility (15%).** Odds of review, substantive feedback, discussion, recognition, and trust.
- **Professional Network Value (10%).** Ecosystem importance, maintainer roles, adjacent communities, hiring/referral orbit (label as inference; not fame alone).
- **Technical Depth (10%).** Real engineering depth (compilers, concurrency, distributed systems, networking, protocol translation, streaming, platform/terminal/browser internals, rendering, performance, state sync, auth, compatibility). Not diff size.
- **Personal Advantage (5%).** Concrete contributor leverage (reproduced bug, uses feature, knows protocol, built similar subsystem). Minimal weight for plain language familiarity.
- **New-Contributor Friendliness (5%).** Recent substantive first-time contributor merges (distinguished from trivial fixes).

### 9. Record non-weighted metrics

Record Competition (`0` = uncontested, `10` = duplicate effort very likely), Onboarding Cost (`0-10`), Scope Risk (`0-10`), Research Confidence (`High`/`Medium`/`Low`), and Estimated Time to Meaningful PR (`<1 day`, `1-3 days`, `3-7 days`, `1-2 weeks`, `2-4 weeks`, `>1 month`, assuming strong AI coding agents while still budgeting for learning, repro, setup, debugging, architecture, testing, review, and iteration).

### 10. Calculate strategic value

Start from the weighted score, then apply judgment (explain meaningful overrides). Penalize extreme competition, high scope uncertainty, famous repos with poor review, high onboarding for weak payoff, fast-claimed issues, unclear maintainer intent, trivial/mechanical work, or duplicated portfolio proof. Boost strong engineering stories, explicit maintainer requests, repeat-contribution paths, portfolio-gap fillers, and firsthand insight.

### 11. Assign a strategic role

Assign exactly one per issue:

- **Fast Credibility Win.** Small-to-medium real engineering with strong merge odds (do not overuse for activity).
- **Core Contribution.** Best immediate balance of signal, acceptance, review, and engineering.
- **Ecosystem Entry.** Bounded first PR opening a realistic path to deeper work.
- **Repeat-Contributor Opportunity.** Natural follow-up inside an already-entered ecosystem.
- **Technical Stretch.** Higher onboarding/difficulty with unusually strong signal.
- **Opportunistic High-Upside.** Strong if encountered personally, poor for proactive hunting.
- **Invitation-Path Opportunity.** Unsolicited code closed; recommend reproduction, root-cause analysis, benchmark, or design proposal to earn an invitation (never frame as a normal PR).

### 12. Build contribution trajectories

Create 2 to 4 lanes: **Recognition** (bounded PR -> follow-up -> repeat -> recognized contributor), **Technical Depth** (entry in harder ecosystem -> systems/compiler/platform PR -> interview story), **Opportunistic** (normal use -> fast repro/upstream check -> strike only on high EV), and **Invitation** (diagnosis -> constructive engagement -> code only if invited).

### 13. Adversarial audit the finalists

Before final ranking, use a separate subagent when available to adversarially audit the top ~8 to 12 finalists: still open, unclaimed, no new PR or declared intent, unchanged policy/merge behavior, bounded fix scope, no fame inflation (repo or maintainer), no mistaking easy work for value or romanticizing unmergeable hard work, no clearly better sibling issue in the same repo, and adds new portfolio evidence.

**Mandatory policy/behavior challenge.** For each finalist repo, ask what classification you would give from (a) current behavior alone, ignoring CONTRIBUTING, and (b) written policy literally, ignoring behavior. Explicitly reconcile any difference.

### 14. Write the factual report (six parts)

Write plain factual content before HTML rendering:

1. **Executive findings.** Best repeat ecosystem, technical stretch, high-acceptance meaningful issue, opportunistic project, invitation-path project (if relevant), major rejected/downgraded repos, largest uncertainty (not just numeric ranks).
2. **Top contribution opportunities (~6 to 12, never padded).** Per issue: Repository, Issue URL, Strategic Role, Overall Assessment (`Strong`/`Very Strong`/`Exceptional`/`Conditional`), Why it matters (2 to 4 sentences), What this would prove, all 7 weighted scores + 5 non-weighted metrics, Policy vs Behavior (`Written policy`, `Recent observed behavior`, `Practical conclusion`), Likely Subsystem/Files, Likely Implementation Shape (do not implement), Acceptance Evidence (real PRs/comments), candid Risks, and Next Step (`reproduce locally` / `inspect subsystem` / `comment with approach` / `ask maintainer before coding` / `ready to implement` / `wait for personal reproduction` / `produce diagnosis/design first` / `skip unless conditions change`).
3. **Best repositories for repeated contribution (~5 to 10, ranked separately from best open issue).** Recommended Role, repo scores, Policy vs Behavior summary, why repeated work compounds and why it might not, plus tags (`Best ecosystem to become known in`, `Best technical reputation`, `Best balance`, `Highest acceptance`, `High upside / high competition`, `Opportunistic only`, `Best stretch ecosystem`, `Invitation-only but high-value diagnosis path`).
4. **Contribution trajectories.** 2 to 4 strategic lanes from Step 12.
5. **Skip / deprioritize list.** Reason per repo (`effectively closed`, `invitation-only`, `internal/bot dominated`, `huge competition`, `weak maintainer response`, `no suitable issue`, `poor opportunity-cost fit`, `trivial issue pool`, `excessive onboarding`, `better treated opportunistically`), distinguishing bad external-contribution repos, good repos poor for proactive hunting, and invitation-only high-value repos.
6. **Research confidence.** Research date, sample windows, PR sample counts, thin-evidence repos, rate limits, fast-changing ownership risks, and material policy/behavior disagreements.

### 15. Evidence rules

Cite a URL for every important external claim (issues, PRs, merged history, CONTRIBUTING, README, comments, discussions, releases, API data). Never rely primarily on stars, generic descriptions, stale snippets, or contradicted policy. Base friendliness on recent substantive merges, responsiveness on review timelines, and label network value as inference.

### 16. Render and publish

Load `html-communication`. Hand the completed factual report to one presentation-only subagent (must not alter scores/rankings, invent evidence, reinterpret policies, add unsupported claims, or redo analysis). Upload via `postplan` and return the URL.

## Final quality test

Before publishing, confirm: no easy-merge bias, no repo/maintainer fame inflation, Accessibility and Network Value separated, no stack-familiarity over-weighting, no filler PRs, proactive vs opportunistic vs invitation-only clearly distinguished, code inspected to test scope, all issues still open and available, each top issue adds new portfolio proof, policy vs behavior reconciled (neither rejecting active repos over stale wording nor pushing unsolicited code into invitation-only repos), and a coherent path to recognition, interviews, or hiring. Revise if any check fails.

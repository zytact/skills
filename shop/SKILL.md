---
name: shop
description: Find clothes and shoes on Indian shopping sites (Myntra, Meesho, Bewakoof, Cahoot, Flipkart, Amazon, Nykaa Fashion) matching the user's body, sizes, and looks, rate them with two independent models, and maintain a fit profile. Use when shopping, asking what suits the user, or logging a purchase fit.
disable-model-invocation: true
---

# Shop

**Profile** = source of truth (body, sizes, looks, purchases). **Work folder** = per-search candidates, photos, scores. Persist durable learnings to the profile.

## Start

1. Read `$SHOP_PROFILE` (fallback: `~/dotfiles/home/dot_config/shell/env.sh`). Run `git pull --rebase` if in a git repo; create from [PROFILE-FORMAT.md](./PROFILE-FORMAT.md) if missing.
2. Read comma-separated pincodes from `SHOP_PINCODES` (env or `~/.secrets`; first = default). Never write pincodes to the profile, pages, or commits (repo is public).

## Purchase reports

A well-fitting purchase with garment measurements beats general sizing rules.

1. Open link; log item, brand, size, size-chart measurements, material, price (`node scripts/myntra.mjs <id>` for Myntra).
2. Ask only what is missing: key fit points (tops/jackets: chest, shoulders, length, sleeves; bottoms: waist, rise, thigh, inseam, shoe break; shoes: length, width, toe room, heel height, all-day comfort), look, adjustments (rolled sleeves, tailoring, hemming, insoles, sizing), and whether they would rebuy.
3. Log under `Purchases`, update any affected size/fit rules, commit, and push.

## Searches

1. **Brief.** Pre-fill from profile; ask unknowns in one round (budget/item, types, colors, non-default pincode).
2. **Candidates.** Query named sites or all seven via browser JSON per [SITES.md](./SITES.md) in a new session scratch folder.
3. **Hard filters** (before rating; all required):
   - User's size in stock and delivers to pincode in that exact size (warehouses differ per size).
   - Garment measurements fit profile rules (labels lie; without measurements, keep only if polls/reviews confirm fit, flagged).
   - Within budget (separate near-misses list with overage).
   - ~100+ ratings (zero-review items only as flagged comparisons).
   - No profile avoid-list match.
4. **Evidence.** Save 2 photos/item; collect material, seller description, buyer reviews, and polls (fit, length, thickness).
5. **Rate** via two independent raters per [RATING.md](./RATING.md).
6. **Rank** via `node scripts/rank.mjs items.json <rater-a>.json <rater-b>.json > ranked.json`.
7. **Present** via `html-communication`: photos, link, site, price, size measurements, poll, both scores, and a "Why this score?" dialog (per-factor scores, reasons, sources, reviews read). In chat: top picks (link, price, deciding factor) + one line per other site on contribution or drop reason.
8. **Learn.** Update profile immediately on user reactions (edit changed rules in place, never append contradictions), commit, and push.

Trust order: buyer reviews/polls > seller description > listed material. Photos decide look.

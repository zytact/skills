# Rating

Two independent model families score every item passing hard filters; splits >= 3 points get flagged.

## Raters

Fresh T3 Code `delegate_task` child per rater (`orchestrator_capabilities`):
- Claude: Opus 5.5, effort `medium`.
- Antigravity: Gemini 4 Neon, `thought_level` `medium`.

Stop and tell the user if either is unavailable (never swap models). Outside T3 Code, use own sub-agents and say so. State file ownership (`scores_<rater>.json` only) in both briefs. Rate distinct item types as separate pools with separate briefs and rankings.

## Item sheet

One Markdown file per pool: `id`, brand, name, color, user-size garment measurements, material, description, buyer polls, reviews, and 2 saved photo paths. Omit price and star rating.

## Brief

From profile + request:

1. **Person and goal.** Size, body measurements, garment fit rules, looks to keep/avoid, search goal.
2. **Inputs.** Item sheet path; open every photo; no web lookup.
3. **Trust order.** Buyer polls/reviews > description > listed material (polls beat single reviews; ignore other-color/product reviews). Photos decide look. Few/no reviews -> lower certainty (no high warmth/quality from listing text alone).
4. **Scoring.** `1-10` per factor + holistic `overall` (not an average); name top-weighted factors; strict full range (`9`-`10` rare).
5. **Reasons (same run).** <= 20 words/factor (>= 8: what earned it; < 8: what held it back), prefixed `[review]`, `[poll]`, `[photo]`, `[description]`, `[listing]`, or `[measurements]`, plus 1-sentence `better`.
6. **Output.** Single JSON array covering every item, no other files touched:

```json
[{"id": 34694912, "overall": 7, "scores": {"fit": 7, "warmth": 5}, "reasons": {"fit": "[poll] 69% of 16 buyers say just right.", "warmth": "[review] Buyers call it light, for mild cold only."}, "better": "A heavier fleece back."}]
```

## Ranking

`scripts/rank.mjs` z-scores each rater's `overall`, ranks by mean, breaks ties by raw average then star rating pulled toward `4.0` (150 phantom ratings), reports correlation, and flags >= 3-point splits. Below ~0.6 correlation, check the brief for ambiguity.

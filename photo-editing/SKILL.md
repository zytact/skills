---
name: photo-editing
description: Edit a photo toward the look of the user's reference photos, with LightCraft and PhotoCraft.
disable-model-invocation: true
argument-hint: "Path to the photo, and any direction you have in mind"
---

The user reacts in plain words; you pick every slider. Use `lightcraft-cli` for **grade** (colour, tone, grain) and `photocraft-cli` after it for layered effects (halation, glow). Read [TOOLS.md](./TOOLS.md) first for commands, recipes, and pitfalls.

## Home folder

`~/Pictures/photo-editing/` (create on first run):

- `references/`: target looks (list every session; subject/pose/location irrelevant).
- `looks/*.md`: approved looks (format below).
- `TASTE.md`: user likes, dislikes, and look-to-scene fit. Read first; update on any durable preference.

## Loop

1. **Inspect.** Render/view unedited preview; name light (low sun, flat, night, flash), dominant colours, flaws (blown highlights, cast, dark face).
2. **Correction vs grade.** **Correction** fixes flaws without shifting colour (when colour is the subject: festive clothes, flowers, decorations, vivid phone shots). **Grade** shifts colour toward a reference (plain scenes: greenery, sky, concrete, night streets). State choice and why.
3. **Reference.** For a grade, pick closest matching-light reference; start from any matching `looks/*.md`. Name targets for: greens, sky, skin, shadows, highlights, contrast, fine detail, grain. Skip camera-effect references (direct flash, lens/motion blur).
4. **Iterate.** Render preview, compare beside reference, name remaining step-3 gaps, adjust, repeat (check skin every round; turns orange/grey first). Stop when closed or after 5 rounds.
5. **Candidates.** Show original + 2 to 4 distinct versions (correction, grade, stronger/weaker) with a **verdict** (pick + why; original / "leave it" is valid).
6. **Feedback.** Map reaction to sliders -> step 4. Log durable preferences in `TASTE.md`.
7. **Export.** Render chosen version full-size beside original as `<name>-edited.jpg` (original untouched), scaling blur radii per [TOOLS.md](./TOOLS.md).
8. **Save look.** Write/update approved grades in `looks/`.

## Effects

Decide per photo by viewing: **Halation** (red-orange glow around night/dusk lamps; tune cutoff so sky stays dark) and **Glow** (soft bloom deepening shadows/softening highlights; lowers strong grade colours first since it boosts saturation).

## Look format

```markdown
# <name>

Reference: <file in references/>
Suits: <light and scene>
Fails on: <scenes where it looked wrong>

## What it does
<greens, sky, skin, shadows, highlights, contrast, detail, grain>

## LightCraft
<control=value per line for --set>

## PhotoCraft
<effect, blend, opacity, 1400 px radius, or "none">

## Per photo
<settings that changed per photo>
```

Re-tune exposure, white balance, and "Per photo" settings for every photo.

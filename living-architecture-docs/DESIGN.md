---
name: Retina Project Explainer
description: Dark, premium research explainer for the Retina CAD project
colors:
  halo-blue: "#7FB2FF"
  bg-void: "#030303"
  bg-deep: "#0A0A0A"
  surface-low: "#111111"
  surface-high: "#171717"
  line-smoke: "#2A2A2A"
  text-high: "#F5F7FA"
  text-mid: "#8C919A"
  text-low: "#666A73"
typography:
  display:
    fontFamily: "ui-sans-serif, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif"
    fontSize: "clamp(3rem, 6vw, 5.5rem)"
    fontWeight: 500
    lineHeight: 0.96
    letterSpacing: "-0.03em"
  headline:
    fontFamily: "ui-sans-serif, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif"
    fontSize: "clamp(1.75rem, 3vw, 2.5rem)"
    fontWeight: 500
    lineHeight: 1.05
    letterSpacing: "-0.02em"
  body:
    fontFamily: "ui-sans-serif, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif"
    fontSize: "1rem"
    fontWeight: 400
    lineHeight: 1.72
    letterSpacing: "0"
  label:
    fontFamily: "ui-sans-serif, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif"
    fontSize: "0.875rem"
    fontWeight: 500
    lineHeight: 1.4
    letterSpacing: "0.01em"
rounded:
  sm: "12px"
  md: "18px"
  pill: "999px"
spacing:
  xs: "8px"
  sm: "12px"
  md: "16px"
  lg: "24px"
  xl: "32px"
components:
  panel-floating:
    backgroundColor: "{colors.surface-low}"
    textColor: "{colors.text-high}"
    rounded: "{rounded.md}"
    padding: "{spacing.lg}"
  chip-outline:
    backgroundColor: "{colors.surface-high}"
    textColor: "{colors.text-high}"
    rounded: "{rounded.pill}"
    padding: "8px 14px"
  prompt-shell:
    backgroundColor: "{colors.surface-high}"
    textColor: "{colors.text-mid}"
    rounded: "{rounded.pill}"
    padding: "20px 24px"
  button-outline:
    backgroundColor: "{colors.surface-low}"
    textColor: "{colors.text-high}"
    rounded: "{rounded.pill}"
    padding: "12px 20px"
  status-quiet:
    backgroundColor: "{colors.surface-high}"
    textColor: "{colors.text-mid}"
    rounded: "{rounded.pill}"
    padding: "8px 12px"
---

# Design system: Retina Project Explainer

## Overview

**Creative North Star.** "Orbital Clinical Briefing." Sparse, calm, dark research briefing with large white sans-serif type, tonal depth, and one cold halo accent. Separate content with spacing, typography, rules, and sequence before reaching for boxes or cards. Rejects all `PRODUCT.md` anti-references (SaaS landing pages, busy dashboards, playful AI sites, flashy gradients, over-carded layouts, promotional copy).

## Colors

- **Cold Halo Blue (`#7FB2FF`).** Signal accent only (active states, orbital glows, selected markers, one focal interaction per viewport). **The One Halo Rule.** Never a background; <= 10% of any screen.
- **Neutrals.** `#030303` outer canvas/hero, `#0A0A0A` secondary section field, `#111111` rare structural panels, `#171717` elevated controls/prompt shells/pills, `#2A2A2A` hairlines/dividers, `#F5F7FA` primary copy/headings, `#8C919A` secondary copy/metadata, `#666A73` de-emphasized annotations only (never body copy).

## Typography

Single sans-serif family (`ui-sans-serif, -apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif`) for display, body, and labels.

- **Display.** 500, `clamp(3rem, 6vw, 5.5rem)`, 0.96 line-height (hero statements only).
- **Headline.** 500, `clamp(1.75rem, 3vw, 2.5rem)`, 1.05 (section/diagram titles).
- **Title.** 500, `1.125rem`, 1.2 (panel titles, short headings).
- **Body.** 400, `1rem`, 1.72, max measure 65 to 72ch, sentence case.
- **Label.** 500, `0.875rem`, `0.01em`, sentence case.

**The Silent Hero Rule.** Rely on scale and spacing only. No serif swaps, gradient text, or tracking tighter than `-0.04em`.

## Elevation

Layer by tonal value shift first, then narrow edge, then restrained ambient shadow. **The Atmosphere, Not Glass Rule.** Decorative glassmorphism is forbidden; keep shadows tight when bordered.

- **Ambient Low.** `0 8px 24px rgba(0, 0, 0, 0.22)` (pill/chip/control hover).
- **Ambient Mid.** `0 18px 48px rgba(0, 0, 0, 0.34)` (prompt shells, hero modules).
- **Halo Edge.** `0 0 0 1px rgba(255,255,255,0.08)` (quiet dark-surface border).

## Components

- **Buttons.** Pill (`999px`), `#171717` fill, `#F5F7FA` text, `#2A2A2A` border, `12px 20px` padding. Hover/focus brightens border to `rgba(255,255,255,0.18)`, tightens shadow, optional halo icon/ring. Secondary/ghost keeps same silhouette and contrast, less fill.
- **Chips.** Pill capsules on `#171717`, `#F5F7FA`/`#8C919A` text, `#2A2A2A` border. Selected uses halo text/ring only, never saturated blue fill.
- **Panels.** Rare structural grouping only (status, major region, diagram anchor). `18px` radius, `#111111` (or `#171717` elevated), single `#2A2A2A` or `rgba(255,255,255,0.08)` border, `24px` padding (`16px` compact), controlled shadow.
- **Inputs / Prompt Shell (signature component).** Large dark pill container with muted placeholder and one send/advance affordance; focus sharpens ring, brightens text, adds halo to action. Use copy/opacity shifts over loud error red unless destructive.
- **Navigation.** Low-contrast sentence-case top bar on black with generous spacing; active state uses contrast or subtle underline (no bright tabs/chrome). Compact utility pills only.

## Rules and antipatterns

- Keep canvas in `#030303` to `#111111`; keep secondary text >= `#8C919A` on black; separate shipped evidence from roadmap via hierarchy, pacing, and grouping before color.
- Never use repeated card grids, metric-card/KPI walls, feature-card rows, nested panels where spacing and a rule suffice, serif hero type, grid overlays, rainbow palettes, heavy blur/glass, or identical container weight/glow for roadmap and implemented work.

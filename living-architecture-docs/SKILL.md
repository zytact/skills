---
name: living-architecture-docs
description: Produce and incrementally update a visual HTML living architecture reference under docs/ explaining how the system works, why it was built that way, and its data shapes. Use when the user wants precise internal reference docs that evolve with the codebase.
---

# Living architecture docs

Write and maintain a precise internal architecture reference in HTML (not Markdown, not a README or tutorial) under repo-root `docs/`. Build it incrementally as the user provides files, modules, features, or descriptions.

## Core rules

- Target technical readers new to the codebase. Be specific rather than vague; document what the code actually does.
- Never invent rationale or fill gaps silently. If only given a description, ask for exact file paths; if code is incomplete or rationale for `WHY IT WAS BUILT THIS WAY` is missing, ask before writing that section.
- Default to visual structure over prose walls: inline SVG diagrams (flow, layer, request lifecycle, dependency, state), comparison blocks, and tables, placing visual summaries before dense detail.
- Match the host repo's design system (tokens, typography, components, colors, spacing, layout). If absent, check `@PRODUCT.md` and `@DESIGN.md` in the target folder and note that fallback near the top of the doc. If neither exists, use a restrained documentation-first default and state that no local design guidance was found.

## Process per piece

1. Read the provided code/description and related modules.
2. Detect repo design-system guidance, falling back to `@PRODUCT.md` and `@DESIGN.md` if needed.
3. Extract mechanics, data flow, data shapes, dependencies, failure modes, and tests/evaluations from source.
4. Ask for any missing rationale before writing `WHY IT WAS BUILT THIS WAY`.
5. Integrate into the HTML document under `docs/` using the required structure and inline SVG visuals.
6. If new facts contradict prior documentation, add `UPDATE: <short description of what changed>` at the top of the piece and state the impact on earlier sections.

## Required HTML structure

Use semantic HTML (`section`, `header`, `article`, `nav`, `aside`, `figure`, `figcaption`, `table`, `code`) with distinct visual blocks/panels and inline SVG diagrams wherever flow, hierarchy, state, or dependencies exist. Keep these exact visible labels for every module/feature:

- `[MODULE OR FEATURE NAME]`
- `TOP LEVEL` last updated date for the document
- `WHAT IT IS`
- `HOW IT WORKS`
- `WHY IT WAS BUILT THIS WAY`
- `DATA SHAPES`
- `DEPENDENCIES AND ASSUMPTIONS`
- `FAILURE MODES`
- `TESTS AND EVALUATIONS`

## Code examples

Include short, real repo excerpts (not pseudo-code) only when they clarify mechanics. Cite the repo file path in the paragraph above each snippet and preserve paths in HTML labels.

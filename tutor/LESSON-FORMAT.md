# Lesson format

Lessons live in `./lessons/0001-slug.md` (increment highest existing number; never renumber). Each teaches one scoped skill tied to the mission, grown one **part** per teaching-loop turn. Syntax (callouts, Mermaid, LaTeX, wiki-links): [VAULT-FORMAT.md](./VAULT-FORMAT.md).

## Template

```md
---
tags: [lesson]
created: {YYYY-MM-DD}
---

# {Capability the user gains}

> [!tip] The win
> {One-sentence tangible outcome.}

## Part 1: {idea}

{Numbered steps: worked example, visual, rule. Cite non-obvious claims via
RESOURCES.md. Link glossary/reference terms with [[wiki-links]].}

[Open the stepper](exercises/0001-part-1-stepper.html)

> [!question]- {Retrieval question}
> {Answer plus one-line why.}

## Go deeper

{Single best primary source, linked, with coverage and rough time.}

---

> [!note] Stuck on any of this?
> Ask me. Bring back anything that didn't land.
```

## Rules

- Title by capability ("Read an RPE score"), not topic ("RPE").
- One win per lesson, one idea per part; cut or move tangential context to `./reference/`.
- Cite every non-obvious claim; keep answers folded (`[!question]-`) for self-review.
- Replace a failed explanation with the re-explanation, analogy, or visual that worked.

## Finishing a lesson

1. Add `## Go deeper` and the closing note.
2. Link at least one neighboring lesson and one reference note.
3. Extract long-term lookup details into `./reference/` and link them.

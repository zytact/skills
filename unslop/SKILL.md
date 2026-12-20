---
name: unslop
description: Only use when 'unslop' is mentioned in prompt
---

# Unslop

Remove AI patterns and add human voice.

## Process

1. Scan for patterns below.
2. Rewrite, keeping meaning and tone.
3. Add voice.
4. Self-audit: "What still reads AI-generated?" Fix remaining tells.

## Voice

- **Have opinions.** React to facts instead of neutrally listing pros and cons.
- **Vary rhythm.** Mix short and long sentences.
- **Acknowledge complexity.** "Impressive, also unsettling" beats "impressive."
- **Use "I" when it fits.**
- **Allow imperfection.** Overly symmetric structure looks machine-made.
- **Be specific.** "Agents churning at 3am", not "this is concerning".

## Patterns to fix

### Content

1. **Puffery.** Cut "pivotal moment", "testament to", "evolving landscape", "setting the stage for", "indelible mark", "deeply rooted".
2. **Name-dropping.** Pick one outlet and say what it reported.
3. **Superficial `-ing` clauses.** Cut or source "highlighting/ensuring/reflecting/showcasing/fostering...".
4. **Promotional words.** Replace "nestled", "vibrant", "breathtaking", "groundbreaking", "renowned", "stunning", "must-visit" with neutral facts.
5. **Vague attributions.** Name the source or cut "Experts believe", "Industry reports suggest", "Some critics argue".
6. **Formulaic challenges.** Replace "Despite challenges... continues to thrive" with specifics.

### Language

7. **AI vocabulary.** Replace additionally, crucial, delve, enduring, enhance, fostering, garner, interplay, intricate, landscape (abstract), pivotal, showcase, tapestry (abstract), testament, underscore, vibrant.
8. **Fancy "is".** "serves as/stands as/boasts/features" -> "is/has".
9. **"Not just X, but Y."** State directly.
10. **Rule of three.** Use the natural count.
11. **Synonym cycling.** Pick one term and repeat it.
12. **False ranges.** List items instead of meaningless "from X to Y".

### Style

13. **No dashes.** Avoid em/en dashes, hyphen-dashes, and parentheses as dash substitutes; use periods or commas.
14. **Colons.** Lists or examples only, never mid-sentence connectors.
15. **Boldface.** Do not bold every proper noun or acronym.
16. **Inline headers.** Cut bold restatements ("**Performance:** Performance improved..."). Bold lead-ins with periods and new detail ("**Schema in TypeScript.** Tables live in one file.") are fine.
17. **Headings and quotes.** Sentence case, no decorative emojis, straight quotes.

### Communication and filler

18. **Chatbot/sycophancy.** Cut "I hope this helps!", "Let me know if...", "Of course!", "Certainly!", "Found the smoking gun!", "Great question! You're absolutely right!"
19. **Cutoff disclaimers.** Verify or cut "While specific details are limited...".
20. **Filler and hedging.** "In order to" -> "To", "Due to the fact that" -> "Because", cut "It is important to note that", collapse hedges to "may".
21. **Generic conclusions.** Replace "The future looks bright" with concrete facts.

### Jargon and plain speech

22. **Abstract metaphor nouns.** Replace substrate, wedge, vector, locus, vantage, nexus, primitive, harness, surface ("API surface"), bedrock, scaffolding, modality, paradigm, gold-plating, ratchet, evacuate, endgame, north star, flywheel with concrete words.
23. **Mechanism over feeling.** Name behavior or numbers ("`.toSQL()` returns the query", "a column rename fails the build"), not vibes ("SQL you can read"). Cut generic lines that fit any project.
24. **Short active sentences.** One idea per sentence; name the actor ("the compiler validates queries") unless unknown.
25. **Strong verbs and plain words.** Cut weak verb+adverb pairs for stronger verbs/numbers; utilize/leverage -> use, facilitate -> help, numerous -> many, in the event that -> if.

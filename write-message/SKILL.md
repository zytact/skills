---
name: write-message
description: Draft or rewrite emails, DMs, and cold outreach in a plain human voice. Use when writing, replying to, or polishing a message to a person.
---

# Write message

## Before writing

- Read the actual prior messages in the thread, not just a summary. Match the real sender's greeting, sign-off, sentence length, and formality, even when drafting for someone else.
- List the 1 to 3 things the recipient actually needs to know or do. Leave out internal research, verification trails, and technical jargon the sender would not naturally type.
- Match the thread's length on replies. Keep cold outreach short enough to read on a phone without scrolling.

## Patterns to cut

- **Performed politeness and stacked cushions.** One plain line does the social work. Never stack "please do not apologise", "glad to work at whatever pace suits you", "no rush", and "wishing you a restful break" in the same message.
  - BAD: `Please do not apologise for infrequent replies. We completely understand how busy things get before the break and are glad to work at whatever pace suits you. ... Wishing you a restful Christmas and New Year break.`
  - GOOD: `Please don't worry about infrequent replies at all. We know things get busy before the break.`
- **Narrator openers.** Start with the point instead of announcing the paragraph.
  - BAD: `One quick check on the model file before you head off for the break. Looking at...`
  - GOOD: `We looked through the config and training log, and we think...`
- **Prosecutor framing on mistakes.** Never dump every file, metric, or architecture name to prove someone got something wrong. Blame ambiguity or the folder, keep only the names they need to act, and use soft framing like "we think", "might only be", or "if there is".
  - BAD: `Looking at pytorch_config.yaml and train.txt, snapshot-detector-best-080.pt appears to be the FasterRCNN detector checkpoint from the top-down run rather than the HRNet-W32 pose model.`
  - GOOD: `We think snapshot-detector-best-080.pt might only be the detector checkpoint rather than the pose model. If there is a separate pose snapshot in that folder, like snapshot-best-070.pt, could you share that as well whenever you get a chance?`
- **Corporate email-ese.** Use contractions and spoken words instead of stiff phrasing.
  - BAD: `The 5 FPS ceiling makes complete sense given the frame size, so we will plan around it.`
  - GOOD: `5 FPS makes sense given how big the frames are, so we'll work with that.`
- **Justifying second sentences.** Do not add a follow-up sentence explaining why a reasonable plan makes sense. Collapse it into one clause or delete it.
  - BAD: `Waiting until early January works well for us. That will give us time to make real progress so we have early results to walk through together.`
  - GOOD: `For a call, doing it after the break works well for us, once we have some progress to share.`
- **Resume-bullet phrasing and forced bridges.** Do not paste resume descriptions into a message or manufacture an awkward link to the company ("caught my eye", "stood out because I already quantify myself"). Explain what you built the way you would say it out loud to another engineer, keeping only the one or two details that matter here.
  - BAD: `REVER caught my eye because returns sit right next to a problem I've already worked on. I built InvenTrack, a multi-tenant inventory platform with automated reorder triggers and dynamic pricing rules in one PostgreSQL schema.`
  - GOOD: `I built an inventory app called InvenTrack that handles automated reorders and pricing rules in Postgres, so working on returns feels like a close fit.`

## Cold outreach and follow-ups

- Open with why you are writing to this specific person, not a generic compliment, "I hope this email finds you well", or your school and graduation line.
- End cold enquiries and networking messages with one concrete, low-friction ask instead of multiple options or "let me know your thoughts". Skip the closing ask on job applications, where applying is the ask.
- Keep follow-ups to two or three lines and skip "just bumping this to the top of your inbox".

## Final pass

- Read the draft as the actual sender and cut any line they would feel awkward pressing Send on.
- Check for contractions, plain words, no em dashes, and no detail that only exists to prove you did your homework.

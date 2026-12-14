---
name: show-me
description: Use when the user asks to help understand a topic, concisely and visually
---

Explain the topic visually. Skip preamble, keep prose brief, and pick the smallest view that makes the point clear.

- **Logic or algorithm.** Pseudocode:

```text
on(save)
  if content is unchanged -> return cached
  write new content; return fresh
```

- **Runtime control flow.** Call tree:

```text
submitForm
  createSession
    persistPrompt
    launchAgent
  navigateToSession
```

- **UI structure.** Component tree with state and module boundaries:

```tsx
<SessionPage> (apps/example/src/routes/session.tsx)
  useSessionEvents()
  <SessionToolbar>
    <RunSkillButton> (packages/ui)
```

- **File roles or refactor.** Shallow file tree:

```text
src/
├── commands/   # parses user actions
├── sessions/   # owns session state
└── transport/  # sends API requests
```

- **Interactions or data flow.** Mermaid diagram:

```mermaid
sequenceDiagram
    User->>UI: choose command
    UI->>Daemon: expanded prompt
    Daemon-->>UI: stream result
```

- **Changes to an existing shape.** `diff` matching the topic (component tree, file tree, call tree, or pseudocode):

```diff
 submitForm
   createSession
     persistPrompt
+    expandSkillMention
     launchAgent
-  navigateToSession
+  navigateToSession
+    subscribeToEvents
```

- **Mostly new or copyable shape.** Show the full block when omitted context hides ownership or order.
- **Dense UI, layout, or state comparison.** Use `/html-communication` for one focused HTML diagram, infographic, or slide deck (product styling, real data, desktop + mobile), then run `Bash(open link/to/html)`.

Place each visual beside the short text it supports. Include only relevant calls, files, props, states, and boundaries. Use one or several views without overwhelming the user.

---
description: Set Lidless up on this laptop, or check it is, step by step (your sandbox, and Claude Code and Codex signed in there)
allowed-tools: ["Bash(${CLAUDE_PLUGIN_ROOT}/scripts/run.sh:*)"]
hide-from-slash-command-tool: "true"
---

```!
"${CLAUDE_PLUGIN_ROOT}/scripts/run.sh" checklist
```

The text above is Lidless's own checklist of setting it up on this laptop:
✓ is done, ✗ is not, and "Next:" is the first step not done. Walk the user
through it, one step at a time:

- **All set:** say so in one line, with how to move a session. Stop.
- **Next is a `lidless` command** (`lidless plugin`, `lidless signin
  claude`, `lidless signin codex`, `lidless allow codex`): run it yourself, as
  `"${CLAUDE_PLUGIN_ROOT}/scripts/run.sh" <the words after lidless>`. A
  sign-in opens in a terminal window of its own: tell the user to finish
  there (open the link it shows, approve or enter the code there, press
  Ctrl+] when it is done) and to tell you when they have. Then run the
  checklist again (`"${CLAUDE_PLUGIN_ROOT}/scripts/run.sh" checklist`) and
  go on with what it says next.
- **Next is `lidless join LJ1...`:** ask the user for the invitation
  code they were given (one word starting `LJ1.`). When they give it,
  run `"${CLAUDE_PLUGIN_ROOT}/scripts/run.sh" join <code>` (the first
  time it builds the sandbox: a few minutes), then the checklist again.
- **Next is something only the user can do** (marked "yours to do", such
  as trusting the hook in Codex's /hooks, or installing an agent): say
  exactly what to do in one or two lines and stop.

Never ask for, repeat or type a password, code, token or link of a
sign-in: those stay between the user, the sign-in window and the agent's
maker. Never type into a sign-in window. Run nothing but the commands
above.

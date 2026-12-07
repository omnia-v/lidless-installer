---
name: lidless-signin
description: Sign Codex in inside the user's Lidless cloud sandbox (opens a terminal window with Codex's own sign-in). Use only when the user asks for it by name ($lidless-signin, "lidless signin").
---

# Lidless: sign Codex in, in the sandbox

Lidless does this itself, before the message reaches you: it opens a
terminal window with Codex's sign-in in the sandbox. You are reading this,
so that did not happen: Lidless's hook did not run in this Codex. It is
either not trusted yet, or trusted and switched off (Codex shows it with
an empty box); you cannot tell which from here.

Do not run any command (Lidless needs the network, which Codex's command
sandbox does not give it). Tell the user, in one or two short lines: type
`/hooks` in Codex, open UserPromptSubmit and see that "Lidless: checking
this session" is ticked and trusted, then send `$lidless-signin` again;
or run `lidless signin codex` in a terminal.

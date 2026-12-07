---
name: lidless-setup
description: Show what setting Lidless up on this laptop still needs (the user's cloud sandbox, Claude Code and Codex signed in there) and open the next sign-in. Use only when the user asks for it by name ($lidless-setup, "lidless setup").
---

# Lidless: setup

Lidless answers this itself, before the message reaches you: it shows its
checklist and opens the next sign-in. You are reading this, so that did
not happen: Lidless's hook did not run in this Codex. It is either not
trusted yet, or trusted and switched off (Codex shows it with an empty
box); you cannot tell which from here.

Do not run any command (Lidless needs the network, which Codex's command
sandbox does not give it). Tell the user, in one or two short lines: type
`/hooks` in Codex, open UserPromptSubmit and see that "Lidless: checking
this session" is ticked and trusted, then send `$lidless-setup` again; or
run `lidless checklist` in a terminal.

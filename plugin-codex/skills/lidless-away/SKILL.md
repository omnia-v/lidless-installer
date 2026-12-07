---
name: lidless-away
description: Move this Codex session to the user's cloud sandbox with Lidless, so they can close the laptop. Use only when the user asks for it by name ($lidless-away, "lidless away"); never on your own.
---

# Lidless: move this session to the cloud

Lidless carries this out itself, before the message reaches you (the
message is then held and you never see it). You are reading this, so that
did not happen: Lidless's hook did not run in this Codex. It is either
not trusted yet, or trusted and switched off (Codex shows it with an
empty box). Do not say which: you cannot tell from here.

Do not run any command: from inside Codex's command sandbox Lidless cannot
see this session. Tell the user exactly this, in your own short words:
Lidless's hook is not on in this Codex, so nothing was moved. Type
`/hooks`, open UserPromptSubmit, and tick (and trust) "Lidless: checking
this session"; then send `$lidless-away` again. When Codex opens with
"Hooks need review", "Trust all and continue" does the same.

Do nothing else in this turn.

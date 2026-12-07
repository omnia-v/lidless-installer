# Lidless plugin for Codex CLI

- `$lidless-away` (or the words `lidless away`): move this session to your
  cloud sandbox. Lidless closes the Codex window itself, and the move goes
  on in its terminal and says when the laptop can be closed.
- In that terminal, Enter (or `lidless back`) brings the session home and
  opens Codex on it again.
- `$lidless-status`: which sessions are in the cloud; is the sandbox ready.

After each turn, what the session changed is copied to your sandbox in
the background, so a move only has to send the last changes.

Codex asks you once to trust a plugin's hooks before they run: when it
opens with "Hooks need review", choose "Trust all and continue" (or type
`/hooks` and tick the Lidless ones). Until then `$lidless-away` only says
so.

Needs the `lidless` CLI (`lidless join` or `lidless setup` installs this
plugin for you) and Codex signed in inside your sandbox
(`$lidless-signin` in Codex, or `lidless signin codex` in a terminal).

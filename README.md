# Lidless

Move a running Claude Code or Codex session from your laptop to your own
cloud sandbox, close the laptop, keep going from your phone, and bring it
back with the cloud's work merged in. The Claude window stays open the
whole time; nothing restarts.

This repository holds the released `lidless` command-line tool only.

## Quickstart

You need a Mac with Claude Code or Codex on it, and either an invitation
(`LJ1...`) from whoever runs your installation or the address of its site.

1. **Install and join** (one line; the first time, your sandbox takes a
   few minutes to be made):
   ```sh
   curl -fsSL https://raw.githubusercontent.com/omnia-v/lidless-installer/main/install.sh | sh -s -- LJ1...
   ```
   With a site instead of an invitation, `--login https://SITE` in place
   of `LJ1...`: the browser opens the site, you approve the code shown in
   the terminal, and your sandbox is made.
2. **Sign in to Claude Code and Codex in your sandbox.** Right after
   joining, Lidless asks whether to do it now (both, one after the other,
   if both are on your Mac), then offers to pair your phone. Later:
   `lidless signin claude` or `lidless signin codex`, or in an agent
   **`/lidless:setup`** (in Codex: **`$lidless-setup`**; when Codex first
   asks "Hooks need review", choose "Trust all and continue"). Each is
   Anthropic's or OpenAI's own sign-in, inside your sandbox: the agent
   never sees the link, code or token.
3. **Move.** Type **`/lidless:away`** (Codex: **`$lidless-away`**). When
   it says "Safe to close the laptop", close it. A first move may ask
   something first (a large project, secret files, a folder without
   git) and says how to answer (in Claude Code: `/lidless:yes` or
   `/lidless:no`).
4. **Come back.** Type **`back`** in the Claude window (for Codex, press
   Enter in its terminal), or run `lidless back` in the project folder.
   The cloud's work is merged in and the conversation goes on.

Stuck? `lidless checklist` says what is left and the next step;
`lidless doctor` checks your sandbox.

## Install

The install script checks the download's SHA-256 and, on a Mac, its
Developer ID signature before installing `lidless` into `~/.local/bin`:

```sh
curl -fsSL https://raw.githubusercontent.com/omnia-v/lidless-installer/main/install.sh | sh                  # install only
curl -fsSL https://raw.githubusercontent.com/omnia-v/lidless-installer/main/install.sh | sh -s -- LJ1...     # install, then lidless join LJ1...
```

Options, after `sh -s --`: `--login [SITE]` to sign in through your
installation's site right after installing, `--join` to be asked for the
invitation (so it stays out of your shell history), `--version 0.31.3` for
a given release, `--no-modify-path` to leave your shell profile alone;
`LIDLESS_INSTALL_DIR` puts it elsewhere. Otherwise the script adds one
block to `~/.zshrc` (for bash: `~/.bash_profile` on a Mac, `~/.bashrc`
on Linux), between `# >>> lidless >>>` and `# <<< lidless <<<`:
Lidless's launcher, which lets a session reopen in its window when it
comes back and puts `lidless` on your PATH. It is the same block `lidless
join` and `lidless plugin` keep; there is never a second one. Open a new
terminal tab afterwards. Run the script again to update: it says when you
are current, and updates the plugins in Claude Code and Codex with the
program. On a laptop that is connected already it only updates, also with
`--login` or an invitation, and says so.

With Homebrew instead, on a Mac:

```sh
brew tap omnia-v/lidless-installer https://github.com/omnia-v/lidless-installer
brew install --cask omnia-v/lidless-installer/lidless
```

(The tap line gives the full address: the repository is not named
`homebrew-...`, so Homebrew would not find it by the short name.)

The cask installs the program as released, signed with Lidless's Developer ID
and notarized by Apple; nothing is built, so it needs no developer tools.

On Linux, with Homebrew:

```sh
brew tap omnia-v/lidless-installer https://github.com/omnia-v/lidless-installer
brew install omnia-v/lidless-installer/lidless
```

Then `lidless join LJ1...` (below). After a Homebrew update, run `lidless plugin`.

## Get a sandbox

Without the invitation in the install line:

```sh
lidless join LJ1...   # once: makes your key, waits while your sandbox is made
```

`join` also adds Lidless's plugin to Claude Code and Codex, and the
launcher block above; open a new terminal tab afterwards. Then
`/lidless:setup` (Codex: `$lidless-setup`) signs your agents in, or from
a terminal: `lidless checklist` for the next step, `lidless signin` to
sign one in (it asks which: Claude Code or Codex).

If an agent later says its sign-in in your sandbox has expired (or was
signed out), `lidless signin claude` or `lidless signin codex` signs that
one in again. Lidless does not check sign-ins itself: the agent tells you,
as it would on your laptop.

(If you run the installation yourself: `lidless setup`, then `lidless signin`.)

## Use

In a Claude Code window:

| Type | What happens |
|---|---|
| `/lidless:away` | The session moves to your sandbox. The window says it is in the cloud and safe to close the laptop, and stays open. |
| `back` | The session comes home, in the same window, with an account of what was done in the cloud. |
| `/lidless:status` | What is in the cloud, what stayed on the laptop, and any move under way. |

While a session is away, what you type in its window is held, so the two
copies cannot drift apart. `lidless phone` pairs your phone's browser
with a page of your sessions in the cloud, as conversations you can
scroll and answer, with a notification when one asks you something or
finishes.

Two sessions of the same folder can both be in the cloud: they share
its copy there, as they share the folder on the laptop. The second
brings what changed in the folder on the laptop meanwhile; if a file
was changed both on the laptop and in the cloud, it says which and
stays on the laptop. The first to come back brings its conversation;
the folder's files come back with the last.

If a move needs an answer first (a large first move, secret files, a folder
without git), it says what it found and moves nothing until you answer:
`/lidless:yes` or `/lidless:no`. In a window that was opened before an
update, the same answers are `/lidless:away yes` and `/lidless:away no`;
the question shows whichever form that window can run.

## Codex

A Codex CLI session moves too. `$lidless-setup` (or `/lidless:setup`)
signs Codex in with the rest; from a terminal it is `lidless signin
codex`, Codex's own sign-in in your sandbox with a one-time code. If you
installed Codex after joining, `lidless plugin` adds Lidless's plugin to
it.

`lidless signin codex` first lets your sandbox download (Codex is installed
there at your laptop's version) and reach OpenAI, and says so with how to
turn each off again (`lidless allow --remove packages`, `lidless allow
--remove codex`). If you turned OpenAI off, it stops and says `lidless allow
codex`. `lidless pair codex` and a Codex move do the same.

Then open a new terminal tab and start `codex` there. When Codex opens
with "Hooks need review", choose "Trust all and continue" (Codex asks
that once for every plugin, and again after a plugin update). If you
missed that, or the hook was switched off: in Codex type `/hooks`, open
UserPromptSubmit and tick "Lidless: checking this session". Until then
`$lidless-away` does nothing; `lidless plugin` and `lidless checklist` say
so.

In the Codex window:

- `$lidless-away`: move this session. Lidless closes that Codex window
  itself, and the move goes on in its terminal and says when the laptop
  can be closed; Enter there brings the session back and opens Codex on
  it again. Only where Lidless cannot tell which window is the session's
  (two Codex windows on one folder, or a window opened before you updated
  Lidless) does it ask you to quit Codex instead (Ctrl+C twice): in a tab
  opened since Lidless was set up the move then starts by itself; in any
  other tab, run `lidless away` there.
- `$lidless-away run the tests and fix what fails`: the same, and the
  cloud copy starts on that instruction at once.
- `$lidless-status`: what is in the cloud.

In that terminal, Enter (or `lidless back` anywhere in the folder) brings
the session home and opens Codex on it again, with what the cloud did.

Before anything is sent, a Codex move checks that Codex in your sandbox is at
your laptop's version and signed in, and that you have trusted the folder
in Codex on the laptop; if not, it says what to do and "Nothing was moved." From a
terminal, without the plugin, the same is `lidless away [--then "..."]`
after quitting Codex, and `lidless back`.

## What travels

- A git project: what git lists, its history, and the conversation. If
  you also committed on the laptop while the session was away, your
  branches stay as they are and the cloud's commits come back on
  `lidless-cloud/<branch>` (`git log lidless-cloud/main`).
- Secret files (`.env`, keys) only if you say yes; they are encrypted on
  the way and where they are kept, and the agent in the cloud can read them
  as it can on your laptop. `lidless secrets` lists them.
- A folder without git: decided by the kind of project; a `.lidlessignore`
  file (gitignore syntax) says the rest. `lidless gitignore` prints a
  starting `.gitignore` if you want one.
- `lidless carry FOLDER` always takes a folder along; `lidless leave FOLDER`
  never does.
- MCP servers: a move names each one and says whether it goes along. A
  remote server does once its host is allowed (`lidless allow
  mcp.example.com`), one started with `npx` once packages are (`lidless
  allow packages`). A server that is given a secret, or that runs a
  program of your laptop, stays. `lidless cloud-state` shows what each
  did in the cloud.

Everything is encrypted with a key that only your laptop holds before it
leaves the laptop. Back it up once: `lidless key backup`.

### Tokens the sandbox never holds

For npm, GitHub (git and its API), GitLab and PyPI uploads, your Lidless
installation can keep a token for you and put it on your sandbox's
requests to that host:

    lidless token add registry.npmjs.org     # asks for the token, hidden
    lidless token                            # which hosts have one
    lidless token remove registry.npmjs.org

The token is kept by the installation, never in your sandbox, so nothing
running there can read or copy it; npm and git there are given a
placeholder. But anything running in your sandbox, an agent misled by
what it reads included, can still use it with that host: a token that
may publish packages or push to every repository can be used to do just
that. Give it no more than the sandbox's work needs, read-only where you
can (an npm read-only token; a fine-grained GitHub token for the
repositories it works on). Also: requests to that host go through the
installation's gateway, which reads them in clear text to add the token.
A session already running in your sandbox when you add a token keeps
failing with that host until it starts again (`lidless back`, then
`lidless away`); the command reminds you.

## If something goes wrong

- **The network goes away during a move:** the tab's title says "Waiting
  for the network (gives up at ...)". It waits two minutes. Back in time, it
  goes on; if not, it stops and the session is still where it was. Give the
  command again when you are online.
- **A move was interrupted in its last step** (the laptop lost power): the
  window is held, and the next thing you type finishes the move or undoes
  it.
- **After a return you want the laptop as it was before:** `lidless undo`.
- **Your sandbox's disk is nearly full:** `lidless status` says so from
  85%. `lidless disk` shows what uses it, largest first (`lidless disk
  FOLDER` looks into one folder). The sandbox empties its own caches and
  removes project copies you have not used lately when a move needs the
  room; `lidless forget FOLDER` removes one project's copy now. Your
  laptop's copy is never touched.
- **A return says "This laptop's disk is too full":** that is your
  laptop's own disk. A return of under 1 GB (most are: a conversation
  and the files it changed) leaves at least 5 GB free; a larger one
  leaves 5% of the disk (at least 5 GB, at most 20 GB). The session
  stays in the cloud until there is room; `lidless status` warns while
  a session is in the cloud and the disk is that full.
- **Ctrl+C during a move** undoes it after the step under way, and the
  session stays on the laptop. Ctrl+C again stops at once; the next
  `lidless` command then finishes the move or undoes it.
- **An agent in the cloud says it is not signed in, or its sign-in
  expired:** `lidless signin claude` (or `codex`) signs it in again in
  your sandbox.
- **`$lidless-away` does nothing in Codex:** Lidless's hook is not
  trusted or is switched off; `lidless checklist` says how to turn it on.
- **Anything else:** `lidless doctor` checks your sandbox; `lidless help`
  lists every command.

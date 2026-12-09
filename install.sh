#!/bin/sh
# Lidless installer: downloads a release for this machine, checks its
# SHA-256 against the release's checksum file (and, on a Mac, its Developer
# ID signature), installs `lidless`, and gets the laptop going:
#
#   curl -fsSL https://raw.githubusercontent.com/omnia-v/lidless-installer/main/install.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/omnia-v/lidless-installer/main/install.sh | sh -s -- --login
#   curl -fsSL https://raw.githubusercontent.com/omnia-v/lidless-installer/main/install.sh | sh -s -- --join
#
# Options, after `sh -s --`:
#   --login [SITE]      connect this laptop via browser sign-in right after install
#   --join              prompt for an invitation code (keeps LJ1... out of shell history)
#   LJ1...              join immediately with an invitation code
#   --version X.Y.Z     a given release instead of the latest (or LIDLESS_VERSION)
#   --no-modify-path    leave the shell profile alone (no launcher, no PATH)
# LIDLESS_INSTALL_DIR: where lidless goes (default ~/.local/bin).
#
# The shell profile gets one block, between "# >>> lidless >>>" and
# "# <<< lidless <<<": Lidless's launcher, which also puts lidless's folder
# on PATH. It is the block lidless join and lidless plugin keep; never a
# second one.
set -eu
REPO="omnia-v/lidless-installer"
# The team whose Developer ID signs the macOS binaries. Empty in the
# source; the release writes it in (scripts/release.sh).
TEAM="7U84DHH7MJ"
VERSION="${LIDLESS_VERSION:-latest}"
INVITE=""
DO_LOGIN=0
LOGIN_SITE=""
DO_JOIN_PROMPT=0
MODIFY_PATH=1
while [ $# -gt 0 ]; do
  case "$1" in
    --version|-v) [ $# -ge 2 ] || { echo "lidless: --version needs a version, e.g. 0.31.0" >&2; exit 2; }; VERSION=$2; shift ;;
    --version=*) VERSION=${1#--version=} ;;
    --login)
      DO_LOGIN=1
      if [ $# -ge 2 ]; then
        case "$2" in https://*|http://*) LOGIN_SITE=$2; shift ;; esac
      fi
      ;;
    --login=*) DO_LOGIN=1; LOGIN_SITE=${1#--login=} ;;
    --join) DO_JOIN_PROMPT=1 ;;
    --no-modify-path) MODIFY_PATH=0 ;;
    LJ1*) INVITE=$1 ;;
    -h|--help) sed -n '2,20p' "$0" 2>/dev/null | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "lidless: unknown option $1 (use --login, --join, --version, --no-modify-path, or an LJ1... invitation)" >&2; exit 2 ;;
  esac
  shift
done
case "$VERSION" in latest|v*) ;; *) VERSION="v$VERSION" ;; esac

# Colour only for a terminal that shows it.
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then B=$(printf '\033[1m'); D=$(printf '\033[2m'); R=$(printf '\033[0m'); else B=""; D=""; R=""; fi
say() { printf '%s\n' "$*"; }
die() { printf 'lidless: %s\n' "$*" >&2; exit 1; }

os=$(uname -s | tr '[:upper:]' '[:lower:]')
case "$os" in darwin|linux) ;; *) die "unsupported OS $os (macOS and Linux are)" ;; esac
arch=$(uname -m)
case "$arch" in x86_64|amd64) arch=amd64 ;; arm64|aarch64) arch=arm64 ;; *) die "unsupported CPU $arch" ;; esac
command -v curl >/dev/null 2>&1 || die "curl is needed"

dest="${LIDLESS_INSTALL_DIR:-$HOME/.local/bin}"
# Which release "latest" is, from where GitHub sends its address (no API
# call, no rate limit): so an install that is current downloads nothing.
if [ "$VERSION" = latest ]; then
  tag=$(curl --proto =https --tlsv1.2 -fsSI "https://github.com/$REPO/releases/latest" 2>/dev/null | tr -d '\r' | sed -n 's#^[Ll]ocation: .*/tag/\(v[^/]*\)$#\1#p' | tail -1)
  [ -n "$tag" ] || die "could not find the latest release of $REPO (network?)"
else
  tag=$VERSION
fi
want_v=${tag#v}
have_v=""
[ -x "$dest/lidless" ] && have_v=$("$dest/lidless" version 2>/dev/null | awk '{print $2}') || true

if [ "$have_v" = "$want_v" ]; then
  say "lidless $want_v is already installed and current ($dest/lidless)."
else
  base="https://github.com/$REPO/releases/download/$tag"
  file="lidless_${os}_${arch}.tar.gz"
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  say "${D}Downloading${R} lidless $want_v ${D}for $os/$arch${R}"
  if [ -t 2 ]; then
    curl --proto =https --tlsv1.2 -fL --progress-bar -o "$tmp/$file" "$base/$file" || die "download failed: $base/$file"
  else
    curl --proto =https --tlsv1.2 -fsSL -o "$tmp/$file" "$base/$file" || die "download failed: $base/$file"
  fi
  curl --proto =https --tlsv1.2 -fsSL -o "$tmp/checksums.txt" "$base/checksums.txt" || die "could not fetch the release's checksums"
  want=$(awk -v f="$file" '$2==f {print $1}' "$tmp/checksums.txt")
  if command -v sha256sum >/dev/null 2>&1; then got=$(sha256sum "$tmp/$file" | awk '{print $1}'); else got=$(shasum -a 256 "$tmp/$file" | awk '{print $1}'); fi
  [ -n "$want" ] && [ "$want" = "$got" ] || die "checksum mismatch, not installing"
  # Only the one program, never whatever else an archive might hold.
  tar -xzOf "$tmp/$file" lidless > "$tmp/lidless" || die "the download holds no lidless"
  # On a Mac: the program must carry Lidless's Developer ID signature, whole
  # and untouched. The checksum above comes from the same place as the file;
  # this check ends at Apple's certificate, which that place cannot forge.
  # (codesign is part of macOS itself: a Mac without it is refused, not
  # let through unchecked; release item 12.)
  if [ "$os" = darwin ] && [ -n "$TEAM" ]; then
    command -v codesign >/dev/null 2>&1 || die "this Mac has no codesign, so the download's signature cannot be checked; not installing"
    codesign --verify --strict -R="anchor apple generic and identifier \"com.lidless.cli\" and certificate leaf[subject.OU] = \"$TEAM\"" "$tmp/lidless" 2>/dev/null ||
      die "the download is not signed by Lidless's Developer ID, not installing"
    say "${D}Signature checked (Developer ID, team $TEAM)${R}"
  fi
  mkdir -p "$dest"
  # Beside the old one, then moved over it: a running lidless keeps its
  # own file, and a cut install leaves the old one whole.
  install -m 0755 "$tmp/lidless" "$dest/.lidless.new"
  mv -f "$dest/.lidless.new" "$dest/lidless"
  if [ -n "$have_v" ]; then say "Updated lidless $have_v -> ${B}$want_v${R} ($dest/lidless)"; else say "Installed ${B}lidless $want_v${R} ($dest/lidless)"; fi
fi

# The launcher, with lidless's folder on PATH, into the shell profile. A
# release from before shell-setup does not know it (exit 2): said, as before.
on_path=1
case ":$PATH:" in *":$dest:"*) ;; *) on_path=0 ;; esac
if [ "$MODIFY_PATH" = 1 ]; then
  if out=$("$dest/lidless" shell-setup 2>&1); then
    say "${D}$out${R}"
  elif [ "$on_path" = 0 ]; then
    say "Add $dest to your PATH (then open a new terminal tab): export PATH=\"$dest:\$PATH\""
  fi
elif [ "$on_path" = 0 ]; then
  say "Not changing your shell profile (--no-modify-path): lidless is at $dest/lidless"
fi
# This terminal does not read the profile again: lidless by its full path
# here when it is not on this terminal's PATH.
cmd=lidless; [ "$on_path" = 1 ] || cmd="$dest/lidless"

if [ -f "$HOME/.lidless/config.json" ]; then
  # An update: the agents' plugins have to match the CLI (their hooks are
  # what keeps a session's window fenced while it is away).
  say ""
  # Logging in or joining is for a laptop without a sandbox: on this one it
  # would be refused. Said, not dropped without a word (2026-12-09: --login
  # on the owner's Mac printed only the update).
  if [ "$DO_LOGIN" = 1 ] || [ "$DO_JOIN_PROMPT" = 1 ] || [ -n "$INVITE" ]; then
    say "This laptop is connected to a sandbox already, so it was updated, not logged in again (lidless status shows it)."
    say ""
  fi
  "$dest/lidless" plugin --no-shell || say "Then update the plugins: lidless plugin"
  say ""
  say "${B}Done.${R} Claude and Codex windows opened from now on use it."
elif [ "$DO_LOGIN" = 1 ]; then
  say ""
  if (exec < /dev/tty) 2>/dev/null; then
    if [ -n "$LOGIN_SITE" ]; then "$dest/lidless" login "$LOGIN_SITE" < /dev/tty; else "$dest/lidless" login < /dev/tty; fi
  else
    if [ -n "$LOGIN_SITE" ]; then "$dest/lidless" login "$LOGIN_SITE"; else "$dest/lidless" login; fi
  fi
elif [ "$DO_JOIN_PROMPT" = 1 ] && [ -z "$INVITE" ]; then
  say ""
  # Only from the terminal: under `curl ... | sh` this script's own input
  # is the script, and a read from it would take its next line.
  (exec < /dev/tty) 2>/dev/null || die "--join asks in a terminal, and there is none: give the invitation instead (sh -s -- LJ1...), or run: $dest/lidless join"
  printf 'Paste your invitation code (LJ1...): ' > /dev/tty
  IFS= read -r INVITE < /dev/tty || INVITE=""
  case "$INVITE" in LJ1*) ;; "") die "no invitation code entered" ;; *) die "an invitation starts with LJ1" ;; esac
  "$dest/lidless" join "$INVITE" < /dev/tty
elif [ -n "$INVITE" ]; then
  say ""
  # Run with the terminal as its input, not this script's pipe: join may
  # ask (the Keychain, a name).
  # (/dev/tty can be there with no terminal behind it: tried, not trusted.)
  if (exec < /dev/tty) 2>/dev/null; then "$dest/lidless" join "$INVITE" < /dev/tty; else "$dest/lidless" join "$INVITE"; fi
else
  say ""
  # The first step comes from lidless itself (its checklist), so it is
  # never a command this release cannot do: a release without a site
  # built in offers lidless login only with the site's address (2026-12-09:
  # "lidless login" alone answered "no server to sign in to").
  next=$("$dest/lidless" checklist 2>/dev/null | sed -n 's/^Next: //p' | sed 's/ *(yours to do)$//' | head -n 1)
  [ -n "$next" ] || next="lidless join LJ1... (the invitation code you were given)"
  say "${B}Next:${R} connect this laptop to your sandbox:"
  say ""
  say "  $next"
  say ""
  [ "$cmd" = lidless ] || [ "$MODIFY_PATH" = 0 ] || say "${D}(New terminal tabs know it as just: lidless — or run: exec \$SHELL -l)${R}"
  say "${D}(Running the installation yourself? $cmd setup)${R}"
fi

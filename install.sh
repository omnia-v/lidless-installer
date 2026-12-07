#!/bin/sh
# Lidless installer: downloads a release for this machine, checks its
# SHA-256 against the release's checksum file (and, on a Mac, its Developer
# ID signature), installs `lidless`, and gets the laptop going:
#
#   curl -fsSL https://raw.githubusercontent.com/omnia-v/lidless-installer/main/install.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/omnia-v/lidless-installer/main/install.sh | sh -s -- LJ1...
#
# With an invitation (the LJ1... word) it joins this laptop to its sandbox
# at once (lidless join). Options, after `sh -s --`:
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
MODIFY_PATH=1
while [ $# -gt 0 ]; do
  case "$1" in
    --version|-v) [ $# -ge 2 ] || { echo "lidless: --version needs a version, e.g. 0.31.0" >&2; exit 2; }; VERSION=$2; shift ;;
    --version=*) VERSION=${1#--version=} ;;
    --no-modify-path) MODIFY_PATH=0 ;;
    LJ1*) INVITE=$1 ;;
    -h|--help) sed -n '2,18p' "$0" 2>/dev/null | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "lidless: unknown option $1 (an invitation starts with LJ1)" >&2; exit 2 ;;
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
  tag=$(curl -fsSI "https://github.com/$REPO/releases/latest" 2>/dev/null | tr -d '\r' | sed -n 's#^[Ll]ocation: .*/tag/\(v[^/]*\)$#\1#p' | tail -1)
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
    curl -fL --progress-bar -o "$tmp/$file" "$base/$file" || die "download failed: $base/$file"
  else
    curl -fsSL -o "$tmp/$file" "$base/$file" || die "download failed: $base/$file"
  fi
  curl -fsSL -o "$tmp/checksums.txt" "$base/checksums.txt" || die "could not fetch the release's checksums"
  want=$(awk -v f="$file" '$2==f {print $1}' "$tmp/checksums.txt")
  if command -v sha256sum >/dev/null 2>&1; then got=$(sha256sum "$tmp/$file" | awk '{print $1}'); else got=$(shasum -a 256 "$tmp/$file" | awk '{print $1}'); fi
  [ -n "$want" ] && [ "$want" = "$got" ] || die "checksum mismatch, not installing"
  tar -xzf "$tmp/$file" -C "$tmp"
  # On a Mac: the program must carry Lidless's Developer ID signature, whole
  # and untouched. The checksum above comes from the same place as the file;
  # this check ends at Apple's certificate, which that place cannot forge.
  # (codesign is part of macOS itself: a Mac without it is refused, not
  # let through unchecked; release item 12.)
  if [ "$os" = darwin ] && [ -n "$TEAM" ]; then
    command -v codesign >/dev/null 2>&1 || die "this Mac has no codesign, so the download's signature cannot be checked; not installing"
    codesign --verify --strict -R="anchor apple generic and certificate leaf[subject.OU] = \"$TEAM\"" "$tmp/lidless" 2>/dev/null ||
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
  "$dest/lidless" plugin --no-shell || say "Then update the plugins: lidless plugin"
  say ""
  say "${B}Done.${R} Claude and Codex windows opened from now on use it."
elif [ -n "$INVITE" ]; then
  say ""
  # Run with the terminal as its input, not this script's pipe: join may
  # ask (the Keychain, a name).
  # (/dev/tty can be there with no terminal behind it: tried, not trusted.)
  if (exec < /dev/tty) 2>/dev/null; then "$dest/lidless" join "$INVITE" < /dev/tty; else "$dest/lidless" join "$INVITE"; fi
else
  say ""
  say "${B}Next:${R} join this laptop to your sandbox with the invitation you were given:"
  say ""
  say "  $cmd join LJ1..."
  say ""
  [ "$cmd" = lidless ] || [ "$MODIFY_PATH" = 0 ] || say "${D}(New terminal tabs know it as just: lidless)${R}"
  say "${D}(Running the installation yourself? $cmd setup)${R}"
fi

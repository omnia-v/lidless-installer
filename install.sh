#!/bin/sh
# Lidless installer: downloads the latest release for this machine, checks
# its SHA-256 against the release's checksum file, and installs `lidless`.
#   curl -fsSL https://raw.githubusercontent.com/omnia-v/lidless-installer/main/install.sh | sh
set -eu
REPO="omnia-v/lidless-installer"
# The team whose Developer ID signs the macOS binaries. Empty in the
# source; the release writes it in (scripts/release.sh).
TEAM="7U84DHH7MJ"
VERSION="${LIDLESS_VERSION:-latest}"

os=$(uname -s | tr '[:upper:]' '[:lower:]')
case "$os" in darwin|linux) ;; *) echo "lidless: unsupported OS $os" >&2; exit 1 ;; esac
arch=$(uname -m)
case "$arch" in x86_64|amd64) arch=amd64 ;; arm64|aarch64) arch=arm64 ;; *) echo "lidless: unsupported CPU $arch" >&2; exit 1 ;; esac

if [ "$VERSION" = latest ]; then
  base="https://github.com/$REPO/releases/latest/download"
else
  base="https://github.com/$REPO/releases/download/$VERSION"
fi
file="lidless_${os}_${arch}.tar.gz"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
echo "Downloading $file"
curl -fsSL -o "$tmp/$file" "$base/$file"
curl -fsSL -o "$tmp/checksums.txt" "$base/checksums.txt"
want=$(awk -v f="$file" '$2==f {print $1}' "$tmp/checksums.txt")
if command -v sha256sum >/dev/null 2>&1; then got=$(sha256sum "$tmp/$file" | awk '{print $1}'); else got=$(shasum -a 256 "$tmp/$file" | awk '{print $1}'); fi
[ -n "$want" ] && [ "$want" = "$got" ] || { echo "lidless: checksum mismatch, not installing" >&2; exit 1; }
tar -xzf "$tmp/$file" -C "$tmp"
# On a Mac: the program must carry Lidless's Developer ID signature, whole
# and untouched. The checksum above comes from the same place as the file;
# this check ends at Apple's certificate, which that place cannot forge.
# (codesign is part of macOS itself: a Mac without it is refused, not
# let through unchecked; release item 12.)
if [ "$os" = darwin ] && [ -n "$TEAM" ]; then
  command -v codesign >/dev/null 2>&1 || { echo "lidless: this Mac has no codesign, so the download's signature cannot be checked; not installing" >&2; exit 1; }
  codesign --verify --strict -R="anchor apple generic and certificate leaf[subject.OU] = \"$TEAM\"" "$tmp/lidless" 2>/dev/null ||
    { echo "lidless: the download is not signed by Lidless's Developer ID, not installing" >&2; exit 1; }
  echo "Signature checked (Developer ID, team $TEAM)"
fi

dest="${LIDLESS_INSTALL_DIR:-$HOME/.local/bin}"
mkdir -p "$dest"
install -m 0755 "$tmp/lidless" "$dest/lidless"
echo "Installed $dest/lidless ($("$dest/lidless" version))"
# The file a new terminal reads, by the shell in use (it said ~/.zshrc on
# every machine, also where the shell is bash).
case "${SHELL:-}" in */zsh) rc="~/.zshrc" ;; */bash) if [ "$os" = darwin ]; then rc="~/.bash_profile"; else rc="~/.bashrc"; fi ;; *) rc="~/.profile" ;; esac
case ":$PATH:" in *":$dest:"*) ;; *) echo "Add $dest to your PATH, e.g.: echo 'export PATH=\"$dest:\$PATH\"' >> $rc   (then open a new terminal)" ;; esac
if [ -f "$HOME/.lidless/config.json" ]; then
  # An update: the Claude Code plugin has to match the CLI (its hooks are
  # what keeps a session's window fenced while it is away).
  if command -v claude >/dev/null 2>&1 && "$dest/lidless" plugin >/dev/null 2>&1; then
    echo "Updated, and the Claude Code plugin with it. Claude windows opened from now on use it; in a terminal tab opened before Lidless was set up, run: exec \$SHELL"
  else
    echo "Updated. Now update the plugins too (Claude Code and Codex):  lidless plugin"
  fi
else
  echo "Next: lidless join LJ1...   (with the invitation you were given; lidless setup if you run the installation yourself)"
fi

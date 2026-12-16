#!/usr/bin/env bash
# Installs GnuPG 2.2+ and a passphrase prompt (pinentry). Optional: AWS CLI for Quest 7.
# macOS (Homebrew), Debian/Ubuntu/WSL (apt), Fedora/RHEL (dnf). Safe to re-run.   DRY_RUN=1 prints only.
set -euo pipefail
DRY_RUN="${DRY_RUN:-0}"; WITH_AWS="${WITH_AWS:-0}"
say() { printf '%s\n' "$*"; }
run() { if [ "$DRY_RUN" = 1 ]; then say "   [dry-run] $*"; else say "   \$ $*"; eval "$@"; fi; }
have() { command -v "$1" >/dev/null 2>&1; }
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
OS="$(uname -s)"
say "🧰 Installing prerequisites on $OS"

case "$OS" in
  Darwin)
    have brew || { say "Install Homebrew from https://brew.sh first, then re-run 'make prereqs'."; exit 1; }
    have gpg || run "brew install gnupg"
    have pinentry-mac || run "brew install pinentry-mac"
    mkdir -p ~/.gnupg && chmod 700 ~/.gnupg
    if ! grep -q '^pinentry-program' ~/.gnupg/gpg-agent.conf 2>/dev/null; then
      run "echo \"pinentry-program \$(brew --prefix)/bin/pinentry-mac\" >> ~/.gnupg/gpg-agent.conf && gpgconf --kill gpg-agent"
    fi
    [ "$WITH_AWS" = 1 ] && { have aws || run "brew install awscli"; }
    ;;
  Linux)
    if have apt-get; then
      run "$SUDO apt-get update -y"
      run "$SUDO apt-get install -y gnupg pinentry-curses git make"
      [ "$WITH_AWS" = 1 ] && { have aws || run "$SUDO apt-get install -y unzip curl && tmp=\$(mktemp -d) && curl -fsSL https://awscli.amazonaws.com/awscli-exe-linux-\$(uname -m).zip -o \$tmp/a.zip && unzip -q \$tmp/a.zip -d \$tmp && $SUDO \$tmp/aws/install && rm -rf \$tmp"; }
    elif have dnf; then
      run "$SUDO dnf install -y gnupg2 pinentry git make"
      [ "$WITH_AWS" = 1 ] && { have aws || run "$SUDO dnf install -y awscli2"; }
    else say "Unsupported distro. Install GnuPG 2.2+ and pinentry yourself."; exit 1; fi
    ;;
  *) say "Unsupported OS '$OS'. On Windows use WSL2 (see README), or Gpg4win."; exit 1 ;;
esac

[ "$DRY_RUN" = 1 ] && exit 0
say ""; gpg --version | head -1
grep -q 'GPG_TTY' ~/.bashrc ~/.zshrc 2>/dev/null || say "💡 Add this to your ~/.bashrc or ~/.zshrc so passphrase prompts work in every terminal:  export GPG_TTY=\$(tty)"
say "✅ Ready. Next: make setup"

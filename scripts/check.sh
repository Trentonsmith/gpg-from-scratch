#!/usr/bin/env bash
# Checks gpg is installed and modern, and that your settings are in place.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
command -v gpg >/dev/null 2>&1 || die "gpg is not installed. Run: make prereqs"
ver="$(gpg --version | awk 'NR==1{print $3}')"
major="${ver%%.*}"; rest="${ver#*.}"; minor="${rest%%.*}"
if [ "$major" -lt 2 ] || { [ "$major" = 2 ] && [ "$minor" -lt 5 ]; }; then
  die "gpg $ver is too old. This lab uses post-quantum (Kyber/ML-KEM) keys, which need GnuPG 2.5+. Run: make prereqs"
fi
gpg --version | grep -q 'Kyber' || die "This gpg ($ver) was built without Kyber (post-quantum) support. Run: make prereqs"
require_student
say "✅ gpg $ver with post-quantum Kyber, guild name '$STUDENT', key email <$STUDENT_EMAIL>, vault $VAULT"
[ -n "$GPG_TTY" ] || warn "No terminal detected; passphrase prompts may fail. Run make from a real terminal."
f="$(my_fpr)"
if [ -n "$f" ]; then say "🔑 You already have a key: $(pretty_fpr "$f")"; else say "➡️  Next: Quest 1 (quests/1-forge.md)"; fi

#!/usr/bin/env bash
# quest.sh            show your badges and rune fragments
# quest.sh award NAME record a badge (called by verify.sh)
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
DIR="$ROOT/.quest"

declare -a ORDER=(forge insure handshake courier notary scroll)
# (case statements instead of associative arrays: macOS ships bash 3.2)
title() {
  case "$1" in
    forge) echo "🔨 Keysmith        — forged your own keypair" ;;
    insure) echo "🛟 Insured          — revocation certificate + key backup in your vault" ;;
    handshake) echo "🤝 Trusted Hands    — verified a partner's fingerprint and vouched for their key" ;;
    courier) echo "📨 Secret Courier   — decrypted a signed message from a verified partner" ;;
    notary) echo "🖋️  Notary           — signed a document anyone can check" ;;
    scroll) echo "📜 Scroll Breaker   — read the Guildmaster's sealed scroll (and spotted the impostor)" ;;
    *) echo "$1" ;;
  esac
}
rune_no() {
  case "$1" in forge) echo 1 ;; insure) echo 2 ;; handshake) echo 3 ;; courier) echo 4 ;; notary) echo 5 ;; *) echo "" ;; esac
}

rune() { # rune N -> Nth word of RUNES (empty if not sealed yet)
  local n="$1"; set -- $RUNES; eval "echo \${$n:-}"
}

case "${1:-show}" in
  award)
    name="${2:?badge name}"
    mkdir -p "$DIR"
    if [ ! -f "$DIR/$name" ]; then
      touch "$DIR/$name"
      say ""; say "🏅 BADGE UNLOCKED: $(title "$name")"
    fi
    no="$(rune_no "$name")"
    if [ -n "$no" ]; then
      r="$(rune "$no")"
      if [ "$SEAL_MODE" = runes ] && [ -n "$r" ]; then
        say "🔮 Rune fragment $no of 5: $r     (write it down, you'll need all five in Quest 6)"
      elif [ "$SEAL_MODE" = roster ]; then
        say "🔮 No runes needed this class: the Guildmaster will seal the scroll to your public key."
      else
        say "🔮 Rune fragment $no: (not carved yet, the Guildmaster hasn't sealed the scroll)"
      fi
    fi
    say ""
    ;;
  show)
    say "🎮 Your quest log${STUDENT:+ ($STUDENT)}"
    n=0
    for b in "${ORDER[@]}"; do
      if [ -f "$DIR/$b" ]; then say "  ✅ $(title "$b")"; n=$((n + 1)); else say "  ⬜ $(title "$b")"; fi
    done
    say "  $n/${#ORDER[@]} badges"
    if [ "$SEAL_MODE" = runes ]; then
      line=""
      for b in forge insure handshake courier notary; do
        if [ -f "$DIR/$b" ]; then line="$line$(rune "$(rune_no "$b")") "; else line="$line????? "; fi
      done
      say "  🔮 Runes: $line"
    fi
    if [ "$n" = "${#ORDER[@]}" ]; then say "  👑 You are a full member of the Cipher Guild."; fi
    ;;
  *) die "usage: quest.sh [show|award NAME]" ;;
esac

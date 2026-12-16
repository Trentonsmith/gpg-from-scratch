#!/usr/bin/env bash
# quest.sh            show your badges and rune fragments
# quest.sh award NAME record a badge (called by verify.sh)
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
DIR="$ROOT/.quest"

declare -a ORDER=(forge insure handshake courier notary scroll)
declare -A TITLE=(
  [forge]="🔨 Keysmith        — forged your own keypair"
  [insure]="🛟 Insured          — revocation certificate + key backup in your vault"
  [handshake]="🤝 Trusted Hands    — verified a partner's fingerprint and vouched for their key"
  [courier]="📨 Secret Courier   — decrypted a signed message from a verified partner"
  [notary]="🖋️  Notary           — signed a document anyone can check"
  [scroll]="📜 Scroll Breaker   — read the Guildmaster's sealed scroll (and spotted the impostor)"
)
declare -A RUNE_NO=([forge]=1 [insure]=2 [handshake]=3 [courier]=4 [notary]=5)

rune() { # rune N -> Nth word of RUNES (empty if not sealed yet)
  local n="$1"; set -- $RUNES; eval "echo \${$n:-}"
}

case "${1:-show}" in
  award)
    name="${2:?badge name}"
    mkdir -p "$DIR"
    if [ ! -f "$DIR/$name" ]; then
      touch "$DIR/$name"
      say ""; say "🏅 BADGE UNLOCKED: ${TITLE[$name]:-$name}"
    fi
    if [ -n "${RUNE_NO[$name]:-}" ]; then
      r="$(rune "${RUNE_NO[$name]}")"
      if [ "$SEAL_MODE" = runes ] && [ -n "$r" ]; then
        say "🔮 Rune fragment ${RUNE_NO[$name]} of 5: $r     (write it down, you'll need all five in Quest 6)"
      elif [ "$SEAL_MODE" = roster ]; then
        say "🔮 No runes needed this class: the Guildmaster will seal the scroll to your public key."
      else
        say "🔮 Rune fragment ${RUNE_NO[$name]}: (not carved yet, the Guildmaster hasn't sealed the scroll)"
      fi
    fi
    say ""
    ;;
  show)
    say "🎮 Your quest log${STUDENT:+ ($STUDENT)}"
    n=0
    for b in "${ORDER[@]}"; do
      if [ -f "$DIR/$b" ]; then say "  ✅ ${TITLE[$b]}"; n=$((n + 1)); else say "  ⬜ ${TITLE[$b]}"; fi
    done
    say "  $n/${#ORDER[@]} badges"
    if [ "$SEAL_MODE" = runes ]; then
      line=""
      for b in forge insure handshake courier notary; do
        if [ -f "$DIR/$b" ]; then line+="$(rune "${RUNE_NO[$b]}") "; else line+="????? "; fi
      done
      say "  🔮 Runes: $line"
    fi
    if [ "$n" = "${#ORDER[@]}" ]; then say "  👑 You are a full member of the Cipher Guild."; fi
    ;;
  *) die "usage: quest.sh [show|award NAME]" ;;
esac

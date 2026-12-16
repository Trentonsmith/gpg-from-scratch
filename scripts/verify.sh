#!/usr/bin/env bash
# verify.sh <quest> [args]   Checks that you really did a quest, then awards the badge.
#   forge | insure | handshake | courier FILE | notary | scroll [ANSWER]
# It only READS your keyring. It never creates, changes or exports keys for you: you do that by hand.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
require_student
award() { bash "$ROOT/scripts/quest.sh" award "$1"; }

MY="$(my_fpr)"
need_key() {
  [ -n "$MY" ] || die "No usable secret key for <$STUDENT_EMAIL> in your keyring.
   Do Quest 1 first:  gpg --full-generate-key
   (Used a different email? Fix STUDENT_EMAIL in .env, or add it: gpg --quick-add-uid <old-email> \"Name <$STUDENT_EMAIL>\")"
}

# Files in the vault, newest first
vault_files() { find "$VAULT" -maxdepth 2 -type f 2>/dev/null; }

case "${1:-}" in

forge)
  need_key
  line="$(gpg --with-colons --list-secret-keys "$MY" | awk -F: '/^sec/{print; exit}')"
  algo="$(cut -d: -f4 <<<"$line")"; bits="$(cut -d: -f3 <<<"$line")"; expires="$(cut -d: -f7 <<<"$line")"
  case "$algo" in
    22) say "✅ Primary key: Ed25519 (modern elliptic-curve, the default since GnuPG 2.3)" ;;
    1)  if [ "$bits" -lt 3072 ]; then die "RSA-$bits is too small. Make a new key with at least 3072 bits (or the default ed25519)."; fi
        say "✅ Primary key: RSA-$bits" ;;
    *)  say "✅ Primary key: algorithm $algo, $bits bits" ;;
  esac
  # The subkey gpg encrypts to is the NEWEST valid encryption subkey. It must be post-quantum (Kyber = algo 8).
  enc="$(gpg --with-colons --list-secret-keys "$MY" |
    awk -F: '/^ssb/ && $12 ~ /e/ && $2 !~ /[reid]/ { if ($6 >= best) { best=$6; algo=$4; name=$17 } } END { if (algo) print algo, name }')"
  [ -n "$enc" ] || die "Your key has no encryption subkey, so nobody can encrypt to you. Add a post-quantum one:
   gpg --quick-add-key $MY ky768_cv25519 encr 2y"
  if [ "${enc%% *}" != 8 ]; then
    die "Your encryption subkey is classic (${enc#* }), not post-quantum. Add a Kyber one (gpg uses the newest):
   gpg --quick-add-key $MY ky768_cv25519 encr 2y"
  fi
  say "✅ Post-quantum encryption subkey: ${enc#* } (ML-KEM-768 + X25519)"
  if [ -z "$expires" ]; then
    warn "Your key never expires. An expiry date is a safety net if you lose the key: gpg --quick-set-expire $MY 2y"
  else
    say "✅ Expires $(date -d "@$expires" +%Y-%m-%d 2>/dev/null || date -r "$expires" +%Y-%m-%d) (you can extend it any time before then)"
  fi
  say "🔑 Your fingerprint: $(pretty_fpr "$MY")"
  award forge
  ;;

insure)
  need_key
  [ -d "$VAULT" ] || die "No vault at $VAULT yet. Create it: mkdir -m 700 \"$VAULT\"   (or set VAULT=... in .env)"
  case "$(cd "$VAULT" && pwd -P)/" in "$(cd "$ROOT" && pwd -P)/"*)
    die "Your vault ($VAULT) is INSIDE this git repo. Backups of secret keys must never live where git could pick them up." ;;
  esac
  perm="$(stat -c %a "$VAULT" 2>/dev/null || stat -f %Lp "$VAULT")"
  [ "$perm" = 700 ] || warn "Vault permissions are $perm. Lock it down: chmod 700 \"$VAULT\""
  rev=""; bak=""
  while IFS= read -r f; do
    pk="$(gpg --list-packets "$f" 2>/dev/null || true)"
    if grep -q 'sigclass 0x20' <<<"$pk" && grep -qi "issuer fpr v4 $MY" <<<"$pk"; then rev="$f"; fi
    if grep -q ':secret key packet:' <<<"$pk" && gpg --with-colons --show-keys "$f" 2>/dev/null | grep -q "^fpr:::::::::$MY:"; then bak="$f"; fi
  done < <(vault_files)
  [ -n "$rev" ] || die "No revocation certificate for your key in $VAULT.
   gpg --output \"$VAULT/revoke-$STUDENT.asc\" --gen-revoke $STUDENT_EMAIL"
  say "✅ Revocation certificate: $rev"
  [ -n "$bak" ] || die "No secret-key backup in $VAULT.
   gpg --armor --output \"$VAULT/secret-$STUDENT.asc\" --export-secret-keys $STUDENT_EMAIL"
  say "✅ Secret key backup:      $bak"
  say "💡 Now copy the vault somewhere that is not this laptop (USB stick, password manager, printed paper)."
  award insure
  ;;

handshake)
  need_key
  pub="$OUT/$STUDENT.pub.asc"
  [ -f "$pub" ] || die "Export your public key first:  gpg --armor --export $STUDENT_EMAIL > out/$STUDENT.pub.asc"
  gpg --with-colons --show-keys "$pub" 2>/dev/null | grep -q "^fpr:::::::::$MY:" ||
    die "out/$STUDENT.pub.asc does not contain your current key ($MY). Export it again."
  grep -q 'PRIVATE KEY' "$pub" && die "😱 out/$STUDENT.pub.asc contains a PRIVATE key! Delete it now and export with --export (not --export-secret-keys)."
  say "✅ Your public key is exported to out/$STUDENT.pub.asc (safe to share with anyone)"
  friends=()
  while read -r f v; do
    [ "$f" = "$MY" ] && continue
    [ "$f" = "${GUILDMASTER_FPR:-x}" ] || [ "$f" = "${IMPOSTOR_FPR:-x}" ] && continue
    case "$v" in f | u) friends+=("$f") ;; esac
  done < <(all_keys)
  [ "${#friends[@]}" -gt 0 ] || die "You haven't vouched for anyone yet. Import your partner's key, compare fingerprints OUT LOUD, then:
   gpg --lsign-key <partner-email>"
  for f in "${friends[@]}"; do
    say "✅ You verified and vouched for: $(gpg --with-colons --list-keys "$f" | awk -F: '/^uid/{print $10; exit}')  [$(pretty_fpr "$f")]"
  done
  award handshake
  ;;

courier)
  need_key
  file="${2:-}"
  [ -n "$file" ] && [ -f "$file" ] || die "Usage: make verify-courier FILE=<the encrypted file your partner sent you>"
  status="$(gpg --status-fd 1 --decrypt --output /dev/null "$file" 2>/dev/null || true)"
  grep -q 'DECRYPTION_OKAY' <<<"$status" || die "Could not decrypt $file. Was it encrypted to YOUR key (gpg -r $STUDENT_EMAIL)?"
  say "✅ Decrypted with your private key"
  # ENC_TO <keyid> <pubkey-algo> <len>: algo 8 = Kyber (ML-KEM), i.e. post-quantum
  if awk '$2=="ENC_TO" && $4==8 {found=1} END {exit !found}' <<<"$status"; then
    say "✅ It was encrypted to your post-quantum (Kyber) subkey"
  else
    die "Decrypted, but it was NOT encrypted with post-quantum Kyber. Is your partner on GnuPG 2.5+, and did they import your CURRENT key (with the ky768 subkey)?"
  fi
  grep -q 'GOODSIG' <<<"$status" || die "Decrypted, but it is not signed. Ask your partner to re-send with --sign (gpg -se -r ...). Unsigned = you can't know who wrote it."
  signer="$(awk '$2=="VALIDSIG"{print $NF}' <<<"$status")"
  [ "$signer" != "$MY" ] || die "That message is signed by YOU. The point is to receive one from your partner 🙂"
  if grep -qE 'TRUST_(FULLY|ULTIMATE)' <<<"$status"; then
    say "✅ Good signature from $(awk '$2=="GOODSIG"{$1=$2=$3=""; sub(/^ +/,""); print}' <<<"$status") — a key you verified"
  else
    die "Good signature, but from a key you never verified ($(pretty_fpr "$signer")).
   Anyone can make a key with your partner's name on it. Compare fingerprints with them, then: gpg --lsign-key $signer"
  fi
  award courier
  ;;

notary)
  need_key
  doc="$OUT/oath.txt"; sig="$OUT/oath.txt.sig"
  [ -f "$doc" ] || die "Write your oath first: out/oath.txt (see Quest 5)"
  [ -f "$sig" ] || die "Sign it:  gpg --detach-sign --output out/oath.txt.sig out/oath.txt"
  status="$(gpg --status-fd 1 --verify "$sig" "$doc" 2>/dev/null || true)"
  grep -q 'BADSIG' <<<"$status" && die "BAD signature: out/oath.txt changed after you signed it. (That's the tamper alarm working!) Re-sign the current version."
  signer="$(awk '$2=="VALIDSIG"{print $NF}' <<<"$status")"
  [ "$signer" = "$MY" ] || die "out/oath.txt.sig is not a valid signature by your key."
  say "✅ out/oath.txt.sig is a good signature by you over out/oath.txt"
  award notary
  ;;

scroll)
  [ "$GUILD_SEALED" = yes ] || die "🚧 The Guildmaster hasn't sealed the scroll yet (guild.conf is still a placeholder). Pester your instructor!"
  gm="$(validity_of "$GUILDMASTER_FPR")"; imp="$(validity_of "$IMPOSTOR_FPR")"
  case "$imp" in f | u) die "🎭 You vouched for the IMPOSTOR's key ($(pretty_fpr "$IMPOSTOR_FPR")). Undo it: gpg --delete-keys $IMPOSTOR_FPR
   Then compare the fingerprints again with the one your instructor announced." ;; esac
  case "$gm" in
    f | u) say "✅ You verified the real Guildmaster's key" ;;
    "") die "Import the Guild keys first: gpg --import scroll/guildmaster-keys.asc" ;;
    *) die "You imported the Guildmaster's key but never verified it. Check its fingerprint, then: gpg --lsign-key <the right fingerprint>" ;;
  esac
  ans="${2:-}"
  if [ -z "$ans" ]; then read -r -p "📜 What is the secret word in the Guildmaster's scroll? " ans; fi
  h="$(printf '%s' "$ans" | norm_answer | sha)"
  if [ "$h" = "$SCROLL_ANSWER_SHA256" ]; then
    say "✅ Correct. The Guildmaster's seal is broken."
    award scroll
    bash "$ROOT/scripts/quest.sh" show
  elif [ "$h" = "$DECOY_ANSWER_SHA256" ]; then
    die "🎭 That word came from the IMPOSTOR's scroll! Look at who signed each scroll, and which signer's fingerprint you actually checked."
  else
    die "That's not it. Decrypt both scrolls and read carefully."
  fi
  ;;

*) die "usage: verify.sh forge|insure|handshake|courier FILE|notary|scroll [ANSWER]" ;;
esac

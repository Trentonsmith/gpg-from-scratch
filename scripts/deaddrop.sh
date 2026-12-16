#!/usr/bin/env bash
# Quest 7: the S3 Dead Drop. A shared bucket that EVERY student can read.
# That's the lesson: with OpenPGP you can keep secrets on storage you don't trust.
#   deaddrop.sh key               upload out/<you>.pub.asc to s3://BUCKET/keys/
#   deaddrop.sh keys              download all public keys to out/s3-keys/
#   deaddrop.sh send FILE NAME    upload an encrypted file to s3://BUCKET/drop/NAME/
#   deaddrop.sh inbox             download s3://BUCKET/drop/<you>/ to out/inbox/
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
require_student
command -v aws >/dev/null 2>&1 || die "The AWS CLI is not installed. Run: make prereqs WITH_AWS=1"
[ -n "${DEADDROP_BUCKET:-}" ] && [[ "$DEADDROP_BUCKET" != replace-with* ]] ||
  die "DEADDROP_BUCKET is not set. Your instructor sends you a file for this; add its lines to your .env."
B="s3://$DEADDROP_BUCKET"

case "${1:-}" in
  key)
    pub="$OUT/$STUDENT.pub.asc"
    [ -f "$pub" ] || die "Export your public key first (Quest 3): gpg --armor --export $STUDENT_EMAIL > out/$STUDENT.pub.asc"
    grep -q 'PRIVATE KEY' "$pub" && die "😱 That file contains a PRIVATE key. Not uploading it."
    aws s3 cp --only-show-errors "$pub" "$B/keys/$STUDENT.pub.asc"
    say "📮 Published your public key to $B/keys/$STUDENT.pub.asc"
    say "💡 Anyone in class could upload a key with your name on it. That's why people still check your fingerprint with YOU."
    ;;
  keys)
    mkdir -p "$OUT/s3-keys"
    aws s3 sync --only-show-errors "$B/keys/" "$OUT/s3-keys/"
    say "📥 Downloaded to out/s3-keys/:"; ls -1 "$OUT/s3-keys"
    say "➡️  Import one: gpg --import out/s3-keys/<name>.pub.asc   then check its fingerprint WITH THAT PERSON before you lsign it."
    ;;
  send)
    file="${2:-}"; to="${3:-}"
    [ -n "$file" ] && [ -f "$file" ] && [ -n "$to" ] || die "Usage: make drop-send FILE=<encrypted file> TO=<guild name>"
    [[ "$to" =~ ^[a-z][a-z0-9]{1,15}$ ]] || die "TO must be a guild name like alice"
    # Refuse anything that is not encrypted to a public key: the whole class can read this bucket!
    gpg --list-packets "$file" 2>/dev/null | grep -q ':pubkey enc packet:' ||
      die "$file is not encrypted to anyone's public key, and the WHOLE CLASS can read this bucket.
   Encrypt it first: gpg --sign --encrypt --armor -r <their-email> -r $STUDENT_EMAIL $file"
    name="$(date +%Y%m%d-%H%M%S)-from-$STUDENT-$(basename "$file")"
    aws s3 cp --only-show-errors "$file" "$B/drop/$to/$name"
    say "📦 Dropped at $B/drop/$to/$name. Tell $to to run: make drop-inbox"
    ;;
  inbox)
    mkdir -p "$OUT/inbox"
    aws s3 sync --only-show-errors "$B/drop/$STUDENT/" "$OUT/inbox/"
    say "📬 Your inbox (out/inbox/):"; ls -1 "$OUT/inbox" 2>/dev/null || true
    say "➡️  Open one: gpg --decrypt out/inbox/<file>     Prove it: make verify-courier FILE=out/inbox/<file>"
    ;;
  *) die "usage: deaddrop.sh key|keys|send FILE NAME|inbox" ;;
esac

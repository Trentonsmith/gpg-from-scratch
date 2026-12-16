#!/usr/bin/env bash
# Creates your .env from .env.sample.   (make setup)
#   make setup                         interactive
#   make setup FROM=~/Downloads/x.env  use a file your instructor sent you (S3 Dead Drop keys)
#   make setup FORCE=1                 start over
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV="$ROOT/.env"; SAMPLE="$ROOT/.env.sample"
FROM=""; FORCE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --from) FROM="${2:?--from needs a file}"; shift ;;
    --force) FORCE=1 ;;
    *) echo "usage: setup-env.sh [--from FILE] [--force]" >&2; exit 2 ;;
  esac; shift
done
die() { printf '❌ %s\n' "$*" >&2; exit 1; }
say() { printf '%s\n' "$*"; }

if command -v git >/dev/null 2>&1 && git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  git -C "$ROOT" ls-files --error-unmatch .env >/dev/null 2>&1 && die ".env is tracked by git! Run: git rm --cached .env"
  git -C "$ROOT" check-ignore -q .env || die ".env is NOT git-ignored. Add '.env' to .gitignore first."
fi

if [ -f "$ENV" ] && [ "$FORCE" = 0 ]; then
  say "ℹ️  .env already exists, leaving it alone (make setup FORCE=1 to start over)."
else
  umask 077
  if [ -n "$FROM" ]; then
    [ -f "$FROM" ] || die "File not found: $FROM"
    cp "$FROM" "$ENV"; say "📄 Copied $FROM → .env"
  elif [ -t 0 ]; then
    say "🛡️  Welcome, recruit. The Cipher Guild needs a few details."
    read -r -p "  Guild name (lowercase, e.g. alice): " student
    read -r -p "  Email for your key: " email
    read -r -p "  Vault folder for backups [~/gpg-vault]: " vault; vault="${vault:-~/gpg-vault}"
    sed -e "s|^export STUDENT=.*|export STUDENT=$student|" \
        -e "s|^export STUDENT_EMAIL=.*|export STUDENT_EMAIL=$email|" \
        -e "s|^export VAULT=.*|export VAULT=$vault|" "$SAMPLE" >"$ENV"
    say "📄 Created .env"
  else
    cp "$SAMPLE" "$ENV"; say "📄 Copied .env.sample → .env. Edit it and fill in your values."
  fi
  chmod 600 "$ENV"
fi

( set +u; . "$ENV"
  p=0
  [[ "${STUDENT:-}" =~ ^[a-z][a-z0-9]{1,15}$ ]] && [ "$STUDENT" != yourname ] || { say "⚠️  STUDENT is not set yet"; p=1; }
  [[ "${STUDENT_EMAIL:-}" == *@*.* ]] && [ "$STUDENT_EMAIL" != you@example.com ] || { say "⚠️  STUDENT_EMAIL is not set yet"; p=1; }
  exit $p ) && say "✅ .env looks good. Next: make check" || say "✏️  Edit .env, then run: make check"

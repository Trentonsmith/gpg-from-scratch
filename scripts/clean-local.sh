#!/usr/bin/env bash
# Forget badges and scratch files in out/. Never touches your keyring or your vault.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
[ -d .quest ] && find .quest -type f -delete && rmdir .quest
[ -d out ] && find out -mindepth 1 ! -name .gitkeep -delete
echo "🧽 Badges and out/ cleared. Your keys and vault are untouched."

#!/usr/bin/env bash
# Create a client-side config override so your edits survive `git pull`.
# Usage: scripts/config-edit.sh <path-under-minecraft/config>
#   e.g. scripts/config-edit.sh aeronautics-client.toml
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel)" || exit 1
REL="${1#config/}"
SRC="$ROOT/minecraft/config/$REL"
DST="$ROOT/minecraft/config-local/$REL"

[ -f "$SRC" ] || { echo "No such config file: minecraft/config/$REL"; exit 1; }

mkdir -p "$(dirname "$DST")"
cp "$SRC" "$DST"
# Apply immediately so the game sees it on next launch, without waiting for update.sh
cp "$DST" "$SRC"
echo "Override created: minecraft/config-local/$REL"
echo "Applied to minecraft/config/ now — active on next launch."
echo "Edit it now — scripts/update.sh re-applies it after every pull."
echo "Reset to pack default:  rm minecraft/config-local/$REL"

if [ -n "${EDITOR:-}" ] && command -v "$EDITOR" >/dev/null 2>&1; then
  "$EDITOR" "$DST"
fi

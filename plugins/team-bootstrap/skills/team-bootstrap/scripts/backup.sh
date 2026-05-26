#!/usr/bin/env bash
# backup.sh — copy a file to <file>.bak.<timestamp>. No-op if target missing.
# Usage: backup.sh <path>

set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: backup.sh <path>" >&2
  exit 2
fi

target="$1"

if [[ ! -e "$target" ]]; then
  exit 0  # nothing to back up
fi

ts="$(date +%Y%m%d-%H%M%S)"
bak="${target}.bak.${ts}"
cp -p "$target" "$bak"
echo "backed up: $target -> $bak"

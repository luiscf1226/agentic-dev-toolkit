#!/usr/bin/env bash
# PostToolUse hook — warns when a file grows beyond 300 lines after an edit.
# Long files are a smell: consider splitting into modules.
# Exit 1 = warning surfaced to Claude. Exit 0 = silent pass.

set -u

if ! command -v jq >/dev/null 2>&1; then
  exit 0  # fail open — jq missing, skip silently
fi

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null)

[[ -z "$FILE_PATH" || ! -f "$FILE_PATH" ]] && exit 0

LINE_COUNT=$(wc -l < "$FILE_PATH" 2>/dev/null || echo 0)
THRESHOLD=${WARN_FILE_SIZE_THRESHOLD:-300}

if [[ "$LINE_COUNT" -gt "$THRESHOLD" ]]; then
  echo "WARN: $FILE_PATH is now $LINE_COUNT lines (threshold: $THRESHOLD)." >&2
  echo "Consider splitting into smaller modules. Run /explain <file> verbose for analysis." >&2
  exit 1
fi

exit 0

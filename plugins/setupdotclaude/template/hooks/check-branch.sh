#!/usr/bin/env bash
# PreToolUse hook — warns before pushing directly to main/master/production.
# Exit 1 = warning (Claude surfaces it). Exit 0 = silent allow.
# To skip: export ALLOW_PUSH_TO_MAIN=1 in your shell.

set -u

if ! command -v jq >/dev/null 2>&1; then
  exit 0  # fail open
fi

INPUT=$(cat)

# Only care about Bash tool calls
TOOL=$(echo "$INPUT" | jq -r '.tool_name // empty' 2>/dev/null)
[[ "$TOOL" != "Bash" ]] && exit 0

COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null)

# Only check git push
case "$COMMAND" in
  *"git push"*) ;;
  *) exit 0 ;;
esac

# Allow if env var set
[[ "${ALLOW_PUSH_TO_MAIN:-0}" == "1" ]] && exit 0

# Get current branch
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")

case "$CURRENT_BRANCH" in
  main|master|production|prod|release)
    echo "WARN: You are about to push directly to '$CURRENT_BRANCH'." >&2
    echo "      Consider creating a branch and opening a PR instead." >&2
    echo "      To override: export ALLOW_PUSH_TO_MAIN=1" >&2
    exit 1
    ;;
esac

exit 0

#!/bin/bash
# PreToolUse hook — blocks destructive shell commands before execution.

if ! command -v jq >/dev/null 2>&1; then exit 0; fi

INPUT=$(cat)
TOOL=$(echo "$INPUT" | jq -r '.tool_name // empty')
CMD=$(echo "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null)

[ -z "$CMD" ] && exit 0

deny() {
  echo "{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"permissionDecision\":\"deny\",\"permissionDecisionReason\":\"$1\"}}"
  exit 2
}

PROTECTED="${CLAUDE_PROTECTED_BRANCHES:-main master}"

# Force-push to protected branches
for branch in $PROTECTED; do
  if echo "$CMD" | grep -qE "git push.*(--force|-f)[^-]" && echo "$CMD" | grep -q "$branch"; then
    deny "Force push to protected branch '$branch' is blocked."
  fi
done

# Bare push when on a protected branch
if echo "$CMD" | grep -qE "^git push\s*$"; then
  CURRENT=$(git branch --show-current 2>/dev/null)
  for branch in $PROTECTED; do
    [ "$CURRENT" = "$branch" ] && deny "Direct push to '$branch' blocked. Use a feature branch."
  done
fi

# Dangerous rm patterns
if echo "$CMD" | grep -qE "rm\s+-rf?\s+(/|~|/usr|/etc|/var|/home|/System)"; then
  deny "Recursive deletion of system/root directories is blocked."
fi

# Redirect to raw devices
if echo "$CMD" | grep -qE ">\s*/dev/(sd[a-z]|hd[a-z]|nvme|disk[0-9]|rdisk[0-9])"; then
  deny "Writing to raw block devices is blocked."
fi

# mkfs / dd on devices
if echo "$CMD" | grep -qE "(mkfs|dd\s+if=.*of=/dev/)"; then
  deny "Low-level disk operations are blocked."
fi

# SQL destructive statements (basic guard)
if echo "$CMD" | grep -qiE "(DROP\s+(TABLE|DATABASE|SCHEMA)|TRUNCATE\s+TABLE|DELETE\s+FROM\s+\w+\s*;)"; then
  deny "Destructive SQL operation blocked. Add a WHERE clause or confirm intent."
fi

# chmod 777
if echo "$CMD" | grep -qE "chmod\s+(777|a\+rwx)"; then
  deny "chmod 777 is blocked. Use more restrictive permissions."
fi

# Piped-download-to-shell patterns
if echo "$CMD" | grep -qE "(curl|wget).*(sh|bash|zsh|python)\s*$" || \
   echo "$CMD" | grep -qE "\|\s*(sh|bash|zsh|python)"; then
  deny "Downloading and piping to a shell is blocked. Download first, inspect, then run."
fi

# npm publish without dry-run
if echo "$CMD" | grep -qE "npm publish" && ! echo "$CMD" | grep -q "\-\-dry-run"; then
  deny "npm publish requires --dry-run first. Confirm the package contents before publishing."
fi

# git reset --hard / clean -f
if echo "$CMD" | grep -qE "git\s+reset\s+--hard"; then
  deny "git reset --hard is blocked. Use --soft or --mixed, or stash changes first."
fi
if echo "$CMD" | grep -qE "git\s+clean\s+-f"; then
  deny "git clean -f is blocked. Use -n (dry-run) first to preview what will be deleted."
fi

exit 0

#!/bin/bash
# PreToolUse hook — warns before writing files that appear to contain secrets.

if ! command -v jq >/dev/null 2>&1; then exit 0; fi

INPUT=$(cat)
CONTENT=$(echo "$INPUT" | jq -r '.tool_input.content // .tool_input.new_string // empty' 2>/dev/null)

[ -z "$CONTENT" ] && exit 0

ask() {
  echo "{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"permissionDecision\":\"ask\",\"permissionDecisionReason\":\"$1\"}}"
  exit 2
}

# Skip env var references — not real secrets
FILTERED=$(echo "$CONTENT" | grep -v 'process\.env\.' | grep -v 'os\.environ' | grep -v '\${' | grep -v 'getenv')

# AWS keys
if echo "$FILTERED" | grep -qE 'AKIA[0-9A-Z]{16}'; then
  ask "Possible AWS access key detected. Confirm this is intentional (test fixture, example, etc.)."
fi

# GitHub tokens
if echo "$FILTERED" | grep -qE '(ghp|gho|ghs|ghr)_[A-Za-z0-9]{36}'; then
  ask "Possible GitHub token detected. Confirm this is not a real credential."
fi

# Generic sk- API keys (OpenAI, Stripe, Anthropic-style)
if echo "$FILTERED" | grep -qE '"sk-[A-Za-z0-9]{20,}"'; then
  ask "Possible API key (sk-...) detected. Confirm this is not a real credential."
fi

# Slack tokens
if echo "$FILTERED" | grep -qE 'xox[baprs]-[0-9A-Za-z\-]{10,}'; then
  ask "Possible Slack token detected. Confirm this is not a real credential."
fi

# Private key blocks
if echo "$FILTERED" | grep -qE '\-\-\-\-\-BEGIN (RSA |EC |DSA |OPENSSH )?PRIVATE KEY\-\-\-\-\-'; then
  ask "Private key block detected. Confirm you intend to write this to a file."
fi

# Database URLs with embedded passwords
if echo "$FILTERED" | grep -qE '(postgres|mysql|mongodb)://[^:]+:[^@]+@'; then
  ask "Database connection string with embedded credentials detected. Use env vars instead."
fi

# Hardcoded password/secret assignments
if echo "$FILTERED" | grep -qiE '(password|secret|token|api_key)\s*=\s*"[^"]{8,}"'; then
  ask "Hardcoded credential assignment detected. Use environment variables or a secrets manager."
fi

exit 0

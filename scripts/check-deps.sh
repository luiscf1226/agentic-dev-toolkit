#!/usr/bin/env bash
# check-deps.sh — verify that all tools required by the toolkit are installed.
# Run before /team-bootstrap if you want a clean preflight report.
# Exit 0 = all good. Exit 1 = something missing.

set -u

PASS=0
FAIL=0

if [[ -t 1 ]]; then
  GREEN=$'\033[32m'; RED=$'\033[31m'; YELLOW=$'\033[33m'; RESET=$'\033[0m'
else
  GREEN=""; RED=""; YELLOW=""; RESET=""
fi

ok()   { printf '  %sok%s    %s\n' "$GREEN" "$RESET" "$*"; PASS=$((PASS+1)); }
fail() { printf '  %sFAIL%s  %s\n' "$RED"   "$RESET" "$*"; FAIL=$((FAIL+1)); }
warn() { printf '  %swarn%s  %s\n' "$YELLOW" "$RESET" "$*"; }

echo "== Required tools =="

# jq — settings.json merge
if command -v jq >/dev/null 2>&1; then
  ok "jq $(jq --version)"
else
  fail "jq not found — install: brew install jq  (macOS) / apt install jq  (Linux)"
fi

# python3 — tomlkit merge
if command -v python3 >/dev/null 2>&1; then
  ok "python3 $(python3 --version)"
else
  fail "python3 not found"
fi

# tomlkit python module
if python3 -c 'import tomlkit; print(tomlkit.__version__)' 2>/dev/null | grep -q .; then
  ok "tomlkit $(python3 -c 'import tomlkit; print(tomlkit.__version__)')"
else
  fail "tomlkit not found — install: pip3 install tomlkit"
fi

echo "== Recommended CLIs =="

# claude
if command -v claude >/dev/null 2>&1; then
  ok "claude $(claude --version 2>&1 | head -1)"
else
  warn "claude not on PATH — install from https://claude.ai/download"
fi

# codex
if command -v codex >/dev/null 2>&1; then
  ok "codex $(codex --version 2>&1 | head -1)"
else
  warn "codex not on PATH — install: npm i -g @openai/codex"
fi

# uvx (for Codex MCP servers)
if command -v uvx >/dev/null 2>&1; then
  ok "uvx (uv tooling present)"
else
  warn "uvx not on PATH — install uv: curl -LsSf https://astral.sh/uv/install.sh | sh"
fi

echo "== Platform =="
case "$(uname -s)" in
  Darwin) ok "macOS $(sw_vers -productVersion 2>/dev/null || echo '')" ;;
  Linux)  ok "Linux ($(uname -r))" ;;
  *)      fail "Unsupported platform: $(uname -s). macOS and Linux only." ;;
esac

echo
echo "Summary: $PASS passed, $FAIL failed"
[[ $FAIL -gt 0 ]] && exit 1 || exit 0

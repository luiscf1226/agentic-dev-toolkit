#!/usr/bin/env bash
# verify.sh — post-install sanity check. Prints a green/red summary.

set -u

REPO_ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
CLAUDE_DIR="$HOME/.claude"
AGENTS_SKILLS_DIR="$HOME/.agents/skills"
CLAUDE_AGENTS_DIR="$HOME/.claude/agents"
CLAUDE_RULES_DIR="$HOME/.claude/rules"
CODEX_DIR="$HOME/.codex"

PASS=0
FAIL=0

if [[ -t 1 ]]; then
  GREEN=$'\033[32m'; RED=$'\033[31m'; YELLOW=$'\033[33m'; RESET=$'\033[0m'
else
  GREEN=""; RED=""; YELLOW=""; RESET=""
fi

ok()   { printf '  %sok%s    %s\n' "$GREEN" "$RESET" "$1"; PASS=$((PASS+1)); }
fail() { printf '  %sFAIL%s  %s\n' "$RED" "$RESET" "$1"; FAIL=$((FAIL+1)); }
warn() { printf '  %swarn%s  %s\n' "$YELLOW" "$RESET" "$1"; }

echo "== Skills (16 expected) =="
for skill_dir in "$REPO_ROOT/skills"/*/; do
  name="$(basename "$skill_dir")"
  src="${skill_dir%/}"
  dst="$AGENTS_SKILLS_DIR/$name"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    ok "skill:$name"
  else
    fail "skill:$name (expected symlink → $src)"
  fi
done

echo "== Agents (5 expected) =="
if [[ -d "$REPO_ROOT/agents" ]]; then
  for agent_file in "$REPO_ROOT/agents"/*.md; do
    [[ "$(basename "$agent_file")" == "README.md" ]] && continue
    name="$(basename "$agent_file")"
    dst="$CLAUDE_AGENTS_DIR/$name"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$agent_file" ]]; then
      ok "agent:$name"
    else
      fail "agent:$name (expected symlink → $agent_file)"
    fi
  done
fi

echo "== Rules (6 expected) =="
if [[ -d "$REPO_ROOT/rules" ]]; then
  for rule_file in "$REPO_ROOT/rules"/*.md; do
    [[ "$(basename "$rule_file")" == "README.md" ]] && continue
    name="$(basename "$rule_file")"
    dst="$CLAUDE_RULES_DIR/$name"
    if [[ -f "$dst" ]]; then
      ok "rule:$name"
    else
      fail "rule:$name (missing at $dst)"
    fi
  done
fi

echo "== Hooks (10 expected) =="
for hook_file in "$REPO_ROOT/hooks"/*.sh; do
  name="$(basename "$hook_file")"
  dst="$CLAUDE_DIR/hooks/$name"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$hook_file" ]]; then
    ok "hook:$name"
  else
    fail "hook:$name"
  fi
done

echo "== settings.json =="
if [[ -f "$CLAUDE_DIR/settings.json" ]]; then
  hook_count=$(jq '[.hooks | to_entries[] | .value[] | .hooks[]] | length' "$CLAUDE_DIR/settings.json" 2>/dev/null || echo 0)
  if [[ "$hook_count" -ge 8 ]]; then
    ok "settings.json contains $hook_count hook entries"
  else
    fail "settings.json has only $hook_count hook entries (expected ≥ 8)"
  fi
else
  fail "settings.json missing"
fi

echo "== Codex config.toml =="
if [[ -f "$CODEX_DIR/config.toml" ]]; then
  mcp_count=$(grep -c '^\[mcp_servers\.' "$CODEX_DIR/config.toml" || echo 0)
  if [[ "$mcp_count" -ge 6 ]]; then
    ok "config.toml has $mcp_count MCP servers (expected ≥ 6)"
  else
    fail "config.toml has only $mcp_count MCP servers"
  fi
else
  fail "codex/config.toml missing"
fi

echo "== CLI tools =="
for tool in claude codex; do
  if command -v "$tool" >/dev/null 2>&1; then
    ver=$("$tool" --version 2>&1 | head -1)
    ok "$tool installed ($ver)"
  else
    warn "$tool not on PATH (optional but recommended)"
  fi
done

echo
echo "Summary: $PASS passed, $FAIL failed"
if [[ $FAIL -gt 0 ]]; then exit 1; fi
echo
echo "Next: open codex/PLUGINS.md and enable the 11 plugins manually."

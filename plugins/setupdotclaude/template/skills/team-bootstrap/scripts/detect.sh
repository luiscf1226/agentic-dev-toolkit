#!/usr/bin/env bash
# detect.sh — read-only inventory of current install state vs. repo contents.
# Output: a plan table on stdout. Exit 0 always (this is read-only).

set -u

# Resolve repo root: skills/team-bootstrap/scripts/detect.sh → repo
REPO_ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"

# Refuse if not in the expected repo
if [[ ! -d "$REPO_ROOT/hooks" || ! -d "$REPO_ROOT/skills" ]]; then
  echo "ERROR: $REPO_ROOT does not look like claude-team-toolkit." >&2
  echo "Expected directories: hooks/, skills/" >&2
  exit 1
fi

# Platform sanity
case "$(uname -s)" in
  Darwin|Linux) ;;
  *) echo "ERROR: unsupported platform $(uname -s). macOS and Linux only." >&2; exit 1 ;;
esac

# iCloud warning
case "$REPO_ROOT" in
  *"Mobile Documents"*)
    echo "WARN: repo is inside iCloud Drive (Mobile Documents). Symlinks may misbehave." >&2
    echo "      Consider moving to ~/Desktop or ~/projects before continuing." >&2
    ;;
esac

CLAUDE_DIR="$HOME/.claude"
AGENTS_SKILLS_DIR="$HOME/.agents/skills"
CLAUDE_AGENTS_DIR="$HOME/.claude/agents"
CLAUDE_RULES_DIR="$HOME/.claude/rules"
CODEX_DIR="$HOME/.codex"

printf '%-40s %-20s %s\n' 'ARTIFACT' 'STATE' 'TARGET'
printf '%-40s %-20s %s\n' '----------------------------------------' '--------------------' '------'

classify_symlink() {
  # $1 = target path, $2 = expected source
  local target="$1" expected="$2"
  if [[ ! -e "$target" && ! -L "$target" ]]; then
    echo "missing"
  elif [[ -L "$target" ]]; then
    local actual; actual="$(readlink "$target")"
    if [[ "$actual" == "$expected" ]]; then
      echo "symlinked-to-us"
    else
      echo "divergent-symlink"
    fi
  else
    echo "divergent-file"
  fi
}

# Skills (16)
for skill_dir in "$REPO_ROOT/skills"/*/; do
  name="$(basename "$skill_dir")"
  state="$(classify_symlink "$AGENTS_SKILLS_DIR/$name" "${skill_dir%/}")"
  printf '%-40s %-20s %s\n' "skill:$name" "$state" "$AGENTS_SKILLS_DIR/$name"
done

# Agents (5)
if [[ -d "$REPO_ROOT/agents" ]]; then
  for agent_file in "$REPO_ROOT/agents"/*.md; do
    [[ "$(basename "$agent_file")" == "README.md" ]] && continue
    name="$(basename "$agent_file")"
    state="$(classify_symlink "$CLAUDE_AGENTS_DIR/$name" "$agent_file")"
    printf '%-40s %-20s %s\n' "agent:$name" "$state" "$CLAUDE_AGENTS_DIR/$name"
  done
fi

# Rules (6)
if [[ -d "$REPO_ROOT/rules" ]]; then
  for rule_file in "$REPO_ROOT/rules"/*.md; do
    [[ "$(basename "$rule_file")" == "README.md" ]] && continue
    name="$(basename "$rule_file")"
    dst="$CLAUDE_RULES_DIR/$name"
    if [[ ! -e "$dst" ]]; then
      state="missing"
    elif diff -q "$rule_file" "$dst" >/dev/null 2>&1; then
      state="identical"
    else
      state="divergent"
    fi
    printf '%-40s %-20s %s\n' "rule:$name" "$state" "$CLAUDE_RULES_DIR/$name"
  done
fi

# Hooks (10)
for hook_file in "$REPO_ROOT/hooks"/*.sh; do
  name="$(basename "$hook_file")"
  state="$(classify_symlink "$CLAUDE_DIR/hooks/$name" "$hook_file")"
  printf '%-40s %-20s %s\n' "hook:$name" "$state" "$CLAUDE_DIR/hooks/$name"
done

# settings.json — never symlinked, only merged
if [[ -f "$CLAUDE_DIR/settings.json" ]]; then
  # Crude check: does it contain all core hook filenames?
  missing=0
  for h in notify block-dangerous-commands scan-secrets protect-files warn-large-files format-on-save auto-test context-recovery session-start; do
    grep -q "$h" "$CLAUDE_DIR/settings.json" || missing=$((missing + 1))
  done
  if [[ $missing -eq 0 ]]; then state="merged-ok"; else state="needs-merge"; fi
else
  state="missing"
fi
printf '%-40s %-20s %s\n' "settings.json" "$state" "$CLAUDE_DIR/settings.json"

# settings.local.json — copy only if missing
if [[ -f "$CLAUDE_DIR/settings.local.json" ]]; then
  state="present-keep"
else
  state="missing-copy-example"
fi
printf '%-40s %-20s %s\n' "settings.local.json" "$state" "$CLAUDE_DIR/settings.local.json"

# Codex config.toml
if [[ -f "$CODEX_DIR/config.toml" ]]; then
  if grep -q 'github-mcp-server' "$CODEX_DIR/config.toml" 2>/dev/null \
     && grep -q 'playwright-mcp' "$CODEX_DIR/config.toml" 2>/dev/null; then
    state="merged-ok"
  else
    state="needs-merge"
  fi
else
  state="missing"
fi
printf '%-40s %-20s %s\n' "codex/config.toml" "$state" "$CODEX_DIR/config.toml"

echo
echo "Tool availability:"
for tool in jq python3 claude codex; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '  %-12s present (%s)\n' "$tool" "$(command -v "$tool")"
  else
    printf '  %-12s MISSING\n' "$tool"
  fi
done

# Python tomlkit
if python3 -c 'import tomlkit' 2>/dev/null; then
  echo "  tomlkit      present"
else
  echo "  tomlkit      MISSING (install: pip3 install tomlkit)"
fi

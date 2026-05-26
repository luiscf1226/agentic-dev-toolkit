#!/usr/bin/env bash
# Sync team-curated agents/ and skills/ into per-plugin directories under plugins/.
# Also bundles the full toolkit template into plugins/setupdotclaude/template/ so
# that plugin can bootstrap .claude/ from scratch in any project.
#
# Only syncs the whitelist below — skips marketplace skills installed via Claude Code.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

shopt -s nullglob

# Team-curated skills to include in plugins/
SKILL_WHITELIST=(
  context-budget
  debug-fix
  explain
  pr-review
  refactor
  setupdotclaude
  ship
  tdd
  team-bootstrap
  test-writer
)

# Team-curated agents to include in plugins/
AGENT_WHITELIST=(
  code-reviewer
  doc-reviewer
  frontend-designer
  performance-reviewer
  security-reviewer
)

echo "==> Syncing agents into plugins/"
for name in "${AGENT_WHITELIST[@]}"; do
  f="agents/${name}.md"
  [ -f "$f" ] || { echo "  SKIP  $name (agents/${name}.md not found)"; continue; }
  mkdir -p "plugins/$name/agents"
  cp "$f" "plugins/$name/agents/$name.md"
  # Write plugin.json if missing
  mkdir -p "plugins/$name/.claude-plugin"
  if [ ! -f "plugins/$name/.claude-plugin/plugin.json" ]; then
    cat > "plugins/$name/.claude-plugin/plugin.json" << EOF
{
  "name": "$name",
  "description": "$(head -5 "$f" | grep '^description:' | sed 's/description: //' | tr -d '"')",
  "author": { "name": "claude-team-toolkit" },
  "license": "MIT"
}
EOF
  fi
  echo "  agent  $name"
done

echo "==> Syncing skills into plugins/"
for name in "${SKILL_WHITELIST[@]}"; do
  d="skills/$name"
  [ -f "${d}/SKILL.md" ] || { echo "  SKIP  $name (skills/${name}/SKILL.md not found)"; continue; }
  mkdir -p "plugins/$name/skills/$name"
  cp "${d}/SKILL.md" "plugins/$name/skills/$name/SKILL.md"
  # Copy any extra scripts/ the skill ships
  [ -d "${d}/scripts" ] && { mkdir -p "plugins/$name/skills/$name/scripts"; cp -r "${d}/scripts/." "plugins/$name/skills/$name/scripts/"; }
  # Write plugin.json if missing
  mkdir -p "plugins/$name/.claude-plugin"
  if [ ! -f "plugins/$name/.claude-plugin/plugin.json" ]; then
    desc=$(grep '^description:' "${d}/SKILL.md" | head -1 | sed 's/description: //' | tr -d '"' | cut -c1-100)
    cat > "plugins/$name/.claude-plugin/plugin.json" << EOF
{
  "name": "$name",
  "description": "$desc",
  "author": { "name": "claude-team-toolkit" },
  "license": "MIT"
}
EOF
  fi
  echo "  skill  $name"
done

echo "==> Building setupdotclaude/template/ bundle"
TEMPLATE="plugins/setupdotclaude/template"
rm -rf "$TEMPLATE"
mkdir -p "$TEMPLATE"

cp settings.json                   "$TEMPLATE/"
[ -f settings.local.json.example ] && cp settings.local.json.example "$TEMPLATE/"
cp CLAUDE.md                       "$TEMPLATE/"
cp CLAUDE.local.md.example         "$TEMPLATE/"
cp -r rules                        "$TEMPLATE/"
cp -r agents                       "$TEMPLATE/"
cp -r hooks                        "$TEMPLATE/"

# Only include team-curated skills in the template
mkdir -p "$TEMPLATE/skills"
for name in "${SKILL_WHITELIST[@]}"; do
  [ -d "skills/$name" ] && cp -r "skills/$name" "$TEMPLATE/skills/"
done

echo "  bundled setupdotclaude/template"
echo
echo "Done. Commit the updated plugins/ directory."

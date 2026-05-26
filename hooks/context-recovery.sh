#!/bin/bash
# SessionStart hook (compact matcher) — re-injects critical rules after context compaction.

find_project_root() {
  local dir="$PWD"
  while [ "$dir" != "/" ]; do
    if [ -f "$dir/package.json" ] || [ -f "$dir/pyproject.toml" ] || [ -f "$dir/Cargo.toml" ] || [ -f "$dir/go.mod" ] || [ -d "$dir/.git" ]; then
      echo "$dir"; return
    fi
    dir=$(dirname "$dir")
  done
  echo "$PWD"
}

ROOT=$(find_project_root)
CONTEXT=""

BRANCH=$(git branch --show-current 2>/dev/null)
[ -n "$BRANCH" ] && CONTEXT="Branch: $BRANCH"

LAST_COMMIT=$(git log --oneline -1 2>/dev/null)
[ -n "$LAST_COMMIT" ] && CONTEXT="$CONTEXT | Last commit: $LAST_COMMIT"

CHANGES=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
[ "$CHANGES" -gt 0 ] 2>/dev/null && CONTEXT="$CONTEXT | $CHANGES uncommitted file(s)"

cat <<'RULES'
=== CONTEXT RECOVERED AFTER COMPACTION ===

CRITICAL PROJECT RULES:

TESTING
- Run the specific test file after changes, not the full suite.
- Tests must verify behavior, not implementation details.
- Prefer real implementations over mocks. Only mock at system boundaries.

CODE QUALITY
- Don't add features beyond what was asked.
- No dead code or commented-out blocks.
- Functions do one thing.

WORKFLOW
- Run typecheck after making code changes.
- Fix root causes, not symptoms.
- Don't modify generated files (*.gen.ts, *.generated.*).

SECURITY
- Never commit secrets, tokens, or credentials.
- Validate all user input at system boundaries.
- Parameterized queries only — no string interpolation in SQL.

GIT
- Don't push directly to main/master.
- No force pushes. Create feature branches.

RULES

[ -n "$CONTEXT" ] && echo "" && echo "Current state: $CONTEXT"

if [ -f "$ROOT/CLAUDE.md" ]; then
  echo ""
  echo "=== CLAUDE.md (re-injected) ==="
  cat "$ROOT/CLAUDE.md"
fi

echo ""
echo "=== END CONTEXT RECOVERY ==="
exit 0

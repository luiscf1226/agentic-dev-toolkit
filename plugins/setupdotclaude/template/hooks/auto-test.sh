#!/bin/bash
# PostToolUse hook — runs the matching test file after Claude edits a source file.
# Silent on success; only emits output when tests fail (zero passing-test tokens).

if ! command -v jq >/dev/null 2>&1; then exit 0; fi

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

[ -z "$FILE_PATH" ] || [ ! -f "$FILE_PATH" ] && exit 0

BASENAME=$(basename "$FILE_PATH")
EXT="${BASENAME##*.}"
NAME="${BASENAME%.*}"
DIR=$(dirname "$FILE_PATH")

# Skip if this file IS a test file
case "$BASENAME" in
  *.test.*|*.spec.*|*_test.*|*_spec.*|test_*|spec_*) exit 0 ;;
esac

# Skip non-code files
case "$EXT" in
  json|yaml|yml|toml|ini|cfg|env|md|txt|css|scss|less|svg|png|jpg|ico|html) exit 0 ;;
esac

# Skip non-testable dirs
case "$FILE_PATH" in
  */.claude/*|*/public/*|*/static/*|*/assets/*|*/__mocks__/*) exit 0 ;;
esac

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

find_test_file() {
  local stem="$1" ext="$2"
  local patterns=("${stem}.test.${ext}" "${stem}.spec.${ext}" "${stem}_test.${ext}" "test_${stem}.${ext}")

  for p in "${patterns[@]}"; do
    [ -f "${DIR}/${p}" ] && { echo "${DIR}/${p}"; return; }
    [ -f "${DIR}/__tests__/${p}" ] && { echo "${DIR}/__tests__/${p}"; return; }
    local rel="${DIR#$ROOT/}"
    for t in tests test __tests__ spec; do
      local trel
      trel=$(echo "$rel" | sed "s|^src/|${t}/|;s|^lib/|${t}/|")
      [ -f "${ROOT}/${trel}/${p}" ] && { echo "${ROOT}/${trel}/${p}"; return; }
    done
    local found
    found=$(find "$ROOT" -maxdepth 5 -name "$p" -not -path "*/node_modules/*" -not -path "*/.git/*" -print -quit 2>/dev/null)
    [ -n "$found" ] && { echo "$found"; return; }
  done
}

TEST_FILE=$(find_test_file "$NAME" "$EXT")
[ -z "$TEST_FILE" ] && exit 0

REL="${TEST_FILE#$ROOT/}"
OUTPUT=""; EXIT=0

case "$EXT" in
  js|jsx|ts|tsx|mjs|cjs)
    if [ -f "$ROOT/node_modules/.bin/vitest" ]; then
      OUTPUT=$(cd "$ROOT" && npx vitest run "$REL" 2>&1); EXIT=$?
    elif [ -f "$ROOT/node_modules/.bin/jest" ]; then
      OUTPUT=$(cd "$ROOT" && npx jest "$REL" 2>&1); EXIT=$?
    elif [ -f "$ROOT/node_modules/.bin/mocha" ]; then
      OUTPUT=$(cd "$ROOT" && npx mocha "$REL" 2>&1); EXIT=$?
    fi
    ;;
  py)
    if command -v pytest >/dev/null 2>&1; then
      OUTPUT=$(cd "$ROOT" && pytest "$REL" 2>&1); EXIT=$?
    fi
    ;;
  go)
    OUTPUT=$(cd "$DIR" && go test ./... 2>&1); EXIT=$?
    ;;
  rs)
    OUTPUT=$(cd "$ROOT" && cargo test 2>&1); EXIT=$?
    ;;
  *)
    exit 0 ;;
esac

if [ "$EXIT" -ne 0 ]; then
  echo "auto-test: failures in $REL"
  echo "$OUTPUT"
fi

exit 0

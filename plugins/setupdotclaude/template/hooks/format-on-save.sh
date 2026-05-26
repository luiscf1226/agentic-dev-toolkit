#!/bin/bash
# PostToolUse hook — auto-formats files after Claude edits them.
# Silent on success; zero token overhead.

if ! command -v jq >/dev/null 2>&1; then exit 0; fi

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null)

[ -z "$FILE_PATH" ] || [ ! -f "$FILE_PATH" ] && exit 0

BASENAME=$(basename "$FILE_PATH")
EXT="${BASENAME##*.}"

find_project_root() {
  local dir
  dir=$(dirname "$FILE_PATH")
  while [ "$dir" != "/" ]; do
    if [ -f "$dir/package.json" ] || [ -f "$dir/pyproject.toml" ] || [ -f "$dir/Cargo.toml" ] || [ -f "$dir/go.mod" ] || [ -d "$dir/.git" ]; then
      echo "$dir"; return
    fi
    dir=$(dirname "$dir")
  done
  echo "$PWD"
}

ROOT=$(find_project_root)

case "$EXT" in
  js|jsx|ts|tsx|mjs|cjs|json|css|scss|graphql)
    # Biome first (fastest)
    if [ -f "$ROOT/node_modules/.bin/biome" ] && [ -f "$ROOT/biome.json" ]; then
      "$ROOT/node_modules/.bin/biome" format --write "$FILE_PATH" >/dev/null 2>&1
    # Prettier
    elif [ -f "$ROOT/node_modules/.bin/prettier" ] && \
         ([ -f "$ROOT/.prettierrc" ] || [ -f "$ROOT/.prettierrc.js" ] || [ -f "$ROOT/prettier.config.js" ] || \
          [ -f "$ROOT/.prettierrc.json" ] || [ -f "$ROOT/.prettierrc.yaml" ]); then
      "$ROOT/node_modules/.bin/prettier" --write "$FILE_PATH" >/dev/null 2>&1
    fi
    ;;
  py)
    if command -v ruff >/dev/null 2>&1 && [ -f "$ROOT/pyproject.toml" ]; then
      ruff format "$FILE_PATH" >/dev/null 2>&1
    elif command -v black >/dev/null 2>&1; then
      black "$FILE_PATH" >/dev/null 2>&1
      command -v isort >/dev/null 2>&1 && isort "$FILE_PATH" >/dev/null 2>&1
    fi
    ;;
  rs)
    command -v rustfmt >/dev/null 2>&1 && rustfmt "$FILE_PATH" >/dev/null 2>&1
    ;;
  go)
    command -v gofmt >/dev/null 2>&1 && gofmt -w "$FILE_PATH" >/dev/null 2>&1
    ;;
esac

exit 0

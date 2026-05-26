#!/usr/bin/env bash
# install.sh — idempotent installer. Symlinks skills + hooks + agents; copies
# rules; jq-merges settings.json; tomlkit-merges Codex config.toml.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if [[ ! -d "$REPO_ROOT/hooks" || ! -d "$REPO_ROOT/skills" ]]; then
  echo "ERROR: $REPO_ROOT does not look like claude-team-toolkit." >&2
  exit 1
fi

case "$(uname -s)" in
  Darwin|Linux) ;;
  *) echo "ERROR: unsupported platform $(uname -s). macOS and Linux only." >&2; exit 1 ;;
esac

CLAUDE_DIR="$HOME/.claude"
AGENTS_SKILLS_DIR="$HOME/.agents/skills"
CLAUDE_AGENTS_DIR="$HOME/.claude/agents"
CLAUDE_RULES_DIR="$HOME/.claude/rules"
CODEX_DIR="$HOME/.codex"

mkdir -p "$CLAUDE_DIR/hooks" "$AGENTS_SKILLS_DIR" "$CLAUDE_AGENTS_DIR" "$CLAUDE_RULES_DIR" "$CODEX_DIR"

need_tool() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "ERROR: required tool '$1' not found." >&2
    echo "       Install: $2" >&2
    exit 1
  fi
}

need_tool jq "brew install jq  (macOS) or apt install jq (Linux)"
need_tool python3 "macOS: ships with system; Linux: apt install python3"
if ! python3 -c 'import tomlkit' 2>/dev/null; then
  echo "ERROR: python tomlkit missing. Install: pip3 install tomlkit" >&2
  exit 1
fi

backup() { bash "$SCRIPT_DIR/backup.sh" "$1"; }

# ---------- 1. Symlink 16 skills ----------
echo "==> Skills"
for skill_dir in "$REPO_ROOT/skills"/*/; do
  name="$(basename "$skill_dir")"
  src="${skill_dir%/}"
  dst="$AGENTS_SKILLS_DIR/$name"

  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "  ok   $name (already symlinked)"
    continue
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    backup "$dst" || true
    rm -rf "$dst"
  fi
  ln -s "$src" "$dst"
  echo "  link $name -> $src"
done

# ---------- 2. Symlink hooks ----------
echo "==> Hooks"
for hook_file in "$REPO_ROOT/hooks"/*.sh; do
  name="$(basename "$hook_file")"
  src="$hook_file"
  dst="$CLAUDE_DIR/hooks/$name"

  chmod +x "$src"

  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "  ok   $name (already symlinked)"
    continue
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    backup "$dst" || true
    rm -f "$dst"
  fi
  ln -s "$src" "$dst"
  echo "  link $name -> $src"
done

# ---------- 3. Symlink agents ----------
echo "==> Agents"
if [[ -d "$REPO_ROOT/agents" ]]; then
  for agent_file in "$REPO_ROOT/agents"/*.md; do
    [[ "$(basename "$agent_file")" == "README.md" ]] && continue
    name="$(basename "$agent_file")"
    src="$agent_file"
    dst="$CLAUDE_AGENTS_DIR/$name"

    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
      echo "  ok   $name (already symlinked)"
      continue
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
      backup "$dst" || true
      rm -f "$dst"
    fi
    ln -s "$src" "$dst"
    echo "  link $name -> $src"
  done
else
  echo "  skip (no agents/ dir)"
fi

# ---------- 4. Copy rules ----------
echo "==> Rules"
if [[ -d "$REPO_ROOT/rules" ]]; then
  for rule_file in "$REPO_ROOT/rules"/*.md; do
    [[ "$(basename "$rule_file")" == "README.md" ]] && continue
    name="$(basename "$rule_file")"
    src="$rule_file"
    dst="$CLAUDE_RULES_DIR/$name"

    if [[ -f "$dst" ]] && diff -q "$src" "$dst" >/dev/null 2>&1; then
      echo "  ok   $name (identical)"
      continue
    fi
    if [[ -e "$dst" ]]; then
      backup "$dst" || true
    fi
    cp "$src" "$dst"
    echo "  copy $name"
  done
else
  echo "  skip (no rules/ dir)"
fi

# ---------- 5. Merge settings.json ----------
echo "==> claude/settings.json"
SRC_SETTINGS="$(mktemp)"
trap 'rm -f "$SRC_SETTINGS"' EXIT
sed "s|__HOME__|$HOME|g" "$REPO_ROOT/settings.json" > "$SRC_SETTINGS"

if [[ ! -f "$CLAUDE_DIR/settings.json" ]]; then
  cp "$SRC_SETTINGS" "$CLAUDE_DIR/settings.json"
  echo "  created $CLAUDE_DIR/settings.json"
else
  # Deep-merge: teammate's values win on conflict for scalar keys; arrays are
  # merged by concatenation then deduplicated by command string.
  merged="$(mktemp)"
  # Use jq's recursive merge (* operator); arrays are replaced not concatenated,
  # so we handle hooks specially: union by .command.
  jq -s '
    def merge_hook_arrays(a; b):
      ((a // []) + (b // []))
      | group_by(.matcher)
      | map({
          matcher: .[0].matcher,
          hooks: (map(.hooks) | add | unique_by(.command))
        });

    .[0] as $repo
    | .[1] as $user
    | $repo * $user
    | .hooks = (
        ($repo.hooks // {}) as $rh
        | ($user.hooks // {}) as $uh
        | reduce ((($rh | keys) + ($uh | keys)) | unique[]) as $k
            ({}; .[$k] = merge_hook_arrays($rh[$k]; $uh[$k]))
      )
  ' "$SRC_SETTINGS" "$CLAUDE_DIR/settings.json" > "$merged"

  if diff -q "$merged" "$CLAUDE_DIR/settings.json" >/dev/null 2>&1; then
    echo "  ok   settings.json already current"
  else
    backup "$CLAUDE_DIR/settings.json"
    mv "$merged" "$CLAUDE_DIR/settings.json"
    echo "  merged settings.json"
  fi
  rm -f "$merged"
fi

# ---------- 6. settings.local.json — copy only if missing ----------
if [[ ! -f "$CLAUDE_DIR/settings.local.json" ]]; then
  # Strip the _comment key when copying.
  jq 'del(._comment)' "$REPO_ROOT/settings.local.json.example" > "$CLAUDE_DIR/settings.local.json"
  echo "==> claude/settings.local.json created (from example)"
else
  echo "==> claude/settings.local.json already exists — leaving untouched"
fi

# ---------- 7. Merge Codex config.toml ----------
echo "==> codex/config.toml"
SRC_CODEX="$(mktemp)"
sed "s|__HOME__|$HOME|g" "$REPO_ROOT/codex/config.toml" > "$SRC_CODEX"

if [[ ! -f "$CODEX_DIR/config.toml" ]]; then
  cp "$SRC_CODEX" "$CODEX_DIR/config.toml"
  echo "  created $CODEX_DIR/config.toml"
else
  # tomlkit deep-merge: repo values win on scalar conflicts, except [projects.*]
  # which is user-owned and preserved as-is.
  merged_codex="$(mktemp)"
  python3 - "$SRC_CODEX" "$CODEX_DIR/config.toml" "$merged_codex" <<'PY'
import sys
import tomlkit

src_path, dst_path, out_path = sys.argv[1], sys.argv[2], sys.argv[3]

with open(src_path) as f:
    src = tomlkit.parse(f.read())
with open(dst_path) as f:
    dst = tomlkit.parse(f.read())

def merge(a, b, path=()):
    """Merge b into a (a wins by default)... wait, we want repo (src) to win
    on shared scalars except for [projects.*] which is user-owned."""
    for k, v in b.items():
        if isinstance(v, dict) and k in a and isinstance(a[k], dict):
            merge(a[k], v, path + (k,))
        elif k not in a:
            a[k] = v
        # else: a (= src/repo) already has it — repo wins

# Start from src (repo wins), then layer in user's [projects.*] and anything
# else the repo doesn't define.
result = src
merge(result, dst)

# But [projects.*] is user-owned — re-overlay from dst unconditionally.
if "projects" in dst:
    result["projects"] = dst["projects"]

with open(out_path, "w") as f:
    f.write(tomlkit.dumps(result))
PY

  if diff -q "$merged_codex" "$CODEX_DIR/config.toml" >/dev/null 2>&1; then
    echo "  ok   config.toml already current"
  else
    backup "$CODEX_DIR/config.toml"
    mv "$merged_codex" "$CODEX_DIR/config.toml"
    echo "  merged config.toml"
  fi
  rm -f "$merged_codex"
fi

rm -f "$SRC_SETTINGS" "$SRC_CODEX"
trap - EXIT

echo
echo "Install complete. Run scripts/verify.sh next."
echo "MANUAL: enable the 11 Codex plugins listed in codex/PLUGINS.md."

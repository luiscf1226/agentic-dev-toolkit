#!/usr/bin/env bash
# inventory.sh — emit JSON describing key files at the project root.
# Usage: inventory.sh [project_root]    (default: $PWD)

set -u

ROOT="${1:-$PWD}"
cd "$ROOT" || { echo '{"error":"cannot cd to root"}' ; exit 1; }

# Helpers ---------------------------------------------------------------
exists_files() {
  # echo every file in args that exists, NULL-terminated for jq -R
  for f in "$@"; do [[ -e "$f" ]] && printf '%s\n' "$f"; done
}

# Find files matching a pattern, ignoring noise dirs
find_paths() {
  # $1 = base dir, $2 = -name pattern, $3 = max depth (default 4)
  local base="$1" pattern="$2" depth="${3:-4}"
  [[ ! -d "$base" ]] && return 0
  find "$base" -maxdepth "$depth" \
    \( -name node_modules -o -name dist -o -name build -o -name .next \
       -o -name target -o -name __pycache__ -o -name .venv -o -name vendor \
       -o -name .git -o -name .terraform \) -prune \
    -o -type f -name "$pattern" -print 2>/dev/null
}

# Top-level dirs (skipping noise)
top_dirs=()
for d in */; do
  d="${d%/}"
  case "$d" in
    node_modules|dist|build|.next|target|__pycache__|.venv|vendor|.git|.terraform) continue ;;
  esac
  top_dirs+=("$d")
done

# JSON-encode an array of strings via jq -R . | jq -s .
json_array() {
  if [[ $# -eq 0 ]]; then echo "[]"; return; fi
  printf '%s\n' "$@" | jq -R . | jq -s .
}

# Collect lists ---------------------------------------------------------
manifests=$(exists_files \
  package.json pyproject.toml requirements.txt Pipfile setup.py setup.cfg \
  Cargo.toml go.mod Gemfile pom.xml build.gradle build.gradle.kts \
  composer.json)

readmes=$(exists_files README.md README.rst README.txt readme.md)

env_files=$(exists_files .env.example .env.sample .env.template)

dockerfiles=$(exists_files Dockerfile dockerfile docker-compose.yml docker-compose.yaml compose.yml compose.yaml)

deploy=$(exists_files vercel.json fly.toml netlify.toml render.yaml \
  app.yaml Procfile serverless.yml wrangler.toml)

ci_files=$(find_paths .github/workflows '*.y*ml' 3 2>/dev/null)
ci_files+="
$(find_paths .gitlab '*.yml' 2)"
ci_files+="
$(exists_files .circleci/config.yml azure-pipelines.yml)"
ci_files=$(echo "$ci_files" | grep -v '^$' | sort -u)

# Migration / schema files
migrations=$(find_paths migrations '*' 3 2>/dev/null)
migrations+="
$(find_paths db/migrate '*.rb' 3 2>/dev/null)"
migrations+="
$(find_paths alembic/versions '*.py' 3 2>/dev/null)"
migrations+="
$(find_paths prisma '*.prisma' 2 2>/dev/null)"
migrations+="
$(exists_files schema.sql db/schema.sql prisma/schema.prisma)"
migrations=$(echo "$migrations" | grep -v '^$' | sort -u)

# Route hints (just file paths; agent reads them)
routes=$(find_paths routes '*' 3 2>/dev/null)
routes+="
$(find_paths pages/api '*' 4 2>/dev/null)"
routes+="
$(find_paths app/api '*' 4 2>/dev/null)"
routes+="
$(find_paths src/routes '*' 4 2>/dev/null)"
routes+="
$(exists_files config/routes.rb urls.py)"
routes=$(echo "$routes" | grep -v '^$' | sort -u)

# Emit JSON
jq -n \
  --argjson manifests   "$(json_array $manifests)" \
  --argjson readmes     "$(json_array $readmes)" \
  --argjson envs        "$(json_array $env_files)" \
  --argjson dockerfiles "$(json_array $dockerfiles)" \
  --argjson deploy      "$(json_array $deploy)" \
  --argjson ci          "$(json_array $ci_files)" \
  --argjson migrations  "$(json_array $migrations)" \
  --argjson routes      "$(json_array $routes)" \
  --argjson top_dirs    "$(json_array "${top_dirs[@]:-}")" \
  --arg     root        "$ROOT" \
  '{
    project_root: $root,
    manifests: $manifests,
    readmes: $readmes,
    env_files: $envs,
    dockerfiles: $dockerfiles,
    deploy_configs: $deploy,
    ci_files: $ci,
    migrations: $migrations,
    routes: $routes,
    top_level_dirs: $top_dirs
  }'

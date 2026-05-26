#!/usr/bin/env bash
# detect-stack.sh — print space-separated stack tags found in the current
# project root. Tags: node, python, rust, go, ruby, java, php, dotnet.
# Empty output = unrecognized.

set -u

ROOT="${1:-$PWD}"
tags=()

[[ -f "$ROOT/package.json"          ]] && tags+=("node")
[[ -f "$ROOT/pyproject.toml"        ]] && tags+=("python")
[[ -f "$ROOT/requirements.txt"      ]] && tags+=("python")
[[ -f "$ROOT/Pipfile"               ]] && tags+=("python")
[[ -f "$ROOT/setup.py"              ]] && tags+=("python")
[[ -f "$ROOT/Cargo.toml"            ]] && tags+=("rust")
[[ -f "$ROOT/go.mod"                ]] && tags+=("go")
[[ -f "$ROOT/Gemfile"               ]] && tags+=("ruby")
[[ -f "$ROOT/pom.xml"               ]] && tags+=("java")
[[ -f "$ROOT/build.gradle"          ]] && tags+=("java")
[[ -f "$ROOT/build.gradle.kts"      ]] && tags+=("java")
[[ -f "$ROOT/composer.json"         ]] && tags+=("php")
ls "$ROOT"/*.csproj 2>/dev/null | grep -q . && tags+=("dotnet")

# Dedup while preserving order
seen=()
for t in "${tags[@]:-}"; do
  hit=0
  for s in "${seen[@]:-}"; do [[ "$s" == "$t" ]] && hit=1 && break; done
  [[ $hit -eq 0 ]] && seen+=("$t")
done

echo "${seen[*]:-}"

---
name: team-bootstrap
description: Install the team's Claude Code + Codex configuration into the current user's ~/.claude/ and ~/.codex/. Use this skill when a teammate has just cloned the claude-team-toolkit repo and needs the shared hooks, skills, and settings applied to their machine. Symlinks 16 skills + 8 hooks, jq-merges settings.json, tomlkit-merges Codex config.toml, prints a manual checklist for the 11 Codex plugins that must be enabled in the UI. Idempotent — safe to re-run after upstream updates. Triggers on phrases like "set up the team toolkit", "install team skills", "bootstrap claude code", "run team bootstrap", or "/team-bootstrap".
---

# /team-bootstrap

This skill installs the team's shared Claude Code + Codex configuration onto the current user's machine.

## When to use

- Teammate just cloned `claude-team-toolkit` and is running Claude Code from the repo root.
- After `git pull` brings new skills/hooks/settings — re-run to sync.
- After a teammate reports "the hooks aren't running" or "I don't see the team skills."

## When NOT to use

- The current working directory is not a clone of `claude-team-toolkit`. Refuse — explain what the repo looks like.
- The user wants to uninstall — point them at `scripts/uninstall.sh` (not yet implemented) or manual cleanup of symlinks.

## Workflow

Run these scripts in order. **Show the user output between each step and confirm before destructive actions.**

### 1. Pre-flight detection

```bash
bash skills/team-bootstrap/scripts/detect.sh
```

This prints a plan table classifying each artifact as `missing | identical | divergent | symlinked-to-us`. It is read-only.

If `detect.sh` reports nothing to install, tell the user the setup is already current and exit early.

### 2. Confirmation gate

Show the plan table to the user. Ask: *"Proceed with install? Divergent files will be backed up to `<file>.bak.<timestamp>` before any change."* Wait for an explicit yes.

### 3. Install

```bash
bash skills/team-bootstrap/scripts/install.sh
```

This script:
- Symlinks `~/.agents/skills/<name>` → `<repo>/skills/<name>` for all 16 skills.
- Symlinks `~/.claude/hooks/<name>.sh` → `<repo>/claude/hooks/<name>.sh`.
- jq-merges `<repo>/claude/settings.json` (with `__HOME__` substituted) into `~/.claude/settings.json`. Teammate's values win on conflict.
- Copies `<repo>/claude/settings.local.example.json` → `~/.claude/settings.local.json` only if target missing.
- Merges `<repo>/codex/config.toml` into `~/.codex/config.toml` via Python+tomlkit (preserves comments and user `[projects.*]` entries). Falls back to copy-with-backup if `tomlkit` unavailable.

If any step errors, **stop** and surface the failure to the user — do not attempt to "fix" by retrying.

### 4. Verify

```bash
bash skills/team-bootstrap/scripts/verify.sh
```

This emits a green/red summary per artifact. Read the output back to the user.

### 5. Manual follow-ups

Open `codex/PLUGINS.md` for the user (with `Read`). The 11 Codex plugins must be toggled on in the Codex UI manually — they cannot be auto-installed. Encourage the user to do this before closing the session.

## Idempotency

Re-running this skill on an already-installed setup is a no-op:
- Symlinks pointing at the right target are kept.
- `jq` merge produces identical settings.json — no backup written.
- `tomlkit` merge produces identical config.toml — no backup written.

## Edge cases

- **iCloud path**: if `$PWD` contains `Mobile Documents/`, warn — symlinks misbehave under iCloud sync. Suggest moving the repo to `~/Desktop/` or `~/projects/`.
- **Skill name collision**: if `~/.agents/skills/team-bootstrap` exists and points elsewhere, refuse and ask the user to remove or rename it.
- **Missing `jq` or `python3`**: install.sh prints install commands (`brew install jq` / `pip3 install tomlkit`) and exits non-zero.
- **Windows**: out of scope. Detect `uname` and refuse cleanly.

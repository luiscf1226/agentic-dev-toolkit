# Troubleshooting

## `/team-bootstrap` says "tool 'jq' not found"

Install jq:

```bash
brew install jq                # macOS
sudo apt install jq            # Debian/Ubuntu
```

Then re-run.

## `/team-bootstrap` says "python tomlkit missing"

```bash
pip3 install tomlkit
```

If you use `pyenv` or a venv, install it where `python3 -c 'import tomlkit'` works from your default shell.

## Hooks aren't firing

Check the symlinks are in place:

```bash
ls -la ~/.claude/hooks/
```

Each `.sh` should be a symlink pointing into the toolkit repo. If they're regular files, the merge didn't take — re-run `/team-bootstrap`.

Check `~/.claude/settings.json` contains all 8 hook entries:

```bash
jq '.hooks | to_entries[] | {event: .key, count: (.value | length)}' ~/.claude/settings.json
```

You should see entries for Notification, PreToolUse, PostToolUse, SessionStart.

Make sure the hook script paths in `settings.json` are absolute (`/Users/you/.claude/hooks/...` — not `~`). The `__HOME__` substitution should have happened during install. If you see literal `__HOME__` in the file, re-run `/team-bootstrap`.

## Symlinks are broken after moving the repo

Symlinks point to absolute paths. Moving the toolkit repo breaks them all.

Fix: re-run `/team-bootstrap` from the new location. It recreates the symlinks at the new path and backs up nothing (the old symlinks are already broken).

## "Refused to install — current dir does not look like claude-team-toolkit"

You're running `/team-bootstrap` from somewhere other than the repo root. `cd` into the cloned repo first.

## Codex doesn't see the new MCP servers

```bash
grep '^\[mcp_servers\.' ~/.codex/config.toml | wc -l
```

Should be 6. If lower, re-run `/team-bootstrap`. If exactly 6, restart Codex — it reads `config.toml` at process start.

## Codex doesn't see the new plugins

This is expected — the toolkit only sets the config flag. You have to enable each plugin in the Codex UI (`/plugins`). See `codex/PLUGINS.md`.

## A skill I added shows up in the repo but not in Claude

```bash
ls -la ~/.agents/skills/<your-skill>
```

Should be a symlink into the repo. If missing, re-run `/team-bootstrap`. If `ls` shows the symlink but `/find-skills` doesn't show it, check the `SKILL.md` frontmatter — `name:` and `description:` are required.

## "Disk full" after backups accumulate

Backups land as `<original>.bak.<timestamp>`. Clean them periodically:

```bash
find ~/.claude ~/.codex -name '*.bak.*' -mtime +30 -delete
```

## iCloud Drive symlink weirdness

If `$PWD` for the repo includes `Mobile Documents/`, you're under iCloud Drive. Symlinks under iCloud can vanish when the file is offloaded. Move the repo to `~/Desktop` or `~/projects` and re-bootstrap.

## Native Windows

Not supported. Use WSL.

## Asking for help

If none of the above fits, capture the failing output and the result of:

```bash
bash skills/team-bootstrap/scripts/detect.sh
```

…and drop it in the team chat. The detect output is read-only and tells the team what state your machine is in.

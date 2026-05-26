# claude-team-toolkit

Shared Claude Code + Codex configuration for the team. One `git clone` + one slash command and you're set up with the same hooks, skills, and settings as everyone else.

## What's inside

- **16 skills** (in `skills/`) — 14 carried over from the personal setup, plus two new ones:
  - **`/team-bootstrap`** — installs everything in this repo into `~/.claude/` and `~/.codex/` (symlinks skills + hooks, jq-merges settings, tomlkit-merges Codex config).
  - **`/project-wiki`** — generates an 11-page `wiki/` knowledge base for any project so future agents can ground themselves in seconds. Implements the LLM Wiki pattern.
- **8 hooks** (`claude/hooks/`) — secret scanning, dangerous-command blocking, auto-format, auto-test, session start, context recovery, notifications, file protection.
- **Claude Code settings** — `claude/settings.json` wires the 8 hooks; `claude/settings.local.example.json` documents the permissions allowlist.
- **Codex config** — `codex/config.toml` ships 6 MCP servers (Chrome DevTools, GitHub, Playwright, mcp-chrome, sequential-thinking, claude-context); `codex/PLUGINS.md` is the 11-plugin manual checklist.
- **`AGENTS.md`** — agent-facing notes for both Claude Code and Codex.

## Quickstart

```bash
# 1. clone
git clone <repo-url> ~/Desktop/claude-team-toolkit
cd ~/Desktop/claude-team-toolkit

# 2. install
claude
> /team-bootstrap
# Skill shows a plan, asks to confirm, then symlinks + merges everything.
# Backups of any divergent files land next to the originals as <file>.bak.<timestamp>.

# 3. manual: enable Codex plugins
# Open Codex, then for each entry in codex/PLUGINS.md toggle it on.

# 4. (optional) document a project
cd ~/some-other-project
claude
> /project-wiki
# Generates wiki/ with 11 markdown pages, every claim linked to source.
```

## Requirements

- macOS or Linux. Native Windows is not supported (WSL works).
- `jq`, `python3`, and Python `tomlkit` (`pip3 install tomlkit`).
- `claude` and `codex` CLIs on `PATH` (the toolkit itself doesn't install them).
- `uvx` (from [uv](https://github.com/astral-sh/uv)) for the Codex MCP servers.

## Layout

```
claude-team-toolkit/
├── claude/                # mirrors ~/.claude/
│   ├── settings.json
│   ├── settings.local.example.json
│   └── hooks/             # 8 lifecycle hooks
├── codex/                 # mirrors ~/.codex/
│   ├── config.toml
│   ├── AGENTS.md
│   └── PLUGINS.md
├── skills/                # 16 skills (14 existing + 2 new)
│   ├── team-bootstrap/    # the installer skill
│   └── project-wiki/      # the LLM Wiki generator
└── docs/                  # extended reference
```

## What gets installed where

| Repo path | Installed as | Strategy |
|-----------|--------------|----------|
| `skills/*` | `~/.agents/skills/<name>` | symlink (so `git pull` propagates instantly) |
| `claude/hooks/*.sh` | `~/.claude/hooks/<name>.sh` | symlink |
| `claude/settings.json` | `~/.claude/settings.json` | `jq` deep-merge; teammate values win on conflict |
| `claude/settings.local.example.json` | `~/.claude/settings.local.json` | copy only if missing |
| `codex/config.toml` | `~/.codex/config.toml` | `tomlkit` deep-merge; preserves user `[projects.*]` |
| Codex plugins | UI toggles | **manual** — see `codex/PLUGINS.md` |

## Re-running

`/team-bootstrap` is idempotent. After `git pull` brings new skills/hooks/settings, just run it again — it diffs and only writes what changed.

## See also

- [ONBOARDING.md](ONBOARDING.md) — full walkthrough for new teammates.
- [docs/hooks-reference.md](docs/hooks-reference.md) — what each of the 8 hooks does and how to opt out.
- [docs/codex-plugins.md](docs/codex-plugins.md) — plugin-by-plugin setup with links.
- [docs/troubleshooting.md](docs/troubleshooting.md) — common install failures.
# agentic-dev-toolkit

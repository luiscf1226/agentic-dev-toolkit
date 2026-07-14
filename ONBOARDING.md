# Onboarding — claude-team-toolkit

Read this once when you join the team. Should take 10 minutes.

## What this repo is for

A single source of truth for the team's Claude Code + Codex configuration. Without it, everyone hand-rolls their own hooks, skills, and settings — and we drift apart. With it, we share the same guardrails (secret scanning, dangerous-command blocking), the same skills (`/security-review`, `/frontend-design`, etc.), and the same model defaults.

It's also where the two team-authored skills live:

- **`/team-bootstrap`** — installs this repo into your `~/.claude/` and `~/.codex/`.
- **`/project-wiki`** — generates a self-maintaining knowledge wiki for any project.

## Prerequisites

Install these before running the bootstrap:

```bash
# macOS via Homebrew
brew install jq uv
pip3 install tomlkit

# Linux (Debian/Ubuntu)
sudo apt install jq python3-pip
pip3 install tomlkit
curl -LsSf https://astral.sh/uv/install.sh | sh
```

Also have the CLIs:

```bash
# Claude Code
curl -fsSL https://claude.ai/install.sh | sh
# Codex
npm i -g @openai/codex
```

## Step 1 — Clone

```bash
git clone <repo-url> ~/Desktop/claude-team-toolkit
cd ~/Desktop/claude-team-toolkit
```

Don't put it inside iCloud Drive (`~/Documents` on default macOS). Symlinks misbehave there.

## Step 2 — Bootstrap

```bash
claude
> /team-bootstrap
```

The skill will:

1. Inventory your current `~/.claude/` and `~/.codex/`, print a plan table.
2. Ask you to confirm before writing.
3. Symlink all skills under `skills/` to `~/.agents/skills/`.
4. Symlink hooks under `hooks/` to `~/.claude/hooks/`.
5. Deep-merge `claude/settings.json` into your `~/.claude/settings.json`. Your existing values win on conflict; a backup lands at `~/.claude/settings.json.bak.<timestamp>`.
6. Copy `claude/settings.local.example.json` → `~/.claude/settings.local.json` (only if missing).
7. Deep-merge `codex/config.toml` into `~/.codex/config.toml` (your `[projects.*]` entries preserved).
8. Run verify and report green/red per artifact.

If anything fails, the skill stops and shows the error — it does **not** silently retry.

## Step 3 — Enable Codex plugins (manual)

Codex plugins are bound to your OpenAI account, not to a config file. After bootstrap:

1. Open Codex.
2. Run `/plugins` (or Settings → Plugins).
3. Enable each plugin from `codex/PLUGINS.md` (11 total).
4. Sign in to anything that requests it (GitHub, Gmail).

## Step 4 — Set MCP secrets

The 6 Codex MCP servers run via `uvx`. Some need credentials:

```bash
# Add to ~/.zshrc or ~/.bashrc
export GITHUB_PERSONAL_ACCESS_TOKEN="ghp_..."   # for github-mcp-server
```

Token at <https://github.com/settings/tokens> (repo + read:org scopes are enough).

## Step 5 — Verify

```bash
> /find-skills
```

You should see the toolkit skills listed, including `team-bootstrap`, `project-wiki`, and the newer team skills (`improve-ui-ux`, `security-audit`, `create-test-plan-demo`, `create-video`, `add-logger-watchdog`).

Trigger a hook to confirm it's wired:

```bash
> Write a small file to /tmp/hook-test.txt that says hello.
```

You should see the `scan-secrets.sh` PreToolUse hook fire (silently if clean), and `format-on-save.sh` PostToolUse hook fire after.

## Day-to-day

- After `git pull` on this repo brings updates, re-run `/team-bootstrap`. It's idempotent.
- Adding a new skill: drop it under `skills/`, commit, push, teammates re-bootstrap.
- Adding a new hook: place script under `claude/hooks/`, add an entry to `claude/settings.json` using the `__HOME__` placeholder for paths.
- Personal additions go in `~/.claude/settings.local.json` (gitignored — never committed here).

## Generating a wiki for another project

```bash
cd ~/some-other-project
claude
> /project-wiki
```

Produces `wiki/index.md` + 10 other pages. Every claim links back to source files. Re-run anytime to update — your human edits outside `<!-- AGENT-MANAGED -->` markers are preserved.

## Trouble?

See [docs/troubleshooting.md](docs/troubleshooting.md).

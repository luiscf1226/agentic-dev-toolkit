# AGENTS.md

Top-level guidance for any agent (Claude Code, Codex, OpenCode) working inside this repo.

## What this repo is

A shareable bundle of Claude Code + Codex configuration for a team. It contains:
- `claude/` — settings + hooks that get merged/symlinked into `~/.claude/`.
- `codex/` — settings that get merged into `~/.codex/`.
- `skills/` — 16 skills (14 carried-over + 2 team-authored). All symlinked into `~/.agents/skills/`.
- `docs/` — extended reference.

## Rules for agents editing this repo

1. **No user-specific paths in committed files.** Use the `__HOME__` placeholder; `/team-bootstrap` substitutes it during install.
2. **Hooks must be portable.** Bash, POSIX-friendly. Detect platform with `uname -s`; refuse cleanly on unsupported.
3. **Skills are self-contained.** Don't reach into another skill's directory at runtime.
4. **Settings.json paths use `__HOME__/.claude/hooks/<name>.sh`.** Not `~`, not absolute.
5. **Codex `config.toml` paths use `__HOME__/.codex/...`.** Same substitution.
6. **Never commit a real secret.** Tokens go in shell env. `.env.example` is fine for documentation.
7. **`settings.local.example.json` is the only `*.local.json` in the repo.** Real `*.local.json` files are gitignored.

## Adding new artifacts

### A new skill
1. `mkdir skills/<name>/`
2. Write `skills/<name>/SKILL.md` with name + description frontmatter.
3. Add helper scripts under `skills/<name>/scripts/` and `chmod +x` them.
4. Commit + push. Teammates re-run `/team-bootstrap`.

### A new hook
1. Write the script into `claude/hooks/<name>.sh`. `chmod +x`.
2. Add an entry to `claude/settings.json` using `__HOME__/.claude/hooks/<name>.sh` as the command.
3. Document it in `docs/hooks-reference.md`.
4. Commit + push.

### A new MCP server
1. Add a `[mcp_servers.<name>]` block to `codex/config.toml`.
2. Note any required env vars in `codex/PLUGINS.md` under "MCP server secrets."

## On the `/project-wiki` skill

When working in this repo, you might be tempted to run `/project-wiki` to document the toolkit itself. It will work, but the toolkit has no manifest / migrations / API — the wiki it produces will be sparse. Prefer maintaining `README.md` + `ONBOARDING.md` + `docs/` by hand for this repo.

Use `/project-wiki` on **application** repos where stack detection has something to chew on.

# agentic-dev-toolkit

> Formerly `claude-team-toolkit`. Shared Claude Code + Codex configuration for the team — skills, agents, rules, hooks, and settings in one repo. One `git clone` + `/team-bootstrap` and you're fully set up.

## What's inside

### Skills (22)

| Skill | What it does |
|-------|-------------|
| `/team-bootstrap` | Installs this repo into `~/.claude/` + `~/.codex/` — symlinks skills/agents/hooks, merges settings |
| `/project-wiki` | Generates an 11-page `wiki/` knowledge base for any project (LLM Wiki pattern) |
| `/debug-fix` | Find and fix a bug; add `--fast` for emergency hotfix mode with a branch + PR |
| `/explain` | One-sentence + mental model; add `verbose` for ASCII diagram and modification guide |
| `/pr-review` | Parallel specialist review (code, security, perf, docs agents) → unified report |
| `/refactor` | Safe refactoring gated by tests; step-by-step with green-at-every-step discipline |
| `/tdd` | Red → Green → Refactor loop; strict test-first |
| `/test-writer` | Write comprehensive tests for changed code; maps all code paths |
| `/ai-image-generation` | 50+ AI image models (FLUX, Gemini, Grok) |
| `/audit-website` | SEO/security/perf audit via squirrelscan (230+ rules) |
| `/firecrawl` | Web search, scrape, and interact |
| `/frontend-design` | Production-grade UI code, polished aesthetics |
| `/github-actions-docs` | GitHub Actions workflow guidance |
| `/grill-me` | Stress-test a plan with relentless questions |
| `/next-best-practices` | Next.js optimization patterns |
| `/security-review` | Security checklist for auth, APIs, secrets |
| `/self-improving-agent` | Multi-memory agentic learning system |
| `/supabase-postgres-best-practices` | Postgres query/schema optimization |
| `/ui-ux-pro-max` | 50+ styles, 161 palettes, 99 UX guidelines |
| `/vercel-react-best-practices` | React/Next.js performance patterns |
| `/caveman` | Ultra-compressed communication mode |
| `/find-skills` | Skill discovery and installation helper |

### Agents (5)

Spawned in parallel by `/pr-review` or by the main agent via `Task`. Installed to `~/.claude/agents/`.

| Agent | Purpose |
|-------|---------|
| `code-reviewer` | Correctness, logic, naming, complexity |
| `security-reviewer` | OWASP Top 10, injection, auth/authz |
| `performance-reviewer` | N+1s, memory leaks, bundle size |
| `doc-reviewer` | Accuracy of docs vs. actual code |
| `frontend-designer` | Production UI, design tokens, accessibility |

### Hooks (10)

Installed as symlinks in `~/.claude/hooks/`.

| Hook | Event | What it does |
|------|-------|-------------|
| `notify.sh` | Notification | macOS toast when Claude needs attention |
| `block-dangerous-commands.sh` | PreToolUse/Bash | Blocks `rm -rf /`, `mkfs`, `dd` |
| `check-branch.sh` | PreToolUse/Bash | Warns before pushing to main/master |
| `scan-secrets.sh` | PreToolUse/Write\|Edit | Warns if content looks like a secret |
| `protect-files.sh` | PreToolUse/Write\|Edit | Blocks writes to build dirs + binaries |
| `format-on-save.sh` | PostToolUse/Edit\|Write | Auto-formats with prettier/black/gofmt |
| `auto-test.sh` | PostToolUse/Edit\|Write | Runs matching test file after every edit |
| `warn-file-size.sh` | PostToolUse/Edit\|Write | Warns when file grows > 300 lines |
| `session-start.sh` | SessionStart | Injects git context at session start |
| `context-recovery.sh` | SessionStart/compact | Re-injects rules after compaction |

### Rules (6)

Always-on or path-scoped constraints. Installed to `~/.claude/rules/`.

| Rule | Scope | Purpose |
|------|-------|---------|
| `code-quality.md` | Always | Naming, function size, no premature abstractions |
| `testing.md` | Always | Test philosophy, one assertion per test |
| `error-handling.md` | `src/api/**`, `**/routes/**` | Error types, HTTP status codes |
| `security.md` | `src/api/**`, `**/auth/**` | OWASP, input validation, auth |
| `database.md` | `**/migrations/**` | Safe migration patterns |
| `frontend.md` | `**/*.tsx`, `**/components/**` | Tokens, a11y, performance |

### Settings & config

- **`claude/settings.json`** — wires all 10 hooks with `__HOME__` placeholders (substituted at install)
- **`claude/settings.local.example.json`** — permissions allowlist template
- **`codex/config.toml`** — 6 MCP servers + 11 plugin flags
- **`codex/PLUGINS.md`** — manual checklist for enabling Codex plugins in the UI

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
agentic-dev-toolkit/
├── CLAUDE.md                    # project CLAUDE.md template (copy to your project)
├── CLAUDE.local.md.example      # local override template (gitignored after copy)
├── CONTRIBUTING.md              # how to add skills, agents, hooks, rules
├── settings.json                # Claude Code hooks config (__HOME__ placeholders)
├── settings.local.json.example  # permissions allowlist template
│
├── agents/                      # 5 sub-agents → ~/.claude/agents/
├── hooks/                       # 10 lifecycle hooks → ~/.claude/hooks/
├── rules/                       # 6 rules → ~/.claude/rules/
├── skills/                      # 22 skills → ~/.agents/skills/
│   ├── team-bootstrap/          # installer skill
│   └── project-wiki/            # LLM Wiki generator
│
├── codex/                       # Codex-specific (config.toml, PLUGINS.md)
├── scripts/                     # repo maintenance scripts
│   ├── check-deps.sh            # preflight dependency check
│   └── sync-dotclaude.sh        # bundle agents/skills into plugins/
└── docs/                        # hooks-reference, codex-plugins, troubleshooting
```

## What gets installed where

| Repo path | Installed as | Strategy |
|-----------|--------------|----------|
| `skills/*` | `~/.agents/skills/<name>` | symlink (git pull propagates instantly) |
| `agents/*.md` | `~/.claude/agents/<name>.md` | symlink |
| `claude/hooks/*.sh` | `~/.claude/hooks/<name>.sh` | symlink |
| `rules/*.md` | `~/.claude/rules/<name>.md` | copy (rules are static) |
| `claude/settings.json` | `~/.claude/settings.json` | `jq` deep-merge; teammate values win on conflict |
| `claude/settings.local.example.json` | `~/.claude/settings.local.json` | copy only if missing |
| `codex/config.toml` | `~/.codex/config.toml` | `tomlkit` deep-merge; preserves user `[projects.*]` |
| Codex plugins | UI toggles | **manual** — see `codex/PLUGINS.md` |

## Re-running

`/team-bootstrap` is idempotent. After `git pull` brings new skills/hooks/settings, just run it again — it diffs and only writes what changed.

## See also

- [ONBOARDING.md](ONBOARDING.md) — full walkthrough for new teammates.
- [CONTRIBUTING.md](CONTRIBUTING.md) — how to add your own skills, agents, hooks, and rules.
- [docs/hooks-reference.md](docs/hooks-reference.md) — what each of the 10 hooks does and how to opt out.
- [docs/codex-plugins.md](docs/codex-plugins.md) — plugin-by-plugin setup with links.
- [docs/troubleshooting.md](docs/troubleshooting.md) — common install failures.

# agentic-dev-toolkit

Shared Claude Code configuration for the team — skills, agents, rules, hooks, and settings in one repo. Clone it once, run `/team-bootstrap`, and every teammate gets identical tooling instantly.

---

## Setup

**Prerequisites:** macOS or Linux (WSL works on Windows). `jq`, `python3`, and `pip3 install tomlkit` must be installed.

```bash
# 1. Clone the repo
git clone git@github.com:luiscf1226/agentic-dev-toolkit.git ~/Desktop/agentic-dev-toolkit
cd ~/Desktop/agentic-dev-toolkit

# 2. Check that all dependencies are present
bash scripts/check-deps.sh

# 3. Open Claude Code from inside the repo and run the installer skill
claude
> /team-bootstrap
```

The `/team-bootstrap` skill will:
1. Show you a plan table of what will be installed and where
2. Ask you to confirm before touching anything
3. Symlink skills, agents, and hooks into `~/.claude/` + `~/.agents/`
4. Deep-merge `settings.json` into `~/.claude/settings.json` (your existing values are preserved)
5. Run a verification pass and print a green/red summary

**Re-running is safe.** `/team-bootstrap` is fully idempotent — after `git pull` run it again to pick up new skills or hooks.

> **New teammate?** Read [ONBOARDING.md](ONBOARDING.md) for the full walkthrough including Codex plugin setup.

---

## What's inside

### Skills (31)

Installed to `~/.agents/skills/`. Invoke with `/skill-name` in any Claude Code session.

| Skill | What it does |
|-------|-------------|
| `/team-bootstrap` | Installs this toolkit globally — symlinks, merges settings, verifies |
| `/setupdotclaude` | Bootstraps `.claude/` in any project, then tunes it to the project's stack |
| `/ship` | Commit → push → PR with confirmation at every step; blocks secrets and force-push |
| `/context-budget` | Reports per-turn token cost of your `.claude/` config; flags files over budget |
| `/debug-fix` | Find and fix a bug; add `--fast` for emergency hotfix mode |
| `/explain` | One-sentence + mental model; add `verbose` for diagram and modification guide |
| `/pr-review` | Parallel specialist review (code, security, perf, docs) → unified report |
| `/refactor` | Safe refactoring gated by tests; step-by-step with green-at-every-step discipline |
| `/tdd` | Red → Green → Refactor loop; strict test-first |
| `/test-writer` | Write comprehensive tests for changed code; maps all code paths |
| `/project-wiki` | Generates an 11-page `wiki/` knowledge base for any project |
| `/wiki-manager` | Maintain and evolve an existing project wiki (inventory, lint, compile) |
| `/improve-ui-ux` | Audit and improve UI/UX with modern patterns, examples, and responsiveness |
| `/security-audit` | Adversarial audit of APIs, DB, JWT/roles; try-to-break attack scenarios |
| `/create-test-plan-demo` | Step-by-step demo test plan as Markdown |
| `/create-video` | Record a Playwright demo video with fake cursor + click ripple |
| `/add-logger-watchdog` | Structured logger (info/security/error/warning) + superadmin watchdog |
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

Installed to `~/.claude/agents/`. Spawned in parallel by `/pr-review` or by the main agent via `Task`.

| Agent | Purpose |
|-------|---------|
| `code-reviewer` | Correctness, logic, naming, complexity |
| `security-reviewer` | OWASP Top 10, injection, auth/authz |
| `performance-reviewer` | N+1s, memory leaks, bundle size |
| `doc-reviewer` | Accuracy of docs vs. actual code |
| `frontend-designer` | Production UI, design tokens, accessibility |

### Hooks (11)

Installed as symlinks to `~/.claude/hooks/`. Run automatically at Claude Code lifecycle events.

| Hook | Event | What it does |
|------|-------|-------------|
| `protect-files.sh` | PreToolUse/Write\|Edit | Blocks edits to `.env`, keys, lock files, generated code; self-protects hooks |
| `warn-large-files.sh` | PreToolUse/Write\|Edit | Blocks writes to `node_modules/`, `dist/`, binary files |
| `scan-secrets.sh` | PreToolUse/Write\|Edit | Warns if content looks like a secret before writing |
| `block-dangerous-commands.sh` | PreToolUse/Bash | Blocks `rm -rf /`, force-push to main, DROP TABLE without WHERE, chmod 777 |
| `check-branch.sh` | PreToolUse/Bash | Warns before destructive git ops on protected branches |
| `format-on-save.sh` | PostToolUse/Edit\|Write | Auto-formats with Prettier, Black, Ruff, gofmt, rustfmt |
| `auto-test.sh` | PostToolUse/Edit\|Write | Runs matching test file after every source edit |
| `warn-file-size.sh` | PostToolUse/Edit\|Write | Warns when a file grows beyond 300 lines |
| `session-start.sh` | SessionStart | Injects current branch + dirty status into every session |
| `context-recovery.sh` | SessionStart/compact | Re-injects context after Claude compacts the conversation |
| `notify.sh` | Notification | macOS/Linux system notification when Claude needs attention |

### Rules (6)

Installed to `~/.claude/rules/`. Always-on or path-scoped constraints that load automatically.

| Rule | Scope | Purpose |
|------|-------|---------|
| `code-quality.md` | Always | Naming, function size, no premature abstractions |
| `testing.md` | Always | Test philosophy, one assertion per test |
| `error-handling.md` | `src/api/**`, `**/routes/**` | Error types, HTTP status codes |
| `security.md` | `src/api/**`, `**/auth/**` | OWASP, input validation, auth |
| `database.md` | `**/migrations/**` | Safe migration patterns |
| `frontend.md` | `**/*.tsx`, `**/components/**` | Tokens, a11y, performance |

---

## What gets installed where

| Repo path | Installed to | Strategy |
|-----------|--------------|----------|
| `skills/*` | `~/.agents/skills/<name>` | symlink — `git pull` propagates instantly |
| `agents/*.md` | `~/.claude/agents/<name>.md` | symlink |
| `hooks/*.sh` | `~/.claude/hooks/<name>.sh` | symlink |
| `rules/*.md` | `~/.claude/rules/<name>.md` | copy (rules are static) |
| `settings.json` | `~/.claude/settings.json` | `jq` deep-merge; your values win on conflict |
| `settings.local.json.example` | `~/.claude/settings.local.json` | copy only if missing |
| `codex/config.toml` | `~/.codex/config.toml` | `tomlkit` deep-merge; preserves your `[projects.*]` |

---

## Layout

```
agentic-dev-toolkit/
├── CLAUDE.md                     # project CLAUDE.md template (copy to your project)
├── CLAUDE.local.md.example       # personal overrides template (gitignored after copy)
├── settings.json                 # hooks config (__HOME__ substituted at install)
├── settings.local.json.example   # personal permissions allowlist template
│
├── agents/                       # 5 sub-agents
├── hooks/                        # 11 lifecycle hooks
│   └── tests/                    # fixtures + run-all.sh (CI: hook-tests.yml)
├── plugins/                      # self-contained plugin bundles for marketplace
├── rules/                        # 6 always-on / path-scoped rules
├── skills/                       # 31 slash-command skills
│   ├── team-bootstrap/           # global installer
│   └── setupdotclaude/           # per-project .claude/ bootstrapper
│
├── codex/                        # Codex MCP config + plugin checklist
├── docs/                         # hooks-reference, troubleshooting
└── scripts/
    ├── check-deps.sh             # preflight dependency check
    └── sync-plugins.sh           # regenerate plugins/ from agents/ + skills/
```

---

## See also

- [ONBOARDING.md](ONBOARDING.md) — full walkthrough for new teammates
- [CONTRIBUTING.md](CONTRIBUTING.md) — how to add skills, agents, hooks, and rules
- [docs/hooks-reference.md](docs/hooks-reference.md) — what each hook does and how to opt out
- [docs/troubleshooting.md](docs/troubleshooting.md) — common install failures and fixes

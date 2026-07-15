# Changelog

Track config drift over time. Bump the date when you push changes that teammates need to pick up via re-running `/team-bootstrap`.

## [Unreleased]

### Added — wiki-manager skill

- **`/wiki-manager`** — LLM-compiled knowledge base manager: ingest, compile, lint, audit, inventory, and maintain an existing `wiki/`.

### Added — 11 official Claude Code plugins

- Bundled Anthropic marketplace plugins under `plugins/`: `claude-md-management`, `code-review`, `code-simplifier`, `context7`, `frontend-design`, `github`, `pr-review-toolkit`, `security-guidance`, `semgrep`, `skill-creator`, `chrome-devtools-mcp`.

### Added — 5 team skills (UI, security, demos, logging)

- **`/improve-ui-ux`** — audit and improve UI/UX with modern patterns, concrete examples, and responsiveness fixes.
- **`/security-audit`** — adversarial audit of APIs, database access, JWT/roles, plus try-to-break scenarios (distinct from `/security-review`).
- **`/create-test-plan-demo`** — write a step-by-step demo/QA test plan as Markdown under `docs/test-plans/`.
- **`/create-video`** — record a Playwright demo video with a visible fake cursor + click ripple/highlight (`scripts/demo-cursor.ts`, `scripts/scaffold-demo.sh`). Demo specs must use `demoClick` / `demoFill` instead of bare `.click()`.
- **`/add-logger-watchdog`** — structured logger (`info` / `security` / `error` / `warning`) plus superadmin watchdog; includes `scripts/scaffold-logger-shape.sh`.

### Added — v0.2 (skills, agents, rules, CONTRIBUTING)

- **6 new skills**: `debug-fix` (--fast hotfix mode), `explain` (verbose diagram mode), `pr-review` (parallel specialist agents), `refactor` (test-gated, step-by-step), `tdd` (red/green/refactor loop), `test-writer` (all code paths).
- **5 sub-agents** in `agents/`: `code-reviewer`, `doc-reviewer`, `performance-reviewer`, `security-reviewer`, `frontend-designer`. Installed to `~/.claude/agents/` by `/team-bootstrap`. Used by `/pr-review` in parallel.
- **6 rules** in `rules/`: `code-quality` (always-on), `testing` (always-on), `error-handling`, `security`, `database`, `frontend` (path-scoped). Installed to `~/.claude/rules/`.
- **2 new hooks**: `warn-file-size.sh` (PostToolUse — warns when file > 300 lines), `check-branch.sh` (PreToolUse on Bash — warns before pushing to main/master).
- **CONTRIBUTING.md** — full contributor guide: how to add skills, agents, hooks, and rules; PR checklist.
- `/team-bootstrap` updated to install agents + rules alongside skills + hooks.
- `claude/settings.json` updated to wire the 2 new hooks.

### Added — v0.1 (initial release)

- Initial release.
- 14 skills carried over from personal setup: ai-image-generation, audit-website, caveman, find-skills, firecrawl, frontend-design, github-actions-docs, grill-me, next-best-practices, security-review, self-improving-agent, supabase-postgres-best-practices, ui-ux-pro-max, vercel-react-best-practices.
- 2 new skills: `team-bootstrap` (installer), `project-wiki` (LLM Wiki generator).
- 8 hooks: notify, block-dangerous-commands, scan-secrets, protect-files, format-on-save, auto-test, context-recovery, session-start.
- Claude Code `settings.json` wiring the 8 hooks.
- Codex `config.toml` with 6 MCP servers + 11 plugin flags.
- Codex `PLUGINS.md` manual install checklist.
- Top-level `AGENTS.md` and `codex/AGENTS.md`.
- README, ONBOARDING, docs/.
- 14 skills carried over from personal setup: ai-image-generation, audit-website, caveman, find-skills, firecrawl, frontend-design, github-actions-docs, grill-me, next-best-practices, security-review, self-improving-agent, supabase-postgres-best-practices, ui-ux-pro-max, vercel-react-best-practices.
- 2 new skills: `team-bootstrap` (installer), `project-wiki` (LLM Wiki generator).
- 8 hooks: notify, block-dangerous-commands, scan-secrets, protect-files, format-on-save, auto-test, context-recovery, session-start.
- Claude Code `settings.json` wiring the 8 hooks.
- Codex `config.toml` with 6 MCP servers + 11 plugin flags.
- Codex `PLUGINS.md` manual install checklist.
- Top-level `AGENTS.md` and `codex/AGENTS.md`.
- README, ONBOARDING, docs/.

# Changelog

Track config drift over time. Bump the date when you push changes that teammates need to pick up via re-running `/team-bootstrap`.

## [Unreleased]

### Added
- Initial release.
- 14 skills carried over from personal setup: ai-image-generation, audit-website, caveman, find-skills, firecrawl, frontend-design, github-actions-docs, grill-me, next-best-practices, security-review, self-improving-agent, supabase-postgres-best-practices, ui-ux-pro-max, vercel-react-best-practices.
- 2 new skills: `team-bootstrap` (installer), `project-wiki` (LLM Wiki generator).
- 8 hooks: notify, block-dangerous-commands, scan-secrets, protect-files, format-on-save, auto-test, context-recovery, session-start.
- Claude Code `settings.json` wiring the 8 hooks.
- Codex `config.toml` with 6 MCP servers + 11 plugin flags.
- Codex `PLUGINS.md` manual install checklist.
- Top-level `AGENTS.md` and `codex/AGENTS.md`.
- README, ONBOARDING, docs/.

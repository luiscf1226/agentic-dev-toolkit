# AGENTS.md — Codex equivalent of CLAUDE.md

This file is read by Codex (and other AGENTS.md-aware agents like OpenCode) when working inside a project. The shared team config in `codex/config.toml` enables 6 MCP servers and 11 plugins; this file documents the conventions agents should follow.

## When working in this repo

- **The toolkit is shareable.** Don't write user-specific paths into any committed file. Use `__HOME__` as a placeholder; the `/team-bootstrap` skill substitutes it at install time.
- **Don't commit secrets.** `.env.example` files are fine; real tokens go in shell env only.
- **Hooks live in `claude/hooks/`.** These run in every teammate's Claude Code session — they must be portable (bash, POSIX-friendly, no hardcoded paths beyond `$HOME`).
- **Skills are copied, not symlinked.** Each skill under `skills/` is self-contained.

## When using `/project-wiki` on another project

- Generate the `wiki/` at the project root.
- Every claim cites a source file with a relative path: `(see [src/foo.ts](../src/foo.ts))`.
- `log.md` is append-only.
- `glossary.md` is merge-add only.
- `wiki/AGENTS.md` and `wiki/CLAUDE.md` are write-once — never overwrite.
- Use `<!-- AGENT-MANAGED:start -->` / `<!-- AGENT-MANAGED:end -->` markers to delimit regions agents own. Outside markers = human-edited, leave alone.

## MCP server usage

- **github-mcp-server** — for GitHub API ops. Needs `GITHUB_PERSONAL_ACCESS_TOKEN`.
- **chrome-devtools-mcp / playwright-mcp / mcp-chrome** — browser automation. Prefer Playwright for E2E, Chrome DevTools for live inspection.
- **claude-context** — semantic code search across the current repo. Use before grep when the query is conceptual ("auth flow") rather than literal.
- **mcp-server-sequentialthinking** — extended chain-of-thought. Reserve for genuinely hard planning, not routine tasks.

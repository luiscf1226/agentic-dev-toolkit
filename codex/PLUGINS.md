# Codex Plugins — manual install checklist

Codex plugins are bound to your OpenAI account. The `/team-bootstrap` skill sets the local `enabled = true` flag in `~/.codex/config.toml`, but you still need to enable each plugin once in the Codex UI so it appears in your account.

After running `/team-bootstrap`, open Codex and enable these 11 plugins:

## Curated (sign-in required)

- [ ] **github** — GitHub issues, PRs, repos. Source: `openai-curated`.
- [ ] **gmail** — read/draft email. Source: `openai-curated`.
- [ ] **superpowers** — long-task autopilot. Source: `openai-curated`.
- [ ] **build-web-apps** — scaffolds full web apps. Source: `openai-curated`.
- [ ] **expo** — React Native via Expo. Source: `openai-curated`.

## Primary runtime (default)

- [ ] **documents** — Word/PDF read & write. Source: `openai-primary-runtime`.
- [ ] **spreadsheets** — Excel/CSV. Source: `openai-primary-runtime`.
- [ ] **presentations** — PowerPoint/Keynote. Source: `openai-primary-runtime`.

## Bundled (ship with Codex)

- [ ] **computer-use** — desktop control. Source: `openai-bundled`.
- [ ] **browser** — built-in browser. Source: `openai-bundled`.
- [ ] **chrome** — Chrome control. Source: `openai-bundled`.

## How to enable

1. Open Codex.
2. Run `/plugins` (or open Settings → Plugins).
3. Toggle each plugin from the list above to **enabled**.
4. Sign in to any service the plugin requests (GitHub, Gmail, etc.).

## MCP server secrets

The 6 MCP servers in `codex/config.toml` need `uvx` (from [uv](https://github.com/astral-sh/uv)) on your PATH. Some may need credentials:

- **github-mcp-server** — set `GITHUB_PERSONAL_ACCESS_TOKEN` in your shell env. Create a token at <https://github.com/settings/tokens>.
- **chrome-devtools-mcp**, **playwright-mcp**, **mcp-chrome** — no auth needed; they drive a local browser.
- **claude-context** — local code-context provider, no auth.
- **mcp-server-sequentialthinking** — no auth.

Add tokens to your `~/.zshrc` or `~/.bashrc`, not to any committed config.

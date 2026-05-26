# Codex plugins — extended reference

The `codex/PLUGINS.md` file is the checklist; this file is the why.

## The fundamental problem

Codex plugins are bound to your OpenAI account, not to a config file. Setting `enabled = true` in `~/.codex/config.toml` is necessary but not sufficient — you also have to toggle the plugin in the Codex UI so it appears in your account. That's why `/team-bootstrap` can set the flag for you but cannot complete the install.

## The 11 plugins

### Curated (5)

These need you to sign in to a service the first time you use them.

1. **github** (`openai-curated`) — repos, issues, PRs from inside Codex. Sign in with your GitHub account.
2. **gmail** (`openai-curated`) — read & draft email. OAuth into Google.
3. **superpowers** (`openai-curated`) — long-task autopilot. No additional auth.
4. **build-web-apps** (`openai-curated`) — scaffolds full-stack web apps. No additional auth.
5. **expo** (`openai-curated`) — React Native via Expo. Sign in with Expo if you want to ship.

### Primary runtime (3)

Office-style file I/O.

6. **documents** (`openai-primary-runtime`) — read/write `.docx`, `.pdf`.
7. **spreadsheets** (`openai-primary-runtime`) — read/write `.xlsx`, `.csv`.
8. **presentations** (`openai-primary-runtime`) — read/write `.pptx`.

### Bundled (3)

Ship with Codex. Just enable.

9. **computer-use** (`openai-bundled`) — desktop control. macOS asks for Accessibility permission on first use.
10. **browser** (`openai-bundled`) — Codex's built-in browser.
11. **chrome** (`openai-bundled`) — drives a local Chrome instance.

## Enabling the plugins

```
codex
> /plugins
# (or Settings → Plugins)
```

Toggle each one to **enabled**. Sign in to whatever is requested.

## Verifying

```bash
codex
> /plugins
```

The list should show all 11 as enabled. Or check the config file directly:

```bash
grep -A1 '^\[plugins\.' ~/.codex/config.toml
```

Every block should have `enabled = true`.

## Removing a plugin

Disable in the UI **and** delete the matching `[plugins."<name>@<source>"]` block from `~/.codex/config.toml`. If you only disable in the UI but leave the config flag, `/team-bootstrap` won't undo your removal — but a fresh install on a new machine would re-enable it.

If you want it removed for the whole team: delete the block from the repo's `codex/config.toml`, push, and everyone re-bootstraps.

## MCP servers vs. plugins

These are different. The toolkit ships **both**:

- **Plugins** — Codex-native extensions. Account-bound, UI-controlled, listed above.
- **MCP servers** — Model Context Protocol servers launched via `uvx`. Configured entirely in `~/.codex/config.toml`. The 6 we ship: chrome-devtools-mcp, github-mcp-server, mcp-chrome, playwright-mcp, mcp-server-sequentialthinking, claude-context.

MCP servers are fully reproducible from config — no UI dance.

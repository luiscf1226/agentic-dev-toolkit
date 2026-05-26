# Agents

Claude Code sub-agents. These are spawned by the main agent (or by skills like `/pr-review`) via the `Task` tool to run specialized work in parallel.

Installed to `~/.claude/agents/` by `/team-bootstrap`.

## Available agents

| Agent | Purpose |
|-------|---------|
| `code-reviewer` | Correctness, logic, naming, complexity |
| `doc-reviewer` | Accuracy of docs vs. actual code |
| `performance-reviewer` | N+1s, memory leaks, slow paths, bundle size |
| `security-reviewer` | OWASP Top 10, injection, auth/authz, secrets |
| `frontend-designer` | Production-grade UI, design tokens, accessibility |

## Adding an agent

See [../CONTRIBUTING.md](../CONTRIBUTING.md#adding-an-agent).

# Contributing to claude-team-toolkit

Thanks for improving the team's shared setup. Below is everything you need to add a skill, agent, hook, or rule.

## What lives where

| Thing | Directory | Installed to | Format |
|-------|-----------|--------------|--------|
| Skill | `skills/<name>/SKILL.md` | `~/.agents/skills/<name>/` | SKILL.md with YAML frontmatter |
| Agent | `agents/<name>.md` | `~/.claude/agents/<name>.md` | Markdown with YAML frontmatter |
| Hook | `hooks/<name>.sh` | `~/.claude/hooks/<name>.sh` | Bash, symlinked |
| Rule | `rules/<name>.md` | `~/.claude/rules/<name>.md` | Markdown with YAML frontmatter |
| Codex MCP | `codex/config.toml` | `~/.codex/config.toml` (merged) | TOML section |
| Codex plugin | `codex/PLUGINS.md` | Manual toggle in UI | Checklist entry |

After pushing, teammates re-run `/team-bootstrap` to pick up the change.

---

## Adding a skill

Skills are Claude Code slash commands (`/my-skill`). They live in `skills/<name>/SKILL.md`.

**1. Create the directory and SKILL.md**

```
skills/my-skill/
└── SKILL.md
```

**SKILL.md required frontmatter**:

```yaml
---
name: my-skill
description: >
  One or two sentences that describe when Claude should invoke this skill.
  Be specific about triggers: "Use when X", "Triggers on Y".
  Include the slash command name.
argument-hint: "[optional argument description]"
disable-model-invocation: true   # set true for manual-only invocations
---
```

After the frontmatter, write the **instructions** Claude follows when the skill runs. Be concrete: step-by-step, not vague.

**2. Add helper scripts (optional)**

Place scripts in `skills/<name>/scripts/`. Make them executable (`chmod +x`). The SKILL.md body can call them with `bash skills/<name>/scripts/<name>.sh`.

**3. Document it**

Add a line to the skills table in `README.md` and a `CHANGELOG.md` entry.

**4. Test it**

```bash
claude
> /my-skill some test input
```

---

## Adding an agent

Agents are Claude Code sub-agents that can be spawned by the main agent (via the `Task` tool). They live in `agents/<name>.md` and are installed to `~/.claude/agents/`.

**`agents/<name>.md` format**:

```yaml
---
name: my-agent
description: >
  What this agent does, when to use it, what it returns.
  The more specific, the better the auto-routing.
model: claude-opus-4-5        # optional; defaults to session model
tools:
  - Read
  - Grep
  - Glob
  - Bash
---

# Agent instructions here

...
```

Agents should be **single-responsibility**. A code reviewer shouldn't also fix the code; a security agent shouldn't reformat. Narrow focus makes them more reliable and reusable.

---

## Adding a hook

Hooks are bash scripts that run at Claude Code lifecycle events.

**1. Write the script** in `hooks/<name>.sh`. Conventions:

- First two lines: shebang + a comment describing the lifecycle event and what it does.
- Use `$HOME` not `~` for paths.
- Exit 0 = allow/no-op. Exit 1 = warning (surfaced to Claude). Exit 2 = block the action.
- If blocking, emit a JSON message so Claude knows why:
  ```bash
  echo '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Your reason."}}'
  exit 2
  ```
- Silent on success — no output unless something is wrong.

**2. Make it executable** — `chmod +x hooks/<name>.sh`

**3. Wire it in `settings.json`**:

```json
{
  "hooks": {
    "<Lifecycle>": [
      {
        "matcher": "<ToolName>",
        "hooks": [
          { "type": "command", "command": "__HOME__/.claude/hooks/<name>.sh" }
        ]
      }
    ]
  }
}
```

Valid lifecycle events: `PreToolUse`, `PostToolUse`, `SessionStart`, `Notification`.
Use `__HOME__` — it is substituted with `$HOME` at install time.

**4. Document it** in `docs/hooks-reference.md` (add a row to the lifecycle table and a description section).

---

## Adding a rule

Rules are always-on or path-scoped instructions that Claude reads automatically. They live in `rules/<name>.md` and install to `~/.claude/rules/`.

**Format**:

```yaml
---
alwaysApply: true        # OR use paths: instead
# paths:
#   - "src/api/**"
#   - "**/controllers/**"
---

# Rule title

Bullets. Be direct. These are constraints, not suggestions.

- Never do X.
- Always do Y.
- When Z, prefer A over B.
```

Use `alwaysApply: true` for project-wide conventions. Use `paths:` to scope rules to specific parts of the codebase (API layer, migrations, frontend components, etc.).

---

## General standards

- **No hardcoded personal paths.** Use `__HOME__` in settings/config; use `$HOME` in scripts.
- **No secrets in the repo.** Tokens in shell env; `.env.example` for documentation only.
- **Test before pushing.** Run the skill/hook in a real session. Hooks especially — a broken PreToolUse hook blocks all writes.
- **Update CHANGELOG.md** with the date, what was added, and who to thank.
- **Keep SKILL.md descriptions honest** — they are read by the model to decide when to auto-trigger. Vague descriptions cause false positives.

## PR checklist

- [ ] New artifact in the correct directory (`skills/`, `agents/`, `hooks/`, `rules/`)
- [ ] `chmod +x` on any new scripts
- [ ] `settings.json` updated if adding a hook (with `__HOME__` placeholder)
- [ ] `docs/hooks-reference.md` updated if adding a hook
- [ ] `README.md` table updated
- [ ] `CHANGELOG.md` entry added
- [ ] Smoke-tested in a live Claude Code session

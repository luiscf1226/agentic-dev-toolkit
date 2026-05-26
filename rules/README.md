# Rules

Always-on or path-scoped instructions that Claude reads automatically when working in files that match.

Installed to `~/.claude/rules/` by `/team-bootstrap`.

## Active rules

| Rule | Scope | Purpose |
|------|-------|---------|
| `code-quality.md` | Always | Naming, function size, abstraction |
| `testing.md` | Always | Test structure and philosophy |
| `error-handling.md` | `src/api/**`, `**/routes/**`, etc. | Error types, HTTP status codes |
| `security.md` | `src/api/**`, `**/auth/**`, etc. | OWASP, input validation, auth |
| `database.md` | `**/migrations/**`, ORM dirs | Safe migration patterns |
| `frontend.md` | `**/*.tsx`, `**/components/**`, etc. | Tokens, a11y, performance |

## Adding a rule

See [../CONTRIBUTING.md](../CONTRIBUTING.md#adding-a-rule).

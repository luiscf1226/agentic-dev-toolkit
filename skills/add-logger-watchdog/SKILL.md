---
name: add-logger-watchdog
description: >
  Add structured application logging (info, security, error, warning) plus a
  superadmin watchdog that can review actions and alerts. Use when the user
  wants audit logging, security event trails, or an admin watchdog dashboard /
  API. Triggers on "/add-logger-watchdog", "add logger", "watchdog",
  "superadmin audit log", "security logging".
argument-hint: "[optional: focus — logger | watchdog | full]"
disable-model-invocation: true
---

Add a **structured logger** and a **superadmin watchdog** to the current project.

**Focus** (`$ARGUMENTS`, default `full`):
- `logger` — logging module + levels only
- `watchdog` — superadmin review surface assuming a logger exists
- `full` — both

Match the project's language, framework, and existing logging libraries. Prefer
extending what exists over introducing a second logging stack.

---

## Step 1: Discover

1. Find existing logger, APM, or audit tables.
2. Find auth/roles — how `superadmin` / `admin` is represented.
3. Find where requests enter (middleware, API gateway, controllers).
4. Note PII/secret fields that must never be logged.

---

## Step 2: Logger — levels and events

Implement (or wrap) a logger with at least these levels:

| Level | Use for |
|-------|---------|
| `info` | Normal successful actions (login, CRUD of non-sensitive resources) |
| `warning` | Recoverable anomalies (retry, deprecation, rate-limit approach) |
| `error` | Failures that need attention (unhandled exceptions, failed jobs) |
| `security` | Authz failures, login failures, privilege changes, token anomalies, admin actions |

Every log line should be structured (JSON or equivalent), not free-form `console.log`:

Required fields when available:
- `timestamp` (ISO-8601)
- `level`
- `message`
- `action` (stable verb, e.g. `user.login`, `role.grant`)
- `actorId` / `actorRole`
- `requestId` / correlation ID
- `resourceType` / `resourceId`
- `outcome` (`success` | `failure`)
- `meta` (non-sensitive context only)

### Redaction rules (mandatory)
Never log: passwords, tokens, session cookies, API keys, full card numbers,
raw authorization headers, or secrets. Redact or hash identifiers when required
by the project's privacy rules.

### Wire-up
- Request middleware: attach `requestId`, log security-relevant denials.
- Domain services: log important mutations at `info` or `security` as appropriate.
- Global error handler: log `error` with stack **server-side only**.

If helpful, run:

```bash
bash skills/add-logger-watchdog/scripts/scaffold-logger-shape.sh
```

for a language-agnostic field checklist.

---

## Step 3: Superadmin watchdog

Build a **watchdog** only reachable by superadmin (server-side role check):

Capabilities:
1. **Action feed** — recent `info` / `security` / `warning` / `error` events
2. **Filters** — level, actor, action, time range, outcome
3. **Security spotlight** — failed logins, 403s, role changes, token anomalies
4. **Detail view** — single event with correlation ID to related logs
5. **Retention note** — document how long events are kept

Implementation options (pick what fits):
- Admin API + simple UI page, **or**
- API-only if the project has no admin UI yet

Hard requirements:
- Role check on **every** watchdog endpoint (`superadmin` only)
- No watchdog data for lower roles (return 403)
- Read-only by default; if "acknowledge alert" exists, log that action too
- Paginate; do not dump entire log tables

---

## Step 4: Persist or ship

Prefer the project's norms:
- DB audit table / append-only store for security events
- Or stdout JSON → existing log drain

For `security` and `error`, prefer durable storage so the watchdog has something
to query. `info` may be stdout-only if volume is high — document the choice.

---

## Step 5: Verify

1. Emit sample events at each level (in tests or a dry-run script).
2. Confirm secrets are redacted.
3. Confirm non-superadmin cannot access watchdog routes.
4. Confirm superadmin can filter by `security` and see actor/action/outcome.

Deliver:
- Files added/changed
- How to view the watchdog
- Log field reference
- Follow-ups (SIEM sink, alert webhooks, retention job)

## Rules

- Least privilege: only `superadmin` (or the project's exact equivalent) gets watchdog access.
- Logging must not break request latency badly — keep handlers non-blocking where the stack allows.
- Do not invent a second auth system; hook into existing roles.
- If the codebase already has pino/winston/slog/etc., wrap it — do not replace it casually.

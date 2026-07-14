---
name: security-audit
description: >
  Adversarial security audit of the app: APIs, database access, JWT/roles, and
  attempt-to-break attack paths. Produces a severity-ranked findings report and
  optional fixes. Use when the user wants a penetration-style review, not just a
  checklist. Triggers on "/security-audit", "security audit", "try to break the
  app", "pentest this", "audit APIs and auth". Distinct from /security-review
  (checklist while coding).
argument-hint: "[optional: scope — api | db | auth | full]"
disable-model-invocation: true
---

Run an adversarial security audit of the current project.

**Scope** (`$ARGUMENTS`, default `full`):
- `api` — HTTP/GraphQL endpoints, input validation, rate limits, CORS
- `db` — queries, RLS/permissions, migrations, secrets in schema dumps
- `auth` — JWT, sessions, roles, privilege escalation
- `full` — all of the above plus "try to break the app" scenarios

This skill is **offensive-minded**: assume a hostile user with a valid low-privilege
token. Prefer proving impact with concrete attack paths over generic advice.

Do **not** run live attacks against production. Stay in-repo / local / staging
only. Never exfiltrate real secrets; redact findings.

---

## Step 1: Map the attack surface

1. Detect stack (framework, ORM, auth library, API style).
2. Inventory:
   - Public and authenticated routes / handlers
   - Auth middleware and role checks
   - DB models / migrations / RLS policies
   - JWT or session creation and verification
   - File uploads, webhooks, admin tools
3. Draw a short threat map: unauthenticated attacker → authenticated user →
   privileged role → admin/superadmin.

---

## Step 2: Audit APIs

For each sensitive endpoint, verify:

- [ ] Auth required where expected (no missing middleware)
- [ ] Authorization checks the **resource owner or role**, not just "logged in"
- [ ] Input validated (schema, length, type, enum)
- [ ] No mass assignment / over-posting of privileged fields (`role`, `isAdmin`)
- [ ] IDs in path/body cannot access other tenants' data (IDOR)
- [ ] Error responses do not leak stack traces, SQL, or internal paths
- [ ] Dangerous methods (DELETE, admin actions) need stronger auth + CSRF where applicable
- [ ] Rate limiting on login, password reset, OTP, expensive searches

Document each finding with: endpoint, precondition, attack steps, impact.

---

## Step 3: Audit database access

- [ ] Parameterized queries / ORM only — no string-concat SQL
- [ ] Least-privilege DB roles for the app
- [ ] Row-level security or equivalent tenant isolation if multi-tenant
- [ ] Migrations do not leave default admin passwords or open policies
- [ ] Secrets not in seed data committed to git
- [ ] Soft-delete / export endpoints cannot dump other users' rows

---

## Step 4: Audit JWT and roles

- [ ] Algorithm pinned (reject `none` / unexpected algs)
- [ ] Signature verified with the correct secret/key; no key confusion
- [ ] `exp`, `iss`, `aud` validated when used
- [ ] Tokens not stored in localStorage if XSS is a realistic risk (prefer httpOnly cookies when that is the project pattern)
- [ ] Role/claims cannot be forged from client-supplied body fields
- [ ] Privilege escalation paths: user → admin, horizontal access between users
- [ ] Logout / rotation / revocation behavior for stolen tokens
- [ ] Superadmin or elevated roles gated on server-side checks everywhere

---

## Step 5: Try to break the app (local reasoning + tests)

Design attack scenarios and, where safe, encode them as failing/passing tests:

1. Call admin API with a normal user JWT
2. Swap resource IDs between two users (IDOR)
3. Replay expired or tampered JWT
4. Inject payloads in search/filter fields (`' OR 1=1`, NoSQL operators, prototype pollution)
5. Upload unexpected file types / oversized payloads (if uploads exist)
6. Hit state-changing endpoints without CSRF token (cookie-based sessions)
7. Race: double-spend / double-submit on critical writes

For each scenario report: **Blocked**, **Vulnerable**, or **Unknown (needs runtime)**.

---

## Step 6: Report

Deliver a markdown report:

```markdown
# Security Audit Report

## Summary
- Scope:
- Overall risk: Critical | High | Medium | Low
- Findings count by severity

## Findings
### [SEVERITY] Title
- Asset:
- Attack path:
- Impact:
- Evidence (file/route):
- Remediation:
- Status: Open | Fixed this session

## Attack scenarios tried
| Scenario | Result |

## Residual risk / follow-ups
```

If the user asks to fix issues, remediate **Critical** and **High** first, add
regression tests where practical, and re-scan those paths.

## Rules

- Distinct from `/security-review`: this is an audit pass, not a coding checklist.
- Never recommend disabling auth "temporarily" as a fix.
- Never commit secrets discovered during the audit; rotate guidance only.
- If scope is too large, prioritize authz/IDOR and injection first.

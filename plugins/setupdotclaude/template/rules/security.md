---
paths:
  - "src/api/**"
  - "src/auth/**"
  - "src/middleware/**"
  - "**/routes/**"
  - "**/controllers/**"
  - "**/handlers/**"
---

# Security

- Validate all user input at the system boundary. Never trust request parameters, headers, or cookies.
- Use parameterized queries. Never concatenate user input into SQL or shell commands.
- Sanitize output to prevent XSS. Use framework-provided escaping — never raw `innerHTML` with user data.
- Authentication tokens must be short-lived. Store refresh tokens server-side only.
- Never log secrets, tokens, passwords, or PII.
- Use constant-time comparison for secrets and tokens — `===` is timing-vulnerable.
- Set security headers on all responses: `Content-Security-Policy`, `X-Content-Type-Options`, `X-Frame-Options`.
- Rate-limit authentication endpoints. Lockout after repeated failures.
- File uploads: validate type by inspecting bytes (not `Content-Type`). Limit size. Store outside webroot.
- CORS: allowlist explicit origins; never `*` for credentialed requests.
- Check authorization on every request for the specific resource, not just "is user logged in."

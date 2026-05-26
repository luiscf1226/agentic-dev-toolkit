---
paths:
  - "src/api/**"
  - "src/services/**"
  - "**/controllers/**"
  - "**/routes/**"
  - "**/handlers/**"
  - "**/middleware/**"
---

# Error Handling

- Use typed or custom error classes with error codes — not generic `new Error("something went wrong")`.
- Never swallow errors silently. Log with context or rethrow with added context about what operation failed.
- Handle every rejected promise. No floating (unhandled) async calls.
- HTTP error responses: consistent shape (`{ error: { code, message } }`), correct status codes:
  - 400 — validation / bad input
  - 401 — not authenticated
  - 403 — authenticated but not authorized
  - 404 — not found
  - 409 — conflict
  - 422 — unprocessable entity
  - 429 — rate limited
  - 500 — unexpected server error
- Never expose stack traces, internal file paths, or raw database errors in production responses.
- Retry transient errors (network timeouts, rate limits) with exponential backoff and jitter. Fail fast on validation and auth errors — don't retry those.
- Include correlation or request IDs in error logs when available.
- Wrap third-party library errors at the boundary so they don't leak implementation details upstream.

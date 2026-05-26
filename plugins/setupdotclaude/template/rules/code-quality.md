---
alwaysApply: true
---

# Code Quality

## Defaults to push back on

- No premature abstractions. Three similar lines beats a helper used once.
- Don't add features or improvements beyond what was asked.
- Don't refactor adjacent code while fixing a bug. Separate commits.
- No dead code or commented-out blocks. Git has history.
- WHY comments only, never WHAT. If code needs a WHAT comment, rename instead.
- API/module boundary docs only — not every internal helper.

## Naming

- Files: PascalCase for components/classes (`UserProfile.tsx`), kebab-case for utilities/dirs (`date-utils.ts`).
- Booleans: `is` / `has` / `should` / `can` prefix.
- Functions: verb-first (`getUser`, `buildQuery`, `validateEmail`).
- Handlers: `handle*` for internal event handlers, `on*` as props/callbacks.
- Factories: `create*`. Converters: `to*`. Predicates: `is*` / `has*`.
- Constants: `SCREAMING_SNAKE_CASE`.
- Don't abbreviate unless the abbreviation is a standard (`id`, `url`, `html`, `css`).

## Functions

- One level of abstraction per function.
- Max ~30 lines. If longer, it's doing too much.
- Max 3 parameters. More → use an options/config object.
- No boolean parameter flags. Use two functions or an options object with a named field.
- Early returns to reduce nesting. Prefer guard clauses over else-after-return.

## State

- Immutable by default. Mutate only when performance demands it and it's localized.
- No global mutable state without explicit justification.
- Co-locate state with the code that owns it. Don't hoist prematurely.

## Dependencies

- Prefer the platform (browser APIs, stdlib) over a library for simple tasks.
- Pin dependency versions in production code.
- Check bundle impact before adding frontend dependencies.

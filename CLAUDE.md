# Project Instructions

> This is a template. Copy it to your project root and customize it.
> Delete every `> NOTE:` block when you're done.
> Target: under 25 non-blank lines after customization. Hard cap: 50.
> Code style lives in `rules/`; don't duplicate it here.
> Run `/project-wiki` to auto-generate deeper docs into `wiki/`.

## Commands

```bash
# Build
npm run build        # or: cargo build | go build ./... | make build | python -m build

# Test
npm test             # full suite
npm test -- <file>   # single file

# Lint & format
npm run lint         # check
npm run lint:fix     # auto-fix
npm run typecheck    # types only

# Dev
npm run dev          # start dev server
```

> NOTE: Replace the commands above with your project's actual commands.
> Delete any that don't apply. Keep only what Claude will actually need to run.

## Architecture

> NOTE: Describe non-obvious architectural decisions only. Don't list files;
> Claude can explore. Two to five bullets is the right length.

- `src/` — application source
- `src/api/` — REST endpoints (versioned: `/v1/`)
- `src/services/` — business logic (no direct DB access from controllers)
- `src/models/` — data models and types

## Key Decisions

> NOTE: Record WHY non-obvious choices were made. This is the most valuable
> section. Example: "Auth tokens in httpOnly cookies because XSS risk."
> Delete this block if empty.

## Domain Knowledge

> NOTE: Terms, abbreviations, or concepts not obvious from the code.
> Example: "SKU = Stock Keeping Unit, the unique product ID from our warehouse."
> Delete this block if empty.

## Workflow

- Run typecheck after a series of changes before committing
- Prefer fixing root causes over adding workarounds
- When unsure about approach, use plan mode before coding

## Don'ts

- Don't modify generated files (`*.gen.ts`, `*.generated.*`, `dist/`)
- Don't commit secrets or tokens — use shell env variables

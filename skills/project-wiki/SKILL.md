---
name: project-wiki
description: Generate or update a wiki/ knowledge base in any project. Detects the stack (Node/Python/Rust/Go/Ruby/Java/PHP), inventories key files (manifests, src dirs, migrations, routes, env, CI, deploy configs), then produces 11 markdown pages — overview, architecture, database, api, config, deployment, glossary, log, index, plus CLAUDE.md and AGENTS.md schema contracts. Each non-trivial claim cites a relative path to a source file. Re-running updates pages without losing log entries, the glossary, or human-edited regions outside `<!-- AGENT-MANAGED -->` markers. Use when starting docs, onboarding teammates, helping another agent understand a codebase, or refreshing stale docs. Triggers on "generate wiki", "document this project", "build llm wiki", "/project-wiki", or "create AGENTS.md for this repo".
---

# /project-wiki

Generates a persistent, compounding knowledge base for the current project — the LLM Wiki pattern.

## Why this exists

Most LLM-assisted documentation is one-shot: ask, get a generated README, throw it away. RAG over raw files re-derives the same understanding on every query. **This skill builds an artifact** that subsequent agents (Claude Code, Codex, any AGENTS.md-aware tool) can read in seconds to ground themselves in the project — and that artifact gets richer every time you re-run, not stale.

## When to use

- A fresh repo with no useful docs.
- A repo you're onboarding to and need to understand fast.
- After a significant refactor — re-run to update what changed.
- Before asking another agent to work on the codebase — give them the wiki.

## When NOT to use

- Single-file scripts or tiny throwaway projects — the wiki overhead isn't worth it.
- Generated/compiled artifacts (don't wiki a `dist/` folder).
- Projects where docs are already maintained by humans well; offer to add a `wiki/log.md` only.

## Workflow (you run these steps, not a monolithic script)

### Step 1 — Detect stack and inventory

```bash
bash skills/project-wiki/scripts/detect-stack.sh
bash skills/project-wiki/scripts/inventory.sh > /tmp/project-wiki-inventory.json
```

`detect-stack.sh` prints space-separated tags like `node python` for the languages found.
`inventory.sh` emits JSON listing manifests, top-level src dirs, migrations, routes, Dockerfiles, CI workflows, env files, deploy configs.

Read the inventory JSON yourself — don't pass it back to bash for parsing.

### Step 2 — Decide create vs. update

Check whether `wiki/` exists at the project root.

- **Doesn't exist** → fresh generate. Create the directory and proceed to Step 3.
- **Exists** → update mode. Read existing pages first. Append to `log.md` and `glossary.md`. For content pages, only update sections inside `<!-- AGENT-MANAGED:start -->` / `<!-- AGENT-MANAGED:end -->` markers; leave human-edited regions outside markers untouched. Show the user a diff before writing.

### Step 3 — Generate each page

Generate pages in this order. For each one, **read the specific source files referenced in the inventory**, then write the page. Don't bulk-read everything at once — read what you need for the current page, write it, move on. This keeps each page grounded in real code rather than hallucinated.

Templates live in `skills/project-wiki/templates/`. Copy each template into `wiki/`, then fill in the `__PLACEHOLDER__` fields and the agent-managed regions.

1. `overview.md` — what is this project, who is it for, key value. Source: README, package manifest description.
2. `architecture.md` — top-level dirs, entry points, main modules, dependency direction. Source: manifest, `src/` tree, framework hints.
3. `database.md` — tables/collections, key fields, relationships, migration tooling. Source: `migrations/`, `prisma/schema.prisma`, `alembic/versions/`, `models/`, ORM definitions, `schema.sql`.
4. `api.md` — endpoints, methods, request/response shapes, auth. Source: `routes/`, `pages/api/`, `app/api/`, FastAPI `@app.get`/`@router.*`, Express `app.get/post`, Rails `routes.rb`, OpenAPI specs.
5. `config.md` — env vars, config files, feature flags, secrets layout. Source: `.env.example`, `config/`, `settings.py`, `config.ts`.
6. `deployment.md` — Docker, CI, deploy targets, runtime. Source: `Dockerfile`, `docker-compose*`, `.github/workflows/*`, `vercel.json`, `fly.toml`, `netlify.toml`.
7. `glossary.md` — domain-specific terms encountered while reading. Seed sparse; the wiki grows it over time. On re-runs, **merge-add only — never delete terms**.
8. `log.md` — append one entry: `## [YYYY-MM-DD] generated|updated by project-wiki`. Append-only.
9. `index.md` — table of contents with one-line summary per page. Always regenerate from scratch.
10. `CLAUDE.md` — wiki maintenance contract for Claude Code agents. **Write-once. Skip if exists.**
11. `AGENTS.md` — same contract for Codex / other AGENTS.md-aware agents. **Write-once. Skip if exists.**

### Step 4 — Cite sources

Every non-trivial claim must end with a citation: `(see [src/foo.ts](../src/foo.ts))`. Use **relative paths from `wiki/` to project root** — so a file at `src/foo.ts` is linked as `(../src/foo.ts)`.

Mark uncertainty: `... (unverified — based on naming, not confirmed by reading).`

### Step 5 — Verify links

After writing all pages:

```bash
# All relative links from wiki/ pages should resolve.
grep -hoE '\]\(\.\.[^)]+\)' /path/to/project/wiki/*.md \
  | sed 's/].(\.\./..\//; s/)$//' \
  | sort -u \
  | while read -r p; do test -e "/path/to/project/$p" || echo "broken: $p"; done
```

Report any broken links to the user.

## Re-run behavior (idempotency rules)

- **`log.md`**: append-only. Never rewrite existing entries.
- **`glossary.md`**: merge-add only. Never delete a term.
- **`CLAUDE.md`** and **`AGENTS.md`**: write-once. If the file exists, do not touch it. If the user explicitly wants to refresh, they delete the file first.
- **Content pages** (`overview.md`, `architecture.md`, etc.): only modify regions between `<!-- AGENT-MANAGED:start -->` and `<!-- AGENT-MANAGED:end -->` markers. Show a diff first. Outside markers = human edits, preserved.
- **`index.md`**: regenerate from scratch every run.

## Style rules

- Bullets > prose.
- Link to source files, not just file names.
- Falsifiable claims only — no marketing fluff.
- One sentence per claim where possible.
- Mark uncertainty: `(unverified)`.

## Edge cases

- **Empty / brand-new project**: skip pages with no source data. Note in the page header: "_No data yet — page will populate as the project grows._"
- **Monorepo**: prefer one `wiki/` per package. If the user wants a top-level wiki, generate per-package summaries and link them from `index.md`.
- **Generated code in `src/`**: the inventory ignores `node_modules/`, `dist/`, `build/`, `.next/`, `target/`, `__pycache__/`, `.venv/`, `vendor/`.
- **`wiki/` already exists but lacks CLAUDE.md**: write it. (Write-once means "skip if present" — not "skip if anything in wiki/ exists.")

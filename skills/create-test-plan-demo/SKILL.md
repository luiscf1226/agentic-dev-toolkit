---
name: create-test-plan-demo
description: >
  Create a step-by-step demo test plan as a Markdown document covering setup,
  happy paths, edge cases, and verification. Use when the user needs a demo
  script, QA walkthrough, or stakeholder test plan. Triggers on
  "/create-test-plan-demo", "create test plan", "demo test plan", "QA walkthrough
  md".
argument-hint: "[optional: feature, flow, or demo name]"
disable-model-invocation: true
---

Create a **step-by-step demo test plan** as a Markdown (`.md`) file.

Target: `$ARGUMENTS` (feature, flow, or demo name). If empty, infer the primary
user-facing flow from the repo and confirm the title in the plan header.

---

## Step 1: Discover the product under test

1. Identify the app entrypoint, main personas/roles, and critical flows.
2. Note environment needs: env vars, seed data, test users, services.
3. Prefer real routes/screens/API names from the codebase — do not invent URLs.

---

## Step 2: Write the Markdown plan

Create a file (default path, adjust to repo norms):

`docs/test-plans/<slug>-demo.md`

Use this structure exactly unless the repo already has a test-plan template
(then follow the template):

```markdown
# Demo Test Plan: <Feature Name>

| Field | Value |
|-------|-------|
| Version | |
| Last updated | YYYY-MM-DD |
| Owner | |
| Environment | local / staging |
| Build / commit | |

## 1. Goal
One paragraph: what this demo proves.

## 2. Prerequisites
- [ ] App running (`<command>`)
- [ ] Seed / fixtures loaded
- [ ] Accounts (role → credentials placeholder, never real secrets)
- [ ] Tools (browser, Postman, etc.)

## 3. Personas
| Persona | Role | What they can do |

## 4. Demo script (happy path)
Numbered steps. Each step has:
1. **Action** — what the tester clicks/types
2. **Expected** — observable result
3. **Screenshot / note** — optional

## 5. Alternate / edge paths
Short scenarios with Action → Expected.

## 6. Negative tests
Auth failures, validation errors, empty states.

## 7. Regression checklist
Quick tick-list of nearby features that must still work.

## 8. Pass / fail criteria
What "demo ready" means.

## 9. Known issues / blockers
## 10. Sign-off
| Role | Name | Date | Result |
```

---

## Step 3: Make it demo-ready

- Steps must be runnable in order without tribal knowledge.
- Use checkbox lists for prerequisites and regression.
- Keep each Action ≤ 1 sentence; Expected ≤ 1 sentence.
- Include role switches explicitly (`Log out → log in as Admin`).
- Call out data that must be reset between runs.
- Never put real passwords, API keys, or PII in the file — use placeholders like
  `admin@example.com` / `<STAGING_PASSWORD>`.

---

## Step 4: Deliver

1. Write the `.md` file to disk.
2. Tell the user the path.
3. Give a 3–5 bullet summary of the flows covered and any gaps (flows you could
   not verify from code alone).

## Rules

- Output is always Markdown, step-by-step — not a vague outline.
- Prefer one focused plan per feature; split huge products into multiple plans.
- If `$ARGUMENTS` names multiple features, create one file per feature or one
  file with clear H2 sections — choose clarity over length.

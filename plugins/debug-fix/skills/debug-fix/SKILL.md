---
name: debug-fix
description: Find and fix a bug. Default mode is careful — reproduce, investigate, write a regression test, fix, verify. Add `--fast` for emergency production hotfix mode (minimal change, hotfix branch, ship a PR fast). Triggers on "/debug-fix", "fix this bug", "debug this error", "hotfix --fast", or when a stack trace or error message is provided.
argument-hint: "[issue description, error, or stack trace] [--fast]"
disable-model-invocation: true
allowed-tools:
  - Bash(git *)
  - Bash(gh *)
  - Bash(npm run test *)
  - Bash(npm run build)
  - Bash(python -m pytest *)
  - Bash(cargo test *)
  - Bash(go test *)
  - Read
  - Glob
  - Grep
  - Edit
  - Write
---

Find and fix the following issue:

**Problem**: $ARGUMENTS

## Mode

Check `$ARGUMENTS` for `--fast`. Strip it before parsing the problem description.

- **Default** — careful. Reproduce → trace → fix → test → verify. Use when you have time to do it right.
- **--fast** — emergency hotfix. Minimal change, `hotfix/*` branch, critical tests only, PR with `[HOTFIX]` tag. Confirm with the user it's genuinely urgent before committing to this mode.

---

## Default mode

### Step 1: Understand the problem

- **Issue/PR**: `gh issue view <N>` or `gh pr view <N>` if a number was given.
- **Stack trace**: parse for file, line, error type, call chain. Identify the exact line that threw.
- **Description**: state expected vs. actual behavior in one sentence each before writing any code.
- If anything is unclear, ask one focused question before proceeding.

### Step 2: Reproduce

- Find or write a minimal test case that fails reliably. No reproduction = no fix.
- If the project has a test runner (`npm test`, `pytest`, `cargo test`, `go test ./...`), run it. Confirm the test fails before touching code.

### Step 3: Trace the root cause

- Follow the call chain from the failure point upward until you find where the wrong assumption was introduced.
- Read the code around each frame; grep for related patterns.
- State the root cause in one sentence: "_X happens because Y assumes Z, but Z is false when W._"

### Step 4: Fix

- Make the **smallest change** that eliminates the root cause. Don't refactor unrelated code.
- If the fix touches a public API, check for other callers with `Grep`.

### Step 5: Verify

- Run the reproduction test — it must pass.
- Run the full test suite — nothing previously passing should break.
- Run lint/typecheck if the project has it.

### Step 6: Commit

```
fix: <what was broken> (<root cause in ≤ 10 words>)

Fixes #<issue>
```

---

## --fast mode (hotfix)

### Hotfix branch

```bash
git checkout main   # or the production branch
git pull
git checkout -b hotfix/<short-description>
```

### Minimal change discipline

- One commit. The smallest diff that makes production safe.
- No cleanup, no refactoring, no "while I'm here" changes.

### Critical tests only

Run only the tests that cover the affected path. Don't run the full suite if it takes more than a few seconds.

### PR

```bash
gh pr create \
  --title "[HOTFIX] <description>" \
  --body "## Problem\n<one sentence>\n\n## Change\n<one sentence>\n\n## Tested\n<what you ran>"
```

Report the PR URL to the user.

---

## Output format

Always end with:

1. **Root cause** (one sentence)
2. **Fix** (one sentence + diff or file:line)
3. **Verification** (what was run, whether it passed)

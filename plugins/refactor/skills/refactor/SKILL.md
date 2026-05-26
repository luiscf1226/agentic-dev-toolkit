---
name: refactor
description: Safely refactor code using tests as a safety net. Reads current code and tests, plans the transformation, executes in small testable steps, and verifies no behavior changed. Triggers on "/refactor", "clean up this code", "extract this function", "reduce duplication in", "rename and reorganize".
argument-hint: "[target: file, function, or description of what to refactor]"
disable-model-invocation: true
---

Refactor `$ARGUMENTS` safely. A refactor changes structure without changing behavior.

---

## Step 1: Understand the current state

- Read the target code and its test files.
- Identify: what the code does, its callers (`Grep` for the function/class name), and its dependencies.
- Run the test suite to establish a green baseline:
  ```bash
  npm test / pytest / cargo test / go test ./... / bundle exec rspec
  ```
  **If tests fail before you start, stop and report.** You can't establish a safe baseline with a failing suite.
- **If there are no tests, write them first.** You need a safety net before changing anything. Use `/test-writer` to generate them.

---

## Step 2: State the plan

Write out what you're changing and why. Be specific:

- **Goal**: "Reduce duplication in the three `fetch*` functions."
- **Transformations** (pick from this list):
  - Extract function/method
  - Inline variable or function
  - Move module/class
  - Rename for clarity
  - Collapse nested conditionals with early returns
  - Replace magic value with named constant
  - Split large function into smaller ones
- **External behavior check**: does this change any public API, emitted events, or observable side effects? If yes, that's not a refactor — reconsider and tell the user.

---

## Step 3: Execute in small steps

One transformation at a time. After each:

1. Make the change.
2. Run the tests. `[PASS/FAIL]`
3. If tests fail — **undo the last step immediately** and make a smaller change. Don't debug the refactored code; undo and try differently.

Commit after each logical unit of work that stays green:

```
refactor: <what changed> (<why: clearer / less duplication / better names>)
```

---

## Step 4: Verify

Final checklist before declaring done:

- [ ] All existing tests pass.
- [ ] Lint and typecheck pass.
- [ ] Public API unchanged (unless explicitly part of scope).
- [ ] The code is objectively simpler: fewer lines, fewer branches, or clearer names.
- [ ] No behavior changes snuck in.

---

## Rules

- If you can't run the tests, don't refactor.
- Never mix refactoring and behavior change in the same commit.
- If touching 10+ files, break into multiple commits; each must be independently green.
- Don't extend scope ("while I'm here") without asking.

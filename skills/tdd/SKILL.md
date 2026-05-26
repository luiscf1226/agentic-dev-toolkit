---
name: tdd
description: Build a feature using strict Test-Driven Development — write a failing test first, then minimum code to pass it, then refactor. Repeat. Triggers on "/tdd", "build this with TDD", "test-first", or "write the test before the code".
argument-hint: "[feature description or function signature]"
disable-model-invocation: true
---

Build the following using strict Test-Driven Development:

**Feature**: $ARGUMENTS

Never skip steps. Never write production code before a failing test exists.

---

## The TDD cycle — repeat for each behavior

### 🔴 Red: write a failing test

1. Identify the **smallest next behavior** to add. Not the whole feature — one scenario.
2. Write ONE test:
   - Name describes the behavior: `should return 0 for empty cart`, not `test1`.
   - Structure: Arrange → Act → Assert.
   - Assert specific values, not vague truths (`toBe(42)` not `toBeTruthy()`).
3. **Run it. It MUST fail.** If it passes:
   - The behavior already exists → move to the next scenario.
   - Or the test is wrong → it's not testing what you think. Fix the test.
4. Read the failure message. It should name the missing thing. If it's cryptic, improve the test.

### 🟢 Green: write the minimum code to pass

1. Write the **simplest, most obvious code** that makes the failing test pass.
2. Don't generalize. Don't handle cases this test doesn't cover. Hardcoding is fine — the next test will force generalization.
3. **Run it. It MUST pass.** If not, fix the code (not the test — the test defined the requirement).
4. Run **all** tests. Previously-passing tests must not break.

### 🔵 Refactor: clean up without changing behavior

1. Scan for: duplication, unclear names, functions doing too much, magic values.
2. Make **one improvement at a time**.
3. **Run all tests after each change.** First failure → undo immediately.
4. When everything is clean and green, return to 🔴 Red for the next behavior.

---

## Discovery: what behaviors to implement

Before the first cycle, list the behaviors needed for `$ARGUMENTS`. Think in terms of test cases:

- Happy path
- Empty / zero / nil inputs
- Boundary values
- Error paths
- Integration points

Don't implement them all at once. Pick the simplest one and start the cycle.

---

## When you're done

All behaviors are implemented, all tests green, code is clean. Run:

```bash
npm test / pytest / cargo test / go test ./...
```

Report the final test count and any coverage if available.

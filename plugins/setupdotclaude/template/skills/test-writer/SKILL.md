---
name: test-writer
description: Write comprehensive tests for new or changed code. Analyzes the git diff to find what changed, maps every code path, and writes tests that cover happy paths, edge cases, error paths, and concurrency. Use after adding a feature or fixing a bug. Can also be auto-triggered by Claude when new functions are created. Triggers on "/test-writer", "write tests for", "add tests to", "cover this with tests".
argument-hint: "[optional: specific file or function to test]"
---

Write comprehensive tests for the code that was just added or changed.

---

## Step 1: Discover what changed

If `$ARGUMENTS` names a specific file or function, use that. Otherwise:

```bash
git diff --name-only HEAD
git diff --cached --name-only
```

Read each changed file. Identify:
- New or modified functions, methods, classes, components.
- Any changed behavior (edge cases, error handling, new branches).

Find the project's existing test framework and conventions:
- Framework: Jest, Vitest, pytest, RSpec, Cargo test, Go testing, JUnit, etc.
- File location convention: colocated (`foo.test.ts` next to `foo.ts`) or in a `tests/` / `spec/` dir.
- Naming convention: `describe/it`, `test()`, `def test_`, `#test_`, `fn test_`.

Match whatever the project already does.

---

## Step 2: Map every code path

For each changed function or behavior, explicitly list the scenarios to test:

- **Happy path** — normal input, expected output.
- **Empty / zero / nil** — empty string, 0, null, undefined, `[]`, `{}`.
- **Boundary values** — min, max, ±1 around limits.
- **Type / format errors** — wrong type, malformed data, unexpected encoding.
- **Error paths** — missing files, network failures, permission denied, timeouts.
- **Concurrency** — parallel calls with shared state, race conditions (if async).
- **State transitions** — initial → intermediate → final.
- **Callers** — if the change affects a public API, test it from the caller's perspective.

---

## Step 3: Write the tests

One test per scenario. No skipping.

### Rules

- **One assertion per test.** If you need `and` in the test name, split it.
- **Descriptive names.** Read as sentences: `should throw ValidationError when email is missing`.
- **Arrange–Act–Assert.** Three distinct sections, in order.
- **No conditionals or loops in tests.** Parameterized tests are the exception.
- **Prefer real implementations.** Mock only at system boundaries: network, filesystem, clock, randomness.
- **Avoid `expect(true)`.** Always assert on specific values.

### Mocks

Only mock what crosses a system boundary. When you do mock:
- Verify arguments, not just call count.
- Reset mocks between tests.
- Document why the mock is necessary with a comment.

---

## Step 4: Verify

Run the new tests:

```bash
npm test <file> / pytest tests/<file> / cargo test <name> / go test -run <name> ./...
```

All new tests must pass. Report:
- Number of new tests added.
- Which scenarios are covered vs. which were skipped (and why).
- Any gaps in coverage (paths that are hard to test — note them in a comment).

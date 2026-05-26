---
alwaysApply: true
---

# Testing

- Verify behavior, not implementation. Don't assert mock call counts when output values would do.
- Run the specific test file after changes, not the full suite. Faster feedback, fewer tokens.
- Flaky test? Fix it or delete it. Never retry in CI to make it pass.
- Prefer real implementations. Mock only at system boundaries: network, filesystem, clock, randomness.
- One assertion per test. If you need `and` in the test name, split it.
- Test names describe behavior: `should return empty array when input is empty`, not `test getUserData`.
- Arrange–Act–Assert structure. Three sections, in order.
- No `if` or loops inside tests. Use parameterized test APIs for data-driven scenarios.
- Never `expect(true)` or `expect(mock).toHaveBeenCalled()` without verifying arguments.
- Don't test private functions directly — test via the public interface that exercises them.
- Every bug fix gets a regression test that would have caught it before the fix.

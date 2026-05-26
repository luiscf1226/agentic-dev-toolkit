---
name: pr-review
description: Review a pull request or staged changes by dispatching specialist sub-agents in parallel — code quality, security, performance, and docs — then synthesizing a unified report. Triggers on "/pr-review", "review this PR", "review my changes", or when a PR number is mentioned alongside a review request.
argument-hint: "[PR number | staged | file path | omit to auto-detect] [verbose?]"
disable-model-invocation: true
---

Review code changes using specialist agents in parallel, then synthesize a unified report.

## Verbosity

Check `$ARGUMENTS` for `verbose`. Strip it before parsing the rest.

- **Default** — terse. One line per finding: `file:line: issue (fix: hint)`.
- **verbose** — full breakdown per finding: severity, confidence, suggested fix with code.

---

## Step 1: Determine scope

Parse `$ARGUMENTS`:

- **PR number** (`123` or `#123`): `gh pr view $N` + `gh pr diff $N`. Full PR path (includes Step 2).
- **`staged`**: `git diff --cached`. Fallback to `git diff` if empty.
- **File path**: review that file's current state.
- **Nothing**: try `gh pr view` for current branch. If no PR, fall back to `git diff --cached` then `git diff`.

If no changes found, say so and stop.

---

## Step 2: PR quality check _(PR path only)_

Before the code, evaluate the PR itself:

- **Title**: specific and imperative? ("Add retry logic to payment webhook" vs "fixes")
- **Description**: is there a summary, test plan, and screenshots (if UI)?
- **Scope**: one cohesive change, or a grab-bag?
- **CI**: `gh pr checks $N` — are checks passing?
- **Existing review comments**: `gh api repos/{owner}/{repo}/pulls/$N/comments` — any unresolved threads?

Report PR quality issues before the code findings.

---

## Step 3: Dispatch specialist agents in parallel

Spawn all four agents simultaneously using `Task`. Pass the diff or file list and the verbosity flag.

```
Task: code-reviewer — review the diff for correctness, logic, naming, and complexity. Report findings.
Task: security-reviewer — review the diff for vulnerabilities. Report findings.
Task: performance-reviewer — review the diff for performance regressions. Report findings.
Task: doc-reviewer — review any changed docs, comments, or JSDoc for accuracy. Report findings.
```

Wait for all four to complete.

---

## Step 4: Synthesize

Merge the four reports into a single unified output. Deduplicate findings that overlap. Sort by severity (blocking → warning → suggestion).

**Terse format** (default):

```
## Code
file:line: issue (fix: hint)
...

## Security
file:line: issue (fix: hint)
...

## Performance
file:line: issue (fix: hint)
...

## Docs
file:line: issue (fix: hint)
...

**Most important fix**: <one sentence>
**Overall**: <LGTM | Needs work | Blocking>
```

**Verbose format**: each finding gets a block with Severity, Confidence %, Description, and Suggested fix (with code if helpful). End with an overall assessment paragraph.

---

## Step 5: Suggest next action

End with one clear sentence: what should the author do before this is ready to merge?

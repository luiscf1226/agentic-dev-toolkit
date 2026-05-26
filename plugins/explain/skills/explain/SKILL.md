---
name: explain
description: Explain code, a concept, or a system. Default is a one-sentence summary plus a mental model (fast, low-token). Add `verbose` to get an ASCII diagram, key details, and a modification guide. Triggers on "/explain", "what does X do", "explain this function", "how does X work", "walk me through X".
argument-hint: "[function / file / concept / snippet] [verbose?]"
disable-model-invocation: true
---

Explain `$ARGUMENTS` clearly.

## Mode

If `$ARGUMENTS` includes the word `verbose` (e.g. `/explain auth-flow verbose`), produce all five sections. Strip `verbose` from the target when looking up what to explain.

Otherwise (default), produce only sections 1 and 2 and stop. That's usually all you need.

---

## Sections

### 1. One-sentence summary

What does it do, and why does it exist? One sentence. No jargon unless the audience already uses it.

### 2. Mental model

An analogy or metaphor that captures the core idea. Relate it to something the developer already understands. One short paragraph. Avoid "it's like a box that…" — be specific.

### 3. Visual diagram _(verbose only)_

An ASCII diagram showing data/control flow. Keep it readable in a terminal:

```
Input -> [Step A] -> [Step B] -> Output
              |
              v
        [Side Effect]
```

Label the arrows when the relationship isn't obvious.

### 4. Key details _(verbose only)_

Walk through the important parts. Skip the obvious. Focus on:

- Non-obvious decisions (why this approach over the alternatives?)
- Edge cases and gotchas
- Performance characteristics (if relevant)
- Security implications (if relevant)
- Dependencies the code relies on implicitly

### 5. How to modify it _(verbose only)_

Concrete answers to the three most common "how do I…" questions for this code. Include file:line references.

---

## Finding the code

If a file path or function name is given, read it directly. If only a name is given, use `Grep` to locate it. Cite file:line for every claim.

If the target can't be found, say so clearly and suggest where it might be.

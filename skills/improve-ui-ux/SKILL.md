---
name: improve-ui-ux
description: >
  Audit and improve UI/UX across the current project with modern patterns,
  concrete before/after examples, and responsive design fixes. Use when the
  user asks to polish UI, fix responsiveness, modernize the look, or improve
  usability. Triggers on "/improve-ui-ux", "improve UI", "improve UX",
  "make it responsive", "modernize the UI".
argument-hint: "[optional: page, component, or route to focus on]"
disable-model-invocation: true
---

Improve the UI/UX of the current project (or the target in `$ARGUMENTS`).

Focus on **modern tech**, **concrete examples**, and **responsiveness**. Prefer
small, high-impact changes over a full redesign unless asked.

---

## Step 1: Discover the surface

1. Identify the stack (React, Next.js, Vue, Svelte, plain HTML/CSS, etc.).
2. Find design tokens / theme files, shared layout components, and global CSS.
3. If `$ARGUMENTS` names a page or component, start there. Otherwise, scan the
   main user-facing routes and list the worst offenders.
4. Note existing patterns — do **not** invent a parallel design system.

---

## Step 2: Audit (report before editing)

Produce a short audit with severity:

| Area | What to check |
|------|----------------|
| Responsiveness | Breakpoints, overflow, touch targets, viewport meta, stacked vs side-by-side layouts |
| Hierarchy | Brand/product name prominence, one job per section, clutter in first viewport |
| Typography | Readable scale, line-height, contrast; avoid generic default stacks when redesigning |
| Spacing | Consistent rhythm; cramped or uneven gaps |
| Interaction | Hover/focus/active states, loading feedback, disabled clarity |
| Accessibility | Contrast, labels, keyboard nav, reduced-motion |
| Motion | Purposeful transitions only; no decorative noise |

For each finding, include a **concrete example**:
- File + approximate location
- What is wrong (1 sentence)
- Suggested fix (1–2 sentences or a tiny code sketch)

---

## Step 3: Implement improvements

Apply changes in priority order: **accessibility → responsiveness → clarity → polish**.

### Responsiveness rules
- Mobile-first where the project already is; otherwise match existing breakpoint convention.
- No horizontal scroll on common phone widths (375–430px).
- Touch targets ≥ 44×44px for primary actions.
- Images/media scale with container; avoid fixed widths that break layouts.
- Test mentally at mobile, tablet, and desktop; call out anything that needs a real browser check.

### Modern tech (use what fits the repo)
Prefer patterns already in the project. When introducing something new, keep it minimal:
- CSS variables / design tokens for color, spacing, type
- Container queries or existing breakpoint utilities (Tailwind, etc.)
- Semantic HTML before ARIA overrides
- CSS transitions / View Transitions / Motion library only if already used or clearly justified

### Examples requirement
Every non-trivial change must show a **before → after** snippet or describe the
visual delta in one line so the user can review quickly.

### Cards and clutter
Do not add card chrome (borders, shadows, radii) unless interaction requires a
container. Remove decorative wrappers when they add no meaning.

---

## Step 4: Verify

1. Run the project's typecheck / lint if available.
2. Summarize:
   - Files changed
   - Top UX wins (3–5 bullets)
   - Remaining risks or follow-ups (responsive edge cases, a11y gaps)

## Rules

- Preserve brand and existing visual language unless asked to rebrand.
- Do not swap the whole component library mid-task.
- Prefer editing shared primitives over one-off page hacks when reuse is clear.
- If `$ARGUMENTS` is empty, improve the highest-traffic surface you can identify
  and say what you skipped.

---
paths:
  - "**/*.tsx"
  - "**/*.jsx"
  - "**/*.vue"
  - "**/*.svelte"
  - "**/*.css"
  - "**/*.scss"
  - "**/components/**"
  - "**/pages/**"
  - "**/views/**"
  - "**/layouts/**"
---

# Frontend

## Design tokens

- No magic color values (`#3b82f6`, `rgb(...)`) in component files. Use tokens/variables.
- No magic spacing values (`margin: 13px`). Use the spacing scale.
- Semantic color names only in components (`color: var(--color-primary)`, not `var(--blue-500)`).

## Accessibility

- Semantic HTML. `<button>` for actions, `<a>` for navigation — not `<div onClick>`.
- All interactive elements keyboard-navigable. Focus visible (don't `outline: none` without a replacement).
- Contrast ratio ≥ 4.5:1 for text, ≥ 3:1 for UI components and focus rings.
- Icon-only buttons need `aria-label`.
- Images need `alt` text (empty `alt=""` for decorative images is correct).
- Forms: `<label>` associated with every input. Error messages programmatically linked via `aria-describedby`.

## Performance

- Lazy-load components and routes not needed on first paint.
- Images: `loading="lazy"` for below-fold. Use `<picture>` or `srcset` for responsive images.
- No large library imports for single functions (`import _ from 'lodash'` → `import debounce from 'lodash/debounce'`).
- Memoize expensive derived values. Don't recompute on every render.

## State

- Local state first. Hoist only when two siblings need it.
- Derived state is not state — compute it from existing state rather than keeping it in sync.
- Don't put non-serializable values (functions, class instances) in global state.

## CSS

- No `!important`.
- No inline styles except for dynamic values that can't be expressed as classes.
- `z-index` values from the scale, not arbitrary numbers.

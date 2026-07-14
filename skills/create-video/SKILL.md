---
name: create-video
description: >
  Record a product demo video using Playwright (headed or headless with video
  on). Scripts a walkthrough with a visible fake cursor + click ripple, captures
  WebM/MP4 artifacts, and documents how to re-run. Triggers on "/create-video",
  "create video", "Playwright video", "record a demo", "demo recording".
argument-hint: "[optional: flow name or URL path to demo]"
disable-model-invocation: true
---

Create a **Playwright demo video** for the flow in `$ARGUMENTS` (or the primary
happy path if empty).

Demos must show a **visible fake cursor** that moves to each target and a
**click ripple / highlight** before the real interaction. Never use bare
`locator.click()` in demo specs — wrap interactions with the helpers below.

---

## Step 1: Prerequisites

1. Detect package manager and whether Playwright is installed.
2. If missing, propose install (do not silently add deps without confirmation):

```bash
npm init playwright@latest
# or: npx playwright install
```

3. Confirm a runnable local URL (e.g. `http://localhost:3000`) or accept a
   staging URL from the user / env.
4. Prefer the project's existing e2e folder (`e2e/`, `tests/e2e/`, `playwright/`).

---

## Step 2: Install the demo cursor helper

Copy the shared helper into the project (do not import across skill directories at
runtime from another skill — copy the file in):

```bash
mkdir -p e2e/helpers
cp skills/create-video/scripts/demo-cursor.ts e2e/helpers/demo-cursor.ts
# If running from a bootstrapped machine where the skill is symlinked:
# cp ~/.agents/skills/create-video/scripts/demo-cursor.ts e2e/helpers/demo-cursor.ts
```

Or print a starter demo that already wires the helper:

```bash
bash skills/create-video/scripts/scaffold-demo.sh <slug> [base-url]
```

### What the helper does

`installDemoCursor(page)` injects a small CSS/JS overlay that draws:
- a fake circular cursor (`#pw-demo-cursor`)
- a blue **ripple** at click coordinates
- an optional **highlight** outline around the target

Then, before every interaction:

1. Scroll target into view
2. Move the fake cursor to the element center (animated)
3. Show highlight + ripple
4. Perform the real Playwright `.click()` / `.fill()`

**Required API** (from `e2e/helpers/demo-cursor.ts`):

| Helper | Use instead of |
|--------|----------------|
| `installDemoCursor(page)` | — call once after first `goto` (also registers `addInitScript` for navigations) |
| `demoClick(page, locator)` | `locator.click()` |
| `demoFill(page, locator, value)` | `locator.click()` + `locator.fill(value)` |
| `demoMoveTo(page, locator)` | hover / narration without clicking |

---

## Step 3: Write the recording script

Create a focused spec, e.g. `e2e/demos/<slug>.demo.ts`:

Requirements:
- `video: 'on'` (and optionally `screenshot: 'on'`, `trace: 'on-first-retry'`)
- Realistic viewport (1280×720 or 1920×1080)
- **Fake cursor on every interaction** — use `demoClick` / `demoFill` / `demoMoveTo`
- Slow enough to be watchable (helper defaults ~320ms move + ~180ms ripple; adjust via options)
- Stable selectors (`getByRole`, `getByLabel`, `getByTestId`) — avoid brittle CSS
- Login via test credentials from env (`DEMO_USER`, `DEMO_PASSWORD`) — never hardcode secrets
- One linear narrative: land → key actions → success state
- Re-call `installDemoCursor(page)` after hard navigations if the overlay is missing

Example shape:

```typescript
import { test, expect } from '@playwright/test'
import { installDemoCursor, demoClick, demoFill } from '../helpers/demo-cursor'

test.use({
  video: 'on',
  viewport: { width: 1280, height: 720 },
})

test('demo: <flow name>', async ({ page }) => {
  await page.goto(process.env.DEMO_BASE_URL ?? 'http://localhost:3000')
  await installDemoCursor(page)

  await demoClick(page, page.getByRole('link', { name: 'Sign in' }))
  await demoFill(page, page.getByLabel('Email'), process.env.DEMO_USER ?? '')
  await demoFill(page, page.getByLabel('Password'), process.env.DEMO_PASSWORD ?? '')
  await demoClick(page, page.getByRole('button', { name: 'Sign in' }))

  await expect(page.getByRole('heading', { name: 'Dashboard' })).toBeVisible()
})
```

If the repo uses a Playwright config, set `outputDir` (e.g. `test-results/demos`)
and document where videos land (`video.webm` under the test output folder).

### Interaction rules (mandatory)

- **Before each click**: move fake cursor → ripple/highlight → then `.click()`
- Do **not** call `locator.click()` directly in demo specs
- Prefer `demoFill` for inputs so focus is visibly clicked first
- Keep `pointer-events: none` on the overlay (helper already does) so it never blocks the real click
- If a step is keyboard-only, still `demoMoveTo` the focused field so viewers see where attention is

---

## Step 4: Record

1. Start the app if needed.
2. Run only the demo spec:

```bash
npx playwright test e2e/demos/<slug>.demo.ts --headed
```

Use headed mode for nicer demos when a display is available; headless still
produces video when `video: 'on'`.

3. Watch the recording: confirm the fake cursor travels and ripples are visible.
4. Locate the `.webm` (or configured format) artifact.
5. Optionally convert with ffmpeg if the user wants MP4:

```bash
ffmpeg -i input.webm -c:v libx264 -pix_fmt yuv420p demo.mp4
```

Only run ffmpeg if installed; otherwise ship WebM and note the command.

---

## Step 5: Document

Add or update a short companion markdown next to the spec or under `docs/`:

`docs/demos/<slug>.md`

Include:
- What the video shows
- That the recording uses the fake cursor + ripple helper
- How to re-record (commands + env vars)
- Selector assumptions / test IDs required
- Path to the latest artifact (or `test-results/...` pattern)

---

## Step 6: Deliver

Report:
- Spec path + helper path (`e2e/helpers/demo-cursor.ts`)
- Video artifact path(s)
- Duration / resolution if known
- Confirmation that cursor motion + ripples appear in the recording
- Gaps (flaky steps, missing seed data)

## Rules

- Prefer reusing existing Playwright config over a one-off parallel setup.
- Always ship the cursor helper with the demo — demos without a visible cursor are incomplete.
- Do not commit large binary videos unless the repo already stores demo media;
  otherwise gitignore `test-results/` / `playwright-report/` and document locally.
- Keep the demo under ~2–3 minutes of narrative; split longer tours into multiple specs.
- Never record real production credentials or customer PII.

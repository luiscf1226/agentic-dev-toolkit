---
name: create-video
description: >
  Record a product demo video using Playwright (headed or headless with video
  on). Scripts a walkthrough, captures WebM/MP4 artifacts, and documents how to
  re-run. Triggers on "/create-video", "create video", "Playwright video",
  "record a demo", "demo recording".
argument-hint: "[optional: flow name or URL path to demo]"
disable-model-invocation: true
---

Create a **Playwright demo video** for the flow in `$ARGUMENTS` (or the primary
happy path if empty).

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

## Step 2: Write the recording script

Create a focused spec, e.g. `e2e/demos/<slug>.demo.ts`:

Requirements:
- `video: 'on'` (and optionally `screenshot: 'on'`, `trace: 'on-first-retry'`)
- Realistic viewport (1280×720 or 1920×1080)
- Slow enough to be watchable: `slowMo` via launch options **or** explicit
  `waitForTimeout` sparingly + waits for UI ready states
- Stable selectors (`getByRole`, `getByLabel`, `getByTestId`) — avoid brittle CSS
- Login via test credentials from env (`DEMO_USER`, `DEMO_PASSWORD`) — never hardcode secrets
- One linear narrative: land → key actions → success state

Example shape:

```typescript
import { test } from '@playwright/test'

test.use({
  video: 'on',
  viewport: { width: 1280, height: 720 },
})

test('demo: <flow name>', async ({ page }) => {
  await page.goto(process.env.DEMO_BASE_URL ?? 'http://localhost:3000')
  // ... walkthrough steps with expect() on visible outcomes
})
```

If the repo uses a Playwright config, set `outputDir` (e.g. `test-results/demos`)
and document where videos land (`video.webm` under the test output folder).

---

## Step 3: Record

1. Start the app if needed.
2. Run only the demo spec:

```bash
npx playwright test e2e/demos/<slug>.demo.ts --headed
```

Use headed mode for nicer demos when a display is available; headless still
produces video when `video: 'on'`.

3. Locate the `.webm` (or configured format) artifact.
4. Optionally convert with ffmpeg if the user wants MP4:

```bash
ffmpeg -i input.webm -c:v libx264 -pix_fmt yuv420p demo.mp4
```

Only run ffmpeg if installed; otherwise ship WebM and note the command.

---

## Step 4: Document

Add or update a short companion markdown next to the spec or under `docs/`:

`docs/demos/<slug>.md`

Include:
- What the video shows
- How to re-record (commands + env vars)
- Selector assumptions / test IDs required
- Path to the latest artifact (or `test-results/...` pattern)

---

## Step 5: Deliver

Report:
- Spec path
- Video artifact path(s)
- Duration / resolution if known
- Gaps (flaky steps, missing seed data)

## Rules

- Prefer reusing existing Playwright config over a one-off parallel setup.
- Do not commit large binary videos unless the repo already stores demo media;
  otherwise gitignore `test-results/` / `playwright-report/` and document locally.
- Keep the demo under ~2–3 minutes of narrative; split longer tours into multiple specs.
- Never record real production credentials or customer PII.

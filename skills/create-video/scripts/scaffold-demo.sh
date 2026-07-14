#!/usr/bin/env bash
# scaffold-demo.sh — print a Playwright demo-test scaffold for a given slug.
# Usage: bash skills/create-video/scripts/scaffold-demo.sh <slug> [base-url]

set -euo pipefail

SLUG="${1:-demo-flow}"
BASE_URL="${2:-http://localhost:3000}"
SAFE_SLUG="$(printf '%s' "$SLUG" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9-]/-/g')"

cat <<EOF
import { test, expect } from '@playwright/test'

test.use({
  video: 'on',
  viewport: { width: 1280, height: 720 },
})

test('demo: ${SAFE_SLUG}', async ({ page }) => {
  const base = process.env.DEMO_BASE_URL ?? '${BASE_URL}'
  await page.goto(base)

  // Replace with real walkthrough steps.
  await expect(page).toHaveTitle(/.+/)

  // Example:
  // await page.getByRole('link', { name: 'Sign in' }).click()
  // await page.getByLabel('Email').fill(process.env.DEMO_USER ?? '')
  // await page.getByLabel('Password').fill(process.env.DEMO_PASSWORD ?? '')
  // await page.getByRole('button', { name: 'Sign in' }).click()
  // await expect(page.getByRole('heading', { name: 'Dashboard' })).toBeVisible()
})
EOF

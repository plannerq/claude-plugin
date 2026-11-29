// Template for /plannerq:e2e-init: the one @smoke test. Signed in through the setup project's storage state.
import { test, expect } from '@playwright/test'

test('signed-in user sees the home page @smoke', async ({ page }) => {
  await page.goto('/')
  // Something only signed-in users see, found by role or label (read it from the code or the screen).
  await expect(page.getByRole('<role>', { name: '<name>' })).toBeVisible()
})

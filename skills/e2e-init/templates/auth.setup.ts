// Template for /plannerq:e2e-init: e2e/auth.setup.ts. Fill in the recipe from references/login.md.
import { test as setup, expect } from '@playwright/test'
import { requireEnv } from './env'

const ROLES = ['<role>'] as const

for (const role of ROLES) {
  setup(`sign in as ${role}`, async ({ page }) => {
    const [email] = requireEnv([`E2E_${role.toUpperCase()}_EMAIL`])
    // 1. Sign in as `email` with the recipe for the auth provider (Clerk, Supabase Auth, Auth.js, plain form).
    // 2. Select the role's organisation or workspace, if the app has them.
    // 3. Wait for something only signed-in users see:
    await expect(page.getByRole('<role>', { name: '<name>' })).toBeVisible()
    // 4. Save the state for the tests.
    await page.context().storageState({ path: `playwright/.auth/${role}.json` })
  })
}

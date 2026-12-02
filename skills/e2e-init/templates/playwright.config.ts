// Template for /plannerq:e2e-init. Adapt names, paths, the dev command and the markers to the project.
import { defineConfig, devices } from '@playwright/test'
import dotenv from 'dotenv'

// Test values only. This file must set every variable the app needs, so nothing falls back to a
// production env file. Values never go in this config or in the repository.
dotenv.config({ path: '.env.e2e.local', quiet: true })

// Strings that only production has (not secrets): the production host, the production database's
// project ref or host. Agreed with the team when the setup was made.
const PRODUCTION_MARKERS = ['<app.example.com>', '<production database ref>']

// Variables the test run needs. A missing one stops the run with its name (never its value).
const REQUIRED = ['<DATABASE_OR_AUTH_URL_VARIABLE>', '<AUTH_KEY_VARIABLE>']

// One ID per run, shared by every worker (they inherit it): test data names start with e2e-<run id>-.
// CI sets it from its run number.
process.env.E2E_RUN_ID ??= `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}`

const PORT = Number(process.env.E2E_PORT ?? 3100)
const baseURL = process.env.E2E_BASE_URL ?? `http://localhost:${PORT}`
const isLocal = new URL(baseURL).hostname === 'localhost'

const missing = REQUIRED.filter((name) => !process.env[name])
if (missing.length) {
  throw new Error(`e2e: set these variables for the test run: ${missing.join(', ')}`)
}
for (const value of [baseURL, ...REQUIRED.map((name) => process.env[name] ?? '')]) {
  const marker = PRODUCTION_MARKERS.find((m) => value.includes(m))
  if (marker) throw new Error(`e2e: refusing to run against production (matches "${marker}")`)
}

export default defineConfig({
  testDir: './e2e',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  // Retries only in CI. A test that passes only on a retry is flaky: fix it or file a bug, never raise this.
  retries: process.env.CI ? 2 : 0,
  reporter: [['html', { open: 'never' }]],
  use: {
    baseURL,
    trace: 'on-first-retry',
  },
  projects: [
    { name: 'setup', testMatch: /.*\.setup\.ts/ },
    {
      name: 'chromium',
      use: { ...devices['Desktop Chrome'], storageState: 'playwright/.auth/<role>.json' },
      dependencies: ['setup'],
    },
  ],
  // Its own port and never reused: a dev server already running may use production data.
  webServer: isLocal
    ? {
        command: `<pnpm dev> --port ${PORT}`,
        // The server counts as up once this page answers 200-403. A page that needs no sign-in: an auth
        // middleware answers a signed-out request for a protected page with an error (Clerk's protect()
        // gives 404), which Playwright reads as "not up yet" until the timeout.
        url: `${baseURL}<page that needs no sign-in, e.g. /sign-in>`,
        reuseExistingServer: false,
        timeout: 180_000,
      }
    : undefined,
})

// Template for /plannerq:e2e-init. Adapt names, paths, the dev command and the markers to the project.
import { existsSync, readFileSync } from 'node:fs'
import { defineConfig, devices } from '@playwright/test'
import dotenv from 'dotenv'

// Test values only. This file must set every variable the app needs, so nothing falls back to a
// production env file. Values never go in this config or in the repository.
dotenv.config({ path: '.env.e2e.local', quiet: true })

// The env files the dev server (and libraries such as @clerk/testing) read for anything not set.
// They can hold another environment's values, so every name in them that the test run doesn't set
// is emptied here: an empty value counts as set, so nothing is filled in from them. Only names are
// read; values are never printed. Use the framework's list (this one is Next.js's and Vite's).
// A library that fails on an empty value (e.g. Clerk on CLERK_API_URL) gets that name in the test
// env file instead.
const FALLBACK_ENV_FILES = ['.env', '.env.local', '.env.development', '.env.development.local']
for (const file of FALLBACK_ENV_FILES.filter((f) => existsSync(f))) {
  for (const line of readFileSync(file, 'utf8').split(/\r?\n/)) {
    const name = /^\s*(?:export\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*=/.exec(line)?.[1]
    if (name && process.env[name] === undefined) process.env[name] = ''
  }
}

// Strings that only production has (not secrets): the production host, the production database's
// project ref or host, and production key prefixes (with Clerk: 'pk_live_', 'sk_live_'). Agreed
// with the team when the setup was made.
const PRODUCTION_MARKERS = ['<app.example.com>', '<production database ref>']

// Variables the test run needs, including the auth provider's keys (with Clerk: the publishable key
// under the name the app reads, and CLERK_SECRET_KEY). A missing one stops the run with its name
// (never its value).
const REQUIRED = ['<DATABASE_OR_AUTH_URL_VARIABLE>', '<AUTH_KEY_VARIABLE>']

// One ID per run, shared by every worker (they inherit it): test data names start with e2e-<run id>-.
// CI sets it from its run number.
process.env.E2E_RUN_ID ??= `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}`

// Where the tests point. For a local URL the dev server starts on that URL's own port: one setting,
// so the server and the tests can't use different ports.
const baseURL = process.env.E2E_BASE_URL || 'http://localhost:3100'
const base = new URL(baseURL)
const isLocal = ['localhost', '127.0.0.1', '[::1]'].includes(base.hostname)
const PORT = Number(base.port || (base.protocol === 'https:' ? 443 : 80))

// A dev server (next dev, vite…) compiles each route on its first visit, 20-30 s on a larger app: that
// eats Playwright's defaults (30 s per test, 5 s per assertion), and several workers make one dev server
// compile several routes at once until page loads time out. So with the dev server: one worker, 60 s
// per test, 120 s for the login setup (it opens the first pages), 10 s per assertion. Against a built
// app or a deployed URL the defaults fit. Not a cover for slow or flaky tests: see the flaky rule.
const devServer = isLocal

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
  workers: devServer ? 1 : undefined,
  timeout: devServer ? 60_000 : undefined,
  expect: { timeout: devServer ? 10_000 : undefined },
  forbidOnly: !!process.env.CI,
  // Retries only in CI. A test that passes only on a retry is flaky: fix it or file a bug, never raise this.
  retries: process.env.CI ? 2 : 0,
  reporter: [['html', { open: 'never' }]],
  use: {
    baseURL,
    trace: 'on-first-retry',
  },
  projects: [
    { name: 'setup', testMatch: /.*\.setup\.ts/, timeout: devServer ? 120_000 : undefined },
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
        url: `${base.origin}<page that needs no sign-in, e.g. /sign-in>`,
        reuseExistingServer: false,
        timeout: 180_000,
      }
    : undefined,
})

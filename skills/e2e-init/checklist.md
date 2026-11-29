# A good Playwright setup

Setup mode builds every item; check mode reports each one as **present**, **missing** or **risky** (it exists but can do harm or mislead), with the file and line.

## Environment

1. **Safe environment.** Tests run against an environment that is not production and shares no production data: database, auth instance, storage, email or payment services.
   - Risky: a base URL or env file that can point at production; a local dev server whose env uses the hosted production database.
2. **Production guard.** The config refuses to run when the base URL or the database or auth URL contains a production marker (the production host, the production database's project ref or host).
   - Risky: no guard, or a guard that checks only the base URL while the app's data comes from another variable.
3. **No production fallback.** Every variable the app needs for the test run is set for it (test env file or CI secrets), so nothing falls back to a production env file. The config lists them and fails when one is missing.
4. **Own dev server.** With `webServer`, the dev server runs on its own port with the test values, and `reuseExistingServer` is `false`.
   - Risky: `reuseExistingServer: true` (or `!process.env.CI`) on the normal dev port, which reuses a dev server that may use production data.

## Config

5. **Base URL from an environment variable** (e.g. `E2E_BASE_URL`), with the local URL as the default.
6. **`webServer`** when tests run locally: the dev command, the URL to wait for, a timeout long enough for the first build.
7. **Retries in CI only:** `retries: process.env.CI ? 2 : 0`.
   - Risky: retries locally, which hide flaky tests.
8. **Trace on first retry:** `trace: 'on-first-retry'`.
9. **HTML report:** `reporter: [['html', { open: 'never' }]]` (plus a CI-friendly reporter in CI if wanted).
10. **`forbidOnly` in CI**, so a stray `test.only` fails the run.

## Files and scripts

11. **Test folder** set as `testDir`, holding the specs, the login setup and the conventions doc.
12. **Scripts:** `test:e2e` runs Playwright; `test:e2e:smoke` runs `--grep @smoke`.
13. **Browsers** installed for the projects in the config (Chromium by default).
14. **`.gitignore`:** `playwright/.auth/`, `test-results/`, `playwright-report/`, `blob-report/`, and the test env file.
   - Risky: storage state or the test env file not ignored.

## Login

15. **Setup project** that signs in once per role and saves `playwright/.auth/<role>.json`; test projects depend on it.
16. **Credentials only from environment variables**, read by names agreed with the team; a missing variable fails with its name, never a value.
   - Risky: passwords, tokens or keys in a file in the repository, in the config, or printed in logs.
17. **Recipe fits the auth provider** (Clerk testing tokens, Supabase Auth, Auth.js, plain form), and the setup selects the role's organisation or workspace where the app has them.

## Tests and conventions

18. **Conventions doc** (`e2e/README.md` or the docs/dev testing page): how to run, which environment, locators, tags, fixtures, page objects, no fixed waits.
19. **Locators** by role and label first, `data-testid` second; no CSS or XPath chains.
    - Risky: specs full of CSS chains.
20. **No fixed waits:** no `waitForTimeout`; web-first assertions.
21. **Tags:** `@smoke` for the quick check, `@regression` for automated test cases.
22. **One passing `@smoke` test:** open the app signed in and see the home page.

## Profile

23. **Profile entries:** the e2e command, the test folder, the test environment, the base URL variable and the test accounts as **variable names only**.
    - Risky: a value (password, key, token) in the profile.

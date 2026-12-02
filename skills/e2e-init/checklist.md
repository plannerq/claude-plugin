# A good Playwright setup

Setup mode builds every item; check mode reports each one as **present**, **missing** or **risky** (it exists but can do harm or mislead), with the file and line.

## Environment

1. **Safe environment.** Tests run against an environment that is not production and shares no production data: database, auth instance, storage, email or payment services.
   - Risky: a base URL or env file that can point at production; a local dev server whose env uses the hosted production database.
   - Risky: the test database is behind the repository's migrations (the gate's read-only check, step 3.8, names the missing ones).
2. **Production guard.** The config refuses to run when the base URL or the database or auth URL contains a production marker (the production host, the production database's project ref or host).
   - Risky: no guard, or a guard that checks only the base URL while the app's data comes from another variable.
3. **No production fallback.** Every variable the app needs for the test run is set for it (test env file or CI secrets), so nothing falls back to a production env file. The config lists them (the auth provider's keys too) and fails when one is missing, and it empties every name in the framework's env files (`.env`, `.env.local`, …) that the test run doesn't set.
   - Risky: env files whose names the config doesn't empty; with Clerk, `clerkSetup()` with its defaults, which fills missing values from `.env.local` and `.env` (use `clerkSetup({ dotenv: false, publishableKey, secretKey })`).
4. **Own dev server.** With `webServer`, the dev server runs on its own port with the test values, and `reuseExistingServer` is `false`.
   - Risky: `reuseExistingServer: true` (or `!process.env.CI`) on the normal dev port, which reuses a dev server that may use production data.

## Config

5. **Base URL from an environment variable** (e.g. `E2E_BASE_URL`), with the local URL as the default.
6. **`webServer`** when tests run locally: the dev command, the URL to wait for (a page that needs no sign-in, e.g. the sign-in page), a timeout long enough for the first build. With a dev server that compiles routes on their first visit (`next dev`, Vite…): one worker, 60 s per test, 120 s for the login setup and 10 s per assertion, with the reason in a comment.
   - Risky: Playwright's default timeouts (30 s per test, 5 s per assertion) or several workers against such a dev server: the first visit to a route runs into the timeout, so tests fail for the wrong reason.
   - Risky: a server port set apart from the base URL (e.g. its own `E2E_PORT` variable or default), so the server can start on one port while the tests use another; a local base URL (`127.0.0.1`) the config doesn't count as local, so it starts no server of its own and tests whatever already runs there.
   - Risky: a `url` whose page needs a sign-in (often the bare base URL). An auth middleware answers the signed-out request with an error (Clerk's `protect()` gives 404), which Playwright reads as "not up yet", so every run times out.
7. **Retries in CI only:** `retries: process.env.CI ? 2 : 0`.
   - Risky: retries locally, which hide flaky tests.
8. **Trace on first retry:** `trace: 'on-first-retry'`.
9. **HTML report:** `reporter: [['html', { open: 'never' }]]` (plus a CI-friendly reporter in CI if wanted).
10. **`forbidOnly` in CI**, so a stray `test.only` fails the run.

## Files and scripts

11. **Test folder** set as `testDir`, holding the specs, the login setup and the conventions doc.
12. **Scripts:** `test:e2e` runs Playwright; `test:e2e:smoke` runs `--grep @smoke`.
13. **Browsers** installed for the projects in the config (Chromium by default). Check with `playwright install --dry-run`, never by installing: every install also deletes the cached builds no Playwright installation references any more.
14. **`.gitignore`:** `**/playwright/.auth/`, `test-results/`, `playwright-report/`, `blob-report/`, and the test env file; `git check-ignore -v` prints each saved session file and the test env file.
   - Risky: storage state or the test env file not ignored, e.g. `playwright/.auth/` in the repository root's `.gitignore` while the app is in a package folder (a pattern with a slash in the middle matches only next to its `.gitignore`).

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

## Test data

23. **Helpers that create and remove their own records** (`e2e/fixtures.ts` or similar), through the app's API or the test environment's database client.
24. **Unique names per run:** a run ID set once per run (`E2E_RUN_ID`, from the CI run number in CI) in every name the tests create.
25. **Cleanup deletes only what was created:** the IDs the fixture recorded, never a search by name or prefix.
    - Risky: cleanup or a "reset" that deletes by name pattern, truncates tables or runs a seed or reset script.
    - Risky: a secret or service role key sent with Playwright's `request` (`page.request` or the `request` fixture) instead of Node's `fetch` (Supabase refuses it from a browser user agent, so records stay behind), or a Supabase `sb_secret_…` key in an `Authorization` header; a failed cleanup that only goes into the test's annotations and isn't printed in the run's output.
26. **Shared environment respected:** where people use the environment too, tests touch only their own records and don't expect empty lists or exact counts.

## Flaky tests

27. **Flaky rule in the conventions:** retries only in CI, a test that passes only on a retry counts as flaky, flaky tests are fixed or filed as bugs.
    - Risky: `retries` above 2, retries locally, or `test.skip`/`test.fixme` on tests that fail now and then with no bug filed.

## CI

28. **Workflow on pull requests** (GitHub Actions, or the same steps in the repository's CI) running `@smoke` (or `@regression` when quick), skipping pull requests from forks, on a runner pinned to an Ubuntu version the installed Playwright supports (`runs-on: ubuntu-24.04`; SKILL.md step 10.4 prints the supported versions).
    - Risky: `ubuntu-latest` (it moves to versions Playwright doesn't support yet, and installing Chromium then fails), or a pinned version newer than the installed Playwright supports.
29. **Browsers cached** by Playwright version; only the system packages installed when the cache hits.
30. **Variables from the CI's secrets, by name.** The workflow holds names only; every variable the app needs is set, so nothing falls back to a committed env file with production values.
    - Risky: a value in the workflow file, or a committed env file with production values that the CI run falls back to.
31. **Report and traces uploaded on failure** as artifacts.

## Profile

32. **Profile entries:** the e2e command, the test folder, the test environment, the base URL variable and the test accounts as **variable names only**.
    - Risky: a value (password, key, token) in the profile.

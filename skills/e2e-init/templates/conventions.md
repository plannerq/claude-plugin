# End-to-end tests

Playwright tests for <app>. Set up with `/plannerq:e2e-init`; test cases are automated with `/plannerq:e2e`.

## Running

- Environment: **<test environment>** (<why it is safe: e.g. its own database and auth instance>). Never production: the config refuses to run when it finds a production marker.
- Variables: set in `<test env file>` (git-ignored) or the shell: `<E2E_BASE_URL>`, <login variable names>, <app variables the test run needs>. Names only here; ask the team for values.
- All tests: `<e2e command>`. Quick check: `<smoke command>`.
- Report: `npx playwright show-report`. Traces are kept on the first retry (CI only).

## Writing tests

- **Locators:** by role and label first (`getByRole`, `getByLabel`, `getByText`), `data-testid` second. No CSS or XPath chains.
- **Tags:** `@smoke` for the quick check that the app works; `@regression` for automated test cases. Put the case ID in the title: `test('PLN-40 member exports an empty project @regression', …)`.
- **Signed in:** the `setup` project signs in once per role and saves `playwright/.auth/<role>.json`. Pick a role with `test.use({ storageState: 'playwright/.auth/<role>.json' })` or a fixture.
- **Fixtures** for signed-in pages and test data that several specs need.
- **Page objects** only when several specs use the same page.
- **No fixed waits:** no `waitForTimeout`. Web-first assertions (`await expect(…).toBeVisible()`) wait by themselves.

## Test data

- Each test creates the data it needs with the helpers in `e2e/fixtures.ts` and doesn't depend on another test's order or leftovers.
- Names come from `uniqueName()`: `e2e-<run id>-…`. The run ID is set once per run, so parallel runs and reruns never collide.
- The fixture removes what the test created, after the test. Never delete records by name, by prefix or "all of a kind": only the IDs the fixture recorded.
- <If people share the environment:> People use **<test environment>** too. Tests touch only their own records, never expect a list to be empty or a given number of rows, and find their records by name.
- Leftovers from a crashed run start with `e2e-`; ask before removing them.

## Flaky tests

- Retries happen only in CI (`retries: process.env.CI ? 2 : 0`). Locally a test runs once.
- A test that passes only on a retry is **flaky**, even when the run is green; the report marks it.
- Flaky tests are fixed, or filed as bugs with the test name and the trace. Never hide them by raising the retries, adding waits or skipping them.

## CI

- <.github/workflows/e2e.yml> runs `<smoke command>` on every pull request (pull requests from forks are skipped: they get no secrets).
- Its variables come from the repository's secrets, by the names above. On failure, the HTML report and traces are uploaded as the `playwright-report` artifact.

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
- Each test creates the data it needs and doesn't depend on another test's order or leftovers.

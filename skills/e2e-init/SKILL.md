---
name: e2e-init
description: Sets up Playwright end-to-end tests for a PlannerQ project safely. It picks a test environment that is not production and shares no production data (and stops if there is none), proposes the config, test folder, scripts, browsers and .gitignore entries for approval, adds a login setup per role (Clerk, Supabase Auth, Auth.js or a plain form) with credentials only from agreed environment variables, writes the conventions and one @smoke test, runs it until it passes and updates the profile with variable names only. On a project that already has Playwright it checks the setup item by item and fixes only what the person picks. Use when asked to set up Playwright, e2e or end-to-end tests, or to check an existing Playwright setup, in a PlannerQ project.
argument-hint: "[item ID for the decision comment, or notes, e.g. \"roles admin and member\"]"
---

# PlannerQ: set up Playwright end-to-end tests

Input: $ARGUMENTS (an item ID to record the environment decision on, or notes such as the roles to sign in as; may be empty).

The result is a Playwright setup that `/plannerq:e2e` can build on: a config, a login setup per role, conventions, one passing `@smoke` test, and a profile that names the e2e command, the test folder and the login variables.

**Read `${CLAUDE_SKILL_DIR}/checklist.md` first.** It is the list of what a good setup has. Setup mode builds every item on it; check mode reports on each one.

## Rules for the whole run

- **Ask before every change:** each file you add or change (show it first), each package you install, and each write to PlannerQ. One yes for the proposal in step 4 covers the files it lists; anything not in it needs its own yes.
- **Never production.** No test, setup, seed or install step runs against production or against anything that shares production data. The environment gate (step 3) comes before any change.
- **Secrets are names only.** Credentials come only from environment variables whose **names** the person agrees. Never print, log, write or commit a value: not in files, not in commands you show, not in PlannerQ. Don't read env files or run `env`/`printenv`; to check that variables are set, run a command that prints only the names that are missing (step 7).
- **Stay in setup.** Don't write tests for stories or test cases here; that is `/plannerq:e2e`. Don't change app code, except where a login recipe needs it and the person agrees.

## 1. Start

1. **Project.** Call `get_project_context` with `repo_url` from `git remote get-url origin`: the link set in PlannerQ is the source of truth. Only if no project is linked to this repository (or it has no remote), use the `project` from `.plannerq.json` at the repository root. If the repository is linked and `.plannerq.json` names a different project, use the linked one and tell the person the file is out of date (offer to delete it). If neither finds a project, call `list_projects` and ask which project this repository belongs to; recommend that a workspace admin links the repository in the project's settings in PlannerQ (GitHub).
2. **Not connected?** If the PlannerQ tools are missing or ask for a login, tell the person: run `/mcp`, pick `plugin:plannerq:plannerq`, choose Authenticate, then run this command again. Stop.
3. **Profile.** Take the stack, environments, commands (install, dev, e2e), test accounts and conventions from the profile. If it is missing or clearly out of date, say so and suggest `/plannerq:profile` first; go on only if the person says so.
4. **Read the repository** (read only):
   - **Manifest and package manager:** `package.json` (scripts, dependencies, `packageManager`), lock file, workspaces. In a monorepo the setup goes in the package that holds the app.
   - **Framework and dev server:** Next.js, Vite, Remix, SvelteKit, Nuxt, Angular, Rails, Django…: the dev command and its port.
   - **Existing test setup:** `playwright.config.*`, `@playwright/test` in the manifest, test folders (`e2e/`, `tests/`), `cypress.config.*`, `wdio.conf.*`, other e2e runners.
   - **Auth provider:** `@clerk/*`, `@supabase/supabase-js` with `auth` calls, `next-auth` / `@auth/*`, or the app's own sign-in form. Note the sign-in route, the first signed-in page, and whether users belong to organisations or workspaces.
   - **Deploy and env config:** `vercel.json`, `netlify.toml`, CI files, `.env.example` (names only), and which env file the dev server reads, so you know what a variable that isn't set falls back to.

## 2. Existing setup?

- **Another e2e framework** (Cypress, WebdriverIO, TestCafe, Nightwatch…) is set up: say which and where, say that PlannerQ's e2e skills use Playwright, and **stop**. Don't propose a migration unless the person asks.
- **Playwright is installed but has no config and no tests:** this is a new setup; go on with step 3.
- **Playwright has a config or tests:** switch to **check mode**:
  1. Do step 3 (the gate) first. If the config's environment is unsafe, report that as the first **risky** item.
  2. Go through `${CLAUDE_SKILL_DIR}/checklist.md` and report every item in one table: **item · present / missing / risky · where (file and line) · why**. Risky means it exists but can do harm or mislead (e.g. retries everywhere hide flaky tests, a base URL that can point at production, credentials in a file, a reused dev server that uses production data).
  3. Ask which items to fix. Fix **only** those, each shown before it is written, following steps 4–8 for that item. Leave the rest exactly as it is.
  4. Finish with step 9.

## 3. Environment: the gate

Nothing else happens until there is a safe environment.

1. List the profile's environments by name, URL and purpose, and the database and auth service each uses as far as the profile and config tell.
2. Ask which one the tests will run against, recommending the safest.
3. **Refuse** an environment that:
   - is production, or deploys from the default branch with no separate data;
   - **shares production data**: a local dev server whose env points at the hosted production database, auth instance or storage counts, even though its URL is `localhost`;
   - falls back to production when a variable isn't set (e.g. the dev server reads a production env file for anything the test env file doesn't set), unless the setup sets every one of those variables for the test run;
   - the profile doesn't describe well enough to tell. Ask; don't guess.
4. **No safe environment:** stop **without changing any file**. Say which environments you looked at and why each is unsafe, and give the options:
   - **Local database:** the framework's or provider's local stack (e.g. `supabase start`, a Docker Postgres) with a test auth instance.
   - **Separate test project:** a second hosted database or auth project used only for tests (a free tier is often enough), with its own env file.
   - **Preview deployments with a test database:** each preview gets a database branch or a test database, never production's.
   Offer to record the choice (below). Then stop: the person sets the environment up, adds it to the profile, and runs this skill again.
5. **Record the decision** (the chosen environment, or the options given): as a comment on the item named in the input (`add_comment` after showing it), or, with no item, in the summary. Name the item by ID and title.
6. **Production markers.** Agree with the person one or more strings that only production has: the production host (e.g. `app.example.com`) and, for a hosted database, its project ref or host. They aren't secrets. The config refuses to run when the base URL or the database or auth URL contains one of them (`${CLAUDE_SKILL_DIR}/templates/playwright.config.ts`).

## 4. Proposal

Show **one plan** and wait for a yes. Use the templates in this skill's `templates` folder (`playwright.config.ts`, `env.ts`, `auth.setup.ts`, `smoke.spec.ts`, `conventions.md`), adapted to the stack, the package manager and the project's style (TypeScript or JavaScript, formatter settings):

- **`playwright.config.*`** in the app's package:
  - base URL from an environment variable (the profile's name, e.g. `E2E_BASE_URL`), with the local URL as the default;
  - `webServer` when testing locally: the dev command on its own port (so a normal dev server that may use production data is never reused), `reuseExistingServer: false`, and the test env file loaded so the server gets the test values;
  - the production guard (step 3.6) and the list of variables that must be set;
  - `retries` in CI only, `trace: 'on-first-retry'`, the HTML reporter (`open: 'never'`);
  - a `setup` project for login and the test projects depending on it.
- **The test folder** (e.g. `e2e/`), with `e2e/env.ts` (`requireEnv`), `e2e/auth.setup.ts` and `e2e/smoke.spec.ts`.
- **Scripts** in the manifest: `test:e2e` (`playwright test`), and `test:e2e:smoke` (`playwright test --grep @smoke`). Keep an existing `test:e2e` script if it already runs Playwright.
- **Packages**, if missing: `@playwright/test` (dev), the login recipe's package (e.g. `@clerk/testing`), and `dotenv` if the config loads an env file and the Node version has no `process.loadEnvFile`. Say the install command.
- **Browsers:** Chromium only by default (`playwright install chromium`; add `--with-deps` on Linux CI). More browsers only if the person asks.
- **`.gitignore`:** `playwright/.auth/`, `test-results/`, `playwright-report/`, `blob-report/`, and the test env file if it isn't ignored yet.
- **Login:** the recipe (step 5), the roles and the **names** of their variables.
- **Conventions doc** (step 6) and **the smoke test** (step 7).
- **Not touched:** say what stays as it is (existing scripts, app code, CI).

## 5. Login

Read `${CLAUDE_SKILL_DIR}/references/login.md` and pick the recipe for the auth provider found in step 1: **Clerk**, **Supabase Auth**, **Auth.js / NextAuth**, or a **plain form**. If none fits, say so and propose the plain form recipe against the app's sign-in page.

- A `setup` project signs in **once per role** and saves the storage state to `playwright/.auth/<role>.json` (git-ignored). Tests pick a role with `test.use({ storageState: 'playwright/.auth/<role>.json' })` or a fixture.
- **Roles:** from the profile's test accounts, or ask (e.g. `admin`, `member`). One role is enough for the smoke test.
- **Variable names:** agree them with the person, preferring the profile's names (e.g. `E2E_USER_EMAIL`, `E2E_USER_PASSWORD`). The setup reads them with a helper that fails with the **names** of the missing variables and never their values (`requireEnv` from `${CLAUDE_SKILL_DIR}/templates/env.ts`).
- If the app has organisations or workspaces, the setup selects the role's one before saving the state, as the recipe says.

## 6. Conventions

Write a short `e2e/README.md` from `${CLAUDE_SKILL_DIR}/templates/conventions.md`, or add the same content to the project's testing page in docs/dev if there is one (ask which). It covers: how to run the tests and which environment they use, locators by role and label first and `data-testid` second (no CSS chains), the tags `@smoke` and `@regression`, fixtures for signed-in pages, page objects only when several specs use a page, and no fixed waits.

## 7. Smoke test

1. Write one `@smoke` test from `${CLAUDE_SKILL_DIR}/templates/smoke.spec.ts`: open the app signed in as one role and see the home page (an element found by role or label that only signed-in users see).
2. **Check the variables before running.** Run a command that loads the test env file the way the config does and prints only the **names** of the agreed variables that are missing, e.g. `node -e "require('dotenv').config({ path: '<file>', quiet: true }); for (const n of [<names>]) if (!process.env[n]) console.log(n)"`. If any is missing, **name each one and stop**: say where to set it (the test env file or the shell) and to run the skill again. Never print a value.
3. **Install browsers** if needed (after the yes from step 4).
4. **Run** `test:e2e:smoke`. Read the result from the report: passed, failed, flaky (passed only on a retry) or skipped.
5. **Fix until it passes:** the config, the login setup and the test, never by weakening the assertion or by pointing at another environment. If the failure is outside the setup (the environment is paused or down, a test account doesn't exist, the app is broken), say what you found and stop.
6. **Report the result exactly**, with the failing step and error when it didn't pass.

## 8. Profile and docs (ask first)

1. **Profile:** draft the changes: the e2e command (e.g. `pnpm --filter <app> test:e2e`, and the smoke script), the test folder, the environment tests use, the base URL variable, and the test accounts as **variable names only** (`E2E_ADMIN_EMAIL` / `E2E_ADMIN_PASSWORD`: admin of …). Write the current and the new profile to two files in a temporary folder outside the repository, show `diff -u`, and after a yes save with `update_project_profile` (the whole Markdown). If the server refuses text as a possible secret, remove the value, keep the name and show the change again. Delete the temporary files.
2. **docs/dev:** add or update the testing page (how e2e tests are set up and run, the environment, the login setup, the conventions), following the `dev-docs` skill's rules. Ask first.

## 9. Finish

One short summary:

- **Mode:** setup or check.
- **Environment:** the one chosen and why it is safe, the production markers, and where the decision is recorded (item by ID and title, or here).
- **Added or changed:** files, scripts, packages, browsers, `.gitignore` entries (in check mode: the items fixed and the items left as they were).
- **Login:** the recipe, the roles and the variable names.
- **Smoke test:** its result, exactly.
- **Profile and docs:** what was updated, or what the person declined.
- **Next step:** `/plannerq:e2e <story or Test area ID>` to automate test cases.

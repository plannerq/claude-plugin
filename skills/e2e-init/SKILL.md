---
name: e2e-init
description: Sets up Playwright end-to-end tests for a PlannerQ project safely. It picks a test environment that is not production and shares no production data (and stops if there is none), proposes the config, test folder, scripts, browsers and .gitignore entries for approval, adds a login setup per role (Clerk, Supabase Auth, Auth.js or a plain form) with credentials only from agreed environment variables, test data helpers that create and remove only their own records with a per-run prefix, the conventions (including the flaky test rule) and one @smoke test it runs until it passes, updates the profile with variable names only and, asked separately, a CI workflow that runs the smoke tests on pull requests. On a project that already has Playwright it checks the setup item by item and fixes only what the person picks. Use when asked to set up Playwright, e2e or end-to-end tests, e2e test data or e2e tests in CI, or to check an existing Playwright setup, in a PlannerQ project.
argument-hint: "[item ID for the decision comment, or notes, e.g. \"roles admin and member\"]"
---

# PlannerQ: set up Playwright end-to-end tests

Input: $ARGUMENTS (an item ID to record the environment decision on, or notes such as the roles to sign in as; may be empty).

The result is a Playwright setup that `/plannerq:e2e` can build on: a config, a login setup per role, test data helpers, conventions, one passing `@smoke` test, a profile that names the e2e command, the test folder and the login variables, and, if the person wants it, a CI workflow that runs the tests on pull requests.

**Read `${CLAUDE_SKILL_DIR}/checklist.md` first.** It is the list of what a good setup has. Setup mode builds every item on it; check mode reports on each one.

## Rules for the whole run

- **Ask before every change:** each file you add or change (show it first), each package you install, and each write to PlannerQ. One yes for the proposal in step 4 covers the files it lists; anything not in it needs its own yes. The test data helpers (step 6) and the CI workflow (step 10) are proposed on their own and each need their own yes.
- **Never production.** No test, setup, seed or install step runs against production or against anything that shares production data. The environment gate (step 3) comes before any change.
- **Secrets are names only.** Credentials come only from environment variables whose **names** the person agrees. Never print, log, write or commit a value: not in files, not in commands you show, not in PlannerQ. Don't read env files or run `env`/`printenv`; to check that variables are set, run a command that prints only the names that are missing (step 8). CI secrets are set by the person: the skill never sets them (no `gh secret set` or similar), it only lists their names.
- **Never delete data the tests didn't create.** Test data helpers remove only the records they recorded creating, never by searching for a name or prefix.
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
   - **How data is created:** the app's API routes or server actions, seed scripts (`seed.sql`, `prisma/seed.*`, `db/seeds`), the database or provider client the app uses, factories in unit tests.
   - **Deploy, CI and env config:** `vercel.json`, `netlify.toml`, CI files (`.github/workflows/`, `.gitlab-ci.yml`, `.circleci/`, `azure-pipelines.yml`, `bitbucket-pipelines.yml`, `Jenkinsfile`, `.buildkite/`), `.env.example` (names only), committed env files (`.env`, `.env.development`, `.env.production`: names only), and which env file the dev server reads, so you know what a variable that isn't set falls back to.

## 2. Existing setup?

- **Another e2e framework** (Cypress, WebdriverIO, TestCafe, Nightwatch…) is set up: say which and where, say that PlannerQ's e2e skills use Playwright, and **stop**. Don't propose a migration unless the person asks.
- **Playwright is installed but has no config and no tests:** this is a new setup; go on with step 3.
- **Playwright has a config or tests:** switch to **check mode**:
  1. Do step 3 (the gate) first. If the config's environment is unsafe, report that as the first **risky** item.
  2. Go through `${CLAUDE_SKILL_DIR}/checklist.md` and report every item in one table: **item · present / missing / risky · where (file and line) · why**. Risky means it exists but can do harm or mislead (e.g. retries everywhere hide flaky tests, a base URL that can point at production, credentials in a file, a reused dev server that uses production data, cleanup that deletes by name, a CI workflow with a secret value in it).
  3. Ask which items to fix. Fix **only** those, each shown before it is written, following steps 4–10 for that item. Leave the rest exactly as it is.
  4. Finish with step 11.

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
7. **Shared with people?** Note whether people also use the chosen environment (testers clicking around, demos, a team's shared test project), from the profile or by asking. Step 6 depends on it.
8. **Migrations.** If the repository has database migrations (e.g. `supabase/migrations/`, `prisma/migrations/`, `db/migrate/`, `alembic/versions/`, Django `migrations/` folders, Drizzle or Knex migration folders), compare them with the chosen environment's database, **read only**: the migration tool's status command, with the test database's URL taken from its variable and never printed, e.g. `supabase migration list --db-url "$<VAR>"`, `prisma migrate status`, `rails db:migrate:status`, `python manage.py showmigrations`, `alembic current`. Never find out with a command that applies, resets or seeds anything (`db push`, `migrate dev`, `migrate deploy`, `db:migrate`, `upgrade`, `reset`).
   - **Behind:** **name each missing migration** (file name or version) and say how many of the repository's the test database has (e.g. "32 of 34; missing: …"). **No test runs** until the test database has every migration: a run against an older schema fails for the wrong reason or passes against code that isn't there. Applying them is a migration against a shared database: give the profile's command for the test database (ask if it has none) and run it only after a yes, never against production. Setting up files may go on meanwhile.
   - **Ahead** (the database has migrations the repository doesn't): name them and ask before going on; they may come from a branch that isn't merged.
   - **Can't check** (no status command, the database URL variable isn't set yet, the database is paused or unreachable): say so and what is missing. The check runs again in step 8 before any test.
   - **No migrations** in the repository: say so and go on.

## 4. Proposal

Show **one plan** and wait for a yes. Use the templates in this skill's `templates` folder (`playwright.config.ts`, `env.ts`, `auth.setup.ts`, `smoke.spec.ts`, `conventions.md`), adapted to the stack, the package manager and the project's style (TypeScript or JavaScript, formatter settings):

- **`playwright.config.*`** in the app's package:
  - base URL from an environment variable (the profile's name, e.g. `E2E_BASE_URL`), with the local URL as the default;
  - `webServer` when the base URL is local (`localhost`, `127.0.0.1`): the dev command on **the base URL's port**, taken from the URL and never from a second variable or default, so the server and the tests can't use different ports; on its own port (so a normal dev server that may use production data is never reused), `reuseExistingServer: false`, and the test env file loaded so the server gets the test values. Its `url` is a page that needs no sign-in (e.g. the sign-in page), not the bare base URL: an auth middleware answers a signed-out request for a protected page with an error (Clerk's `protect()` gives 404), and Playwright waits until its timeout;
  - **time for first-visit compiles** when the config starts a dev server that compiles each route on its first visit (`next dev`, Vite…; 20-30 s per route on a larger app): **one worker**, 60 s per test, 120 s for the login setup project and 10 s per assertion. Playwright's defaults (30 s, 5 s, several workers sharing one dev server) fail there for the wrong reason. Against a built app or a deployed URL keep the defaults. These are set once with their reason in a comment, never raised later to hide a slow or flaky test (step 7);
  - the production guard (step 3.6) and the list of variables that must be set (the auth provider's keys too);
  - every name in the framework's env files (`.env`, `.env.local`, …) that the test run doesn't set emptied, so neither the dev server nor a test library (e.g. `@clerk/testing`, which loads `.env.local` and `.env`) falls back to them;
  - the run ID (`E2E_RUN_ID`), set once so every worker of a run shares it (step 6);
  - `retries` in CI only, `trace: 'on-first-retry'`, the HTML reporter (`open: 'never'`);
  - a `setup` project for login and the test projects depending on it.
- **The test folder** (e.g. `e2e/`), with `e2e/env.ts` (`requireEnv`), `e2e/auth.setup.ts` and `e2e/smoke.spec.ts`.
- **Scripts** in the manifest: `test:e2e` (`playwright test`), and `test:e2e:smoke` (`playwright test --grep @smoke`). Keep an existing `test:e2e` script if it already runs Playwright.
- **Packages**, if missing: `@playwright/test` (dev), the login recipe's package (e.g. `@clerk/testing`), and `dotenv` if the config loads an env file and the Node version has no `process.loadEnvFile`. Say the install command.
- **Browsers:** Chromium only by default (`playwright install chromium`; add `--with-deps` on Linux CI). More browsers only if the person asks. Every `playwright install`, also one with nothing to download, first **deletes the browser builds in the shared cache** (`~/.cache/ms-playwright`, or `PLAYWRIGHT_BROWSERS_PATH`) that no Playwright installation on this machine still references ("Removing unused browser at …"): other projects' builds whose `node_modules` was removed or upgraded go too. So before proposing it, look (both commands change nothing; run them with the installed Playwright, from the app's folder):
  - `playwright install --dry-run chromium` prints each build's `Install location`. If every one of those folders exists, **don't propose an install**: say the build is already there.
  - Otherwise, compare the cache folder's contents with `playwright install --list` (the builds still referenced). Name the folders it doesn't list: the install would remove them. If there are any, say so in the proposal and offer to keep them by installing with `PLAYWRIGHT_SKIP_BROWSER_GC=1`; the person picks.
- **`.gitignore`:** `**/playwright/.auth/`, `test-results/`, `playwright-report/`, `blob-report/`, and the test env file if it isn't ignored yet. Keep the `**/`: a pattern with a slash in the middle (`playwright/.auth/`) matches only next to the `.gitignore` it is in, so in the repository root it misses `packages/web/playwright/.auth/` and the saved sessions can be committed.
- **Login:** the recipe (step 5), the roles and the **names** of their variables.
- **Conventions doc** (step 7) and **the smoke test** (step 8).
- **Later, each with its own yes:** the test data helpers (step 6) and the CI workflow (step 10).
- **Not touched:** say what stays as it is (existing scripts, app code, existing CI files).

## 5. Login

Read `${CLAUDE_SKILL_DIR}/references/login.md` and pick the recipe for the auth provider found in step 1: **Clerk**, **Supabase Auth**, **Auth.js / NextAuth**, or a **plain form**. If none fits, say so and propose the plain form recipe against the app's sign-in page.

- A `setup` project signs in **once per role** and saves the storage state to `playwright/.auth/<role>.json` (git-ignored). Tests pick a role with `test.use({ storageState: 'playwright/.auth/<role>.json' })` or a fixture.
- **Roles:** from the profile's test accounts, or ask (e.g. `admin`, `member`). One role is enough for the smoke test.
- **Variable names:** agree them with the person, preferring the profile's names (e.g. `E2E_USER_EMAIL`, `E2E_USER_PASSWORD`). The setup reads them with a helper that fails with the **names** of the missing variables and never their values (`requireEnv` from `${CLAUDE_SKILL_DIR}/templates/env.ts`).
- If the app has organisations or workspaces, the setup selects the role's one before saving the state, as the recipe says.

## 6. Test data

Tests that make their own data and clean it up are reliable and safe to rerun. Propose the helpers **on their own** (not in step 4's plan) and add them **only after a yes**. Use `${CLAUDE_SKILL_DIR}/templates/fixtures.ts`.

1. **How to create records.** From step 1.4, pick the way the tests create what they need, in this order:
   - **The app's own API** (route handlers, server actions behind a route, a REST or GraphQL endpoint) with the signed-in role's session: the records get the same permissions and defaults as a user's.
   - **The database or provider client the app uses**, with the **test environment's** keys from the test env file. Add its URL variable to the config's required list so the production guard checks it. A key that bypasses access rules (e.g. a service role key) stays in fixture code that runs in Node, never in the browser page, and goes out with Node's `fetch`, never Playwright's `request` (`page.request` or the `request` fixture): it sends the browser's user agent, and Supabase refuses a secret key from a browser (401 "Forbidden use of secret API key in browser"). Supabase's `sb_secret_…` keys go in the `apikey` header only, never in `Authorization` (the template's `secretFetch`).
   - **Seed code** only where it can create one record at a time. Never run a whole seed or reset script: it can wipe or overwrite records other people use.
   Say which you chose and why. If none works without changing app code, say so and propose the smallest option; app changes need their own yes.
2. **Unique names per run.** Every record a test creates is named `e2e-<run id>-<label>-<worker>-<n>`. The config sets `E2E_RUN_ID` once per run (CI sets it from its run number), so parallel workers, parallel runs and reruns never collide, and leftovers are easy to recognise.
3. **Clean up only what was created.** The fixture records the ID of everything it creates and, after each test, deletes those IDs, newest first (children before parents). A record already gone is fine. A delete that fails is printed in the run's output and added to the test's annotations, with its kind, ID and the error; it doesn't fail the test (annotations alone show only in the HTML report). **Never** delete by searching for a name, a prefix or "all records of a kind". Leftovers from a crashed run keep their prefix and are listed for the person, not swept. If the person asks for a sweep anyway, it may delete only records that carry the `e2e-` prefix **and** belong to a test account or the test workspace, and it lists them for a yes before its first delete.
4. **Where records live.** In the role's test workspace or organisation, owned by the test account, so they never show up in someone else's workspace.
5. **Shared environment** (step 3.7): if people use it too, say so plainly and propose tests that only touch their own records: they never edit or delete a record they didn't create, never expect a list to be empty or to have a given number of rows, and find their records by the unique name. Two CI runs at once share the environment the same way.
6. **Show the proposal:** the fixture file with its first helpers (only for the kinds of records the smoke test or the person's first test cases need; `/plannerq:e2e` adds more later), any config change (the data client's URL variable in the required list), and the conventions section (step 7). Wait for a yes, then write it.
7. **Check it works** in step 8, after the smoke test passes: run a temporary spec that creates one record of each kind through the helpers and sees it in the app, then confirm with a read-only query by the run's prefix that nothing of this run is left. Delete the temporary spec afterwards and report the result exactly.

## 7. Conventions

Write a short `e2e/README.md` from `${CLAUDE_SKILL_DIR}/templates/conventions.md`, or add the same content to the project's testing page in docs/dev if there is one (ask which). It covers: how to run the tests and which environment they use, locators by role and label first and `data-testid` second (no CSS chains), the tags `@smoke` and `@regression`, fixtures for signed-in pages, page objects only when several specs use a page, no fixed waits, test data (step 6) and the flaky test rule:

- **Retries only in CI** (`retries: process.env.CI ? 2 : 0`); locally a test runs once.
- **A test that passes only on a retry is flaky**, even though the run is green. The report marks it as flaky.
- **Flaky tests are fixed, or filed as bugs** with the test name and the trace, never hidden by raising the retries, adding waits or skipping them silently.

## 8. Smoke test

1. Write one `@smoke` test from `${CLAUDE_SKILL_DIR}/templates/smoke.spec.ts`: open the app signed in as one role and see the home page (an element found by role or label that only signed-in users see).
2. **Check the variables before running.** Run a command that loads the test env file the way the config does and prints only the **names** of the agreed variables that are missing, e.g. `node -e "require('dotenv').config({ path: '<file>', quiet: true }); for (const n of [<names>]) if (!process.env[n]) console.log(n)"`. If any is missing, **name each one and stop**: say where to set it (the test env file or the shell) and to run the skill again. Never print a value.
3. **Check the migrations again** as step 3.8 says, now that the variables are set. If any is missing, **name each one and stop** before running a test; run the smoke test only once the check shows none missing (applied after a yes). If it still can't be checked, say why and ask whether to run anyway.
4. **Install browsers** only if step 4 found the build missing, after the yes from step 4 and as agreed there (with `PLAYWRIGHT_SKIP_BROWSER_GC=1` if the person chose to keep the other builds). Report any "Removing unused browser" lines the install prints.
5. **Run** `test:e2e:smoke`. Read the result from the report: passed, failed, flaky (passed only on a retry) or skipped.
6. **Check that the saved sessions are ignored**, once the login setup has saved them: run `git check-ignore -v` on each `playwright/.auth/<role>.json` and on the test env file, from the app's folder. A file it doesn't print is not ignored (`git status` lists it as untracked): fix the `.gitignore` entry (shown first) and check again before going on. Never commit these files.
7. **Fix until it passes:** the config, the login setup and the test, never by weakening the assertion or by pointing at another environment. If the failure is outside the setup (the environment is paused or down, a test account doesn't exist, the app is broken), say what you found and stop.
8. **Check the test data helpers** as step 6.7 says, if they were added.
9. **Report the results exactly**, with the failing step and error when something didn't pass.

## 9. Profile and docs (ask first)

1. **Profile:** draft the changes: the e2e command (e.g. `pnpm --filter <app> test:e2e`, and the smoke script), the test folder, the environment tests use, the base URL variable, and the test accounts as **variable names only** (`E2E_ADMIN_EMAIL` / `E2E_ADMIN_PASSWORD`: admin of …), the flaky test rule in the conventions, and (after step 10) the CI workflow. Write the current and the new profile to two files in a temporary folder outside the repository, show `diff -u`, and after a yes save with `update_project_profile` (the whole Markdown). If the server refuses text as a possible secret, remove the value, keep the name and show the change again. Delete the temporary files.
2. **docs/dev:** add or update the testing page (how e2e tests are set up and run, the environment, the login setup, test data, the conventions, the flaky rule, CI), following the `dev-docs` skill's rules. Ask first.

## 10. CI (asked separately)

Last, ask on its own: "Run the e2e tests on every pull request?" If the person says no, skip to step 11.

1. **Which CI.** From step 1.4: **GitHub Actions** when the repository is on GitHub and has no other CI (existing workflows in `.github/workflows/` are fine). **Another CI** (GitLab CI, CircleCI, Azure Pipelines, Bitbucket Pipelines, Jenkins, Buildkite…): **don't write a file.** Describe the same steps as items 3–5 below in that CI's terms (trigger on merge or pull requests, cache, secrets store, artifacts on failure), and list the secret names (item 5). Then go to step 11.
2. **Which tests.** `@smoke` by default (`test:e2e:smoke`). Offer `@regression` instead only when the whole set runs in a few minutes (from the last run's duration).
3. **Where the app comes from.**
   - **The config's own dev server** (default): the job starts it through `webServer`, with every variable the app and the tests need set from secrets. There is no test env file in CI, but **committed** env files (`.env`, `.env.development`, `.env.production`) are still read for anything not set: if one holds production values, every variable in it must come from a secret, or the gate refuses the CI run.
   - **Preview deployments** the host reports to GitHub (Vercel, Netlify): only if each preview uses a test database (the gate, step 3). The workflow runs on `deployment_status` when the state is `success` (so it waits until the preview is up) and takes the base URL from `github.event.deployment_status.environment_url`; the config skips `webServer` for a non-local URL. Protected previews need the host's bypass token as a secret (e.g. Vercel's `VERCEL_AUTOMATION_BYPASS_SECRET`), sent to the preview host only. If the host doesn't report deployments to GitHub, use the dev server instead.
4. **Propose the workflow** from `${CLAUDE_SKILL_DIR}/templates/e2e.yml` as `.github/workflows/e2e.yml`, adapted to the package manager, the app's folder and the agreed names. It:
   - runs on pull requests (or `deployment_status` for previews), skips pull requests from forks (they get no secrets) and cancels an older run of the same branch;
   - runs on a **pinned** runner, never `ubuntu-latest`: GitHub moves it to new Ubuntu versions before Playwright supports them, and then installing Chromium fails before any test runs. Pick the newest GitHub-hosted `ubuntu-NN.NN` runner among the Ubuntu versions the installed Playwright supports, which this prints from the app's folder:

     ```bash
     node -e "const p=require('path'),fs=require('fs');let r=require.resolve('@playwright/test/package.json');for(const n of ['playwright','playwright-core'])r=require.resolve(n+'/package.json',{paths:[p.dirname(r)]});const s=new Set();(function w(d){for(const f of fs.readdirSync(d,{withFileTypes:true})){const q=p.join(d,f.name);if(f.isDirectory())w(q);else if(f.name.endsWith('.js'))for(const m of fs.readFileSync(q,'utf8').matchAll(/ubuntu(\d+\.\d+)-x64/g))s.add(m[1])}})(p.join(p.dirname(r),'lib'));console.log([...s].sort().join(' '))"
     ```

     If it prints nothing, say so and ask which version to pin. Tell the person to check the pin again when they upgrade Playwright;
   - installs dependencies with the package manager's cache, and Chromium with the browser cache (`~/.cache/ms-playwright`, keyed by the Playwright version), installing only the system packages when the cache hits;
   - takes every variable from repository secrets **by name**, the same name on both sides (`E2E_ADMIN_EMAIL: ${{ secrets.E2E_ADMIN_EMAIL }}`), and sets `E2E_RUN_ID` from the run number;
   - runs the tests from item 2;
   - uploads `playwright-report/` and `test-results/` (with the traces) as artifacts **only when the run fails**.
   Say that the artifacts may hold test account emails and screenshots and that anyone who can read the repository can download them. Show the file and write it only after a yes.
5. **Secrets to add.** List every secret the workflow reads, **names only**, and where to add them: the repository's Settings → Secrets and variables → Actions, or `gh secret set <NAME>` run by the person (it asks for the value). **The skill never sets a secret and never prints a value.** Production markers aren't secrets: they stay in the config.
6. **Don't run the workflow.** It runs on the next pull request (e.g. the one for this setup); say that this first run is the check.

## 11. Finish

One short summary:

- **Mode:** setup or check.
- **Environment:** the one chosen and why it is safe, whether people share it, the production markers, whether its database has every migration (or which are missing), and where the decision is recorded (item by ID and title, or here).
- **Added or changed:** files, scripts, packages, browsers, `.gitignore` entries (in check mode: the items fixed and the items left as they were).
- **Login:** the recipe, the roles and the variable names.
- **Test data:** how records are created, the helpers added and the result of their check, or that the person declined.
- **Smoke test:** its result, exactly.
- **Profile and docs:** what was updated, or what the person declined.
- **CI:** the workflow file and the tests it runs, the secret names the person must add (names only), the steps described for another CI, or that the person declined.
- **Next step**, by `${CLAUDE_SKILL_DIR}/../../rules/next-step.md`, named and never started: `/plannerq:e2e <ID>` for the story or `Test area:` task the person came for, if known, otherwise one that has cases to automate (a story's must be Done). No test cases in the project: `/plannerq:test-cases <story ID>`, or `/plannerq:test-cases-init` if it has no stories. Stopped at the gate or the smoke test fails: what has to be decided or fixed, then `/plannerq:e2e-init` again.

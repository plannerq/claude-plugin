---
name: e2e
description: Turns PlannerQ test cases into Playwright regression tests tagged @regression, following the project's e2e setup, runs them and records the spec file and test name on each case. A story's cases are automated once a person has run them and moved them to Done; a test area's cases are automated straight away and, after one yes, moved to Done when their tests pass. Takes a story, a "Test area:" task from test-cases-init, a "Test cases:" epic (it asks which areas) or one test case. Use when asked to automate test cases or write e2e or regression tests for a story, a test area or a test case in a PlannerQ project.
argument-hint: "<story ID, Test area: task ID, Test cases: epic ID, or one test case ID>"
---

# PlannerQ: e2e regression tests

Input: $ARGUMENTS

- A **story ID** → its test cases that **passed by hand** (status Done) and are marked `Automate: yes`.
- A **`Test area:` task ID** (an area task from `/plannerq:test-cases-init`) → all its test cases marked `Automate: yes`.
- A **`Test cases:` epic ID** (or the `Test cases:` parent task, when epics are off) → it lists the areas and asks which to automate (step 1).
- A **test case ID** (an item of type `test_case`) → that one case. An open case of a story is automated only after a yes for that case (step 1). Several IDs, or a story ID followed by case IDs, work too.

Cases are found by type, as **Finding cases** in `${CLAUDE_SKILL_DIR}/../test-cases/rules.md` says. Read that file's first four sections before you start: the last of them, **Case lifecycle**, says why a story's cases are tested by hand first and which cases count as an area's.

If nothing was given, ask. **Anything else** (a bug, another task or epic, an ID that doesn't exist): say it accepts a story, a `Test area:` task, a `Test cases:` epic or one test case, and stop. A **task titled `Test: …`** isn't a test case: say so, say how to convert it (see the rules), and stop.

## Start

1. **Project.** Call `get_project_context` with `repo_url` from `git remote get-url origin`: the link set in PlannerQ is the source of truth. Only if no project is linked to this repository (or it has no remote), use the `project` from `.plannerq.json` at the repository root. If the repository is linked and `.plannerq.json` names a different project, use the linked one and tell the person the file is out of date (offer to delete it). If neither finds a project, call `list_projects` and ask which project this repository belongs to; recommend that a workspace admin links the repository in the project's settings in PlannerQ (GitHub), and offer `.plannerq.json` (`{"project": "<project id>"}`, to be committed) only where linking isn't possible.
2. **Not connected?** If the PlannerQ tools are missing or ask for a login, tell the person: run `/mcp`, pick `plugin:plannerq:plannerq`, choose Authenticate, then run this command again. Stop.
3. **Profile.** Take the e2e command, base URL (environments), test folder and the **names** of the login environment variables from the profile. Never guess them; if one is missing, ask.
4. **Types.** Check that the project context lists the `test_case` type. **If it is off, stop before writing anything** and say that an admin must switch it on (see the rules).

## Steps

1. **Read the cases** (`get_item` on the given ID, then on each case). The **parent** below is the story or area task the cases belong to.
   - **Story:** `list_items` with `parent` = the story and `type: ["test_case"]`; read them all, and the story for context. Then sort them as **Story cases** below says.
   - **Area task:** `list_items` with `parent` = the area task and `type: ["test_case"]`; read the ones marked `Automate: yes`. Read the area task for context instead of a story: what users do, roles, screens, code paths and its planned lines.
   - **`Test cases:` epic:** `list_items` with `parent` = the epic gives the `Test area:` tasks. List them by ID and title in the epic's order, with how many cases each has marked `Automate: yes`; areas still marked `test-cases-init: pending` have no cases yet, so list them apart as pending. Ask which to automate: all, or some. Then treat each chosen area as above, one spec per area.
   - **One test case:** read it and its parent for context. If its parent isn't a `Test area:` task, it is a story's case: **Story cases** below applies.
   - **Old `Test:` tasks:** look for them once under the story or area tasks you read (see the rules) and mention any before you write a spec.
   - **Already automated:** a case with an `Automated in …` comment is skipped, unless the person asks to rewrite it. Say which cases were skipped. If such a case is open, its existing test still runs in step 6: an area case can then move to Done in step 8; for a story's case, say that it is **open again** (or was automated before it passed by hand) and needs a manual run.
   - **Story cases** (every case whose parent isn't a `Test area:` task). Show this list before you write a test, leaving out empty lines:
     - **Automating now:** Done and `Automate: yes`, not automated yet.
     - **Test by hand first:** open (any status other than Done) and `Automate: yes`, not automated yet. **Not automated**, whatever the rest of the run does.
     - **Manual only:** `Automate: no`, Done or open. **Never automated**, also when named: say that its first line must be changed to `Automate: yes` first, and that this is the person's decision.
     - **Already automated**, as above.

     **An open case the person names** (in the input or after the list) can be automated anyway. Ask **once for that case**: "<ID> <title> hasn't passed by hand yet. Automate it anyway?" Write its test only after a yes **to that question**: naming the case isn't the yes, a yes for one case isn't one for another, and "all of them" isn't a name (list the cases and ask for each). On no, leave it under "Test by hand first".
   - **No story case has passed yet** (nothing under "Automating now", and no open case with a yes): say "No test case of <ID> <title> has passed by hand yet", list the open cases, say how to go on (run them by hand, move the passing ones to Done, run this again, or name one to automate anyway) and **write no test**. Run the existing tests of automated cases that are open again, if any (step 6); otherwise stop.
   - **Nothing to automate:** if the area (or story) has no test case marked `Automate: yes`, say so and stop (for a story, list the cases to run by hand). An area task still marked `test-cases-init: pending` has no cases yet: say so, point to `/plannerq:test-cases-init` to write its wave, and stop. If every such case is already automated and Done, say so and stop.
2. **Read the existing setup:** `playwright.config.*`, the test folder, fixtures, helpers, page objects, and how existing tests log in. Follow their patterns. If the project has no Playwright yet, propose a minimal setup (config, folder, one script in the manifest) and wait for a yes before adding it.
3. **Login once.** Use a setup project that signs in and saves a storage state (e.g. `playwright/.auth/<role>.json`, git-ignored), reused by the tests. Credentials come only from the environment variables named in the profile (`process.env.E2E_USER_EMAIL`, …). Never write credentials into files, and never print them. If a needed variable isn't set, tell the person which one and stop.
4. **Write one spec per story or area**, one test per case (a second one only where step 7 splits off a failing check).
   - **An area's spec is named after the area**, in the project's test folder and naming style: `Test area: Board` → `e2e/board.spec.ts`. If that spec already exists, add the new tests to it; don't rewrite the tests already there.
   - The test title carries the case ID, the case's title (without an old `Test:` prefix) and `@regression`, e.g. `test('PLN-40 member exports an empty project @regression', …)`, or Playwright's `tag` option if the project uses it.
   - Steps follow the case's checklist; each expected result becomes an assertion.
5. **Write robust tests:**
   - Locators by role, label or text (`getByRole`, `getByLabel`, `getByText`), or `data-testid` where the project uses them. No brittle CSS or XPath chains.
   - No fixed waits (`waitForTimeout`). Use web-first assertions (`await expect(…).toBeVisible()`), which wait by themselves.
   - Each test creates the data it needs and doesn't depend on another test's order or leftovers. Clean up where the app allows.
6. **Run** them with the profile's e2e command (only the new or changed specs first, then the whole `@regression` set if it is quick). Fix the tests until they pass. Read each test's result from the run's report: passed, failed, flaky (passed only on a retry), skipped, or expected to fail (`test.fail()`).
7. **A test that fails because the app is wrong** is a finding, not a test to bend. First rule out the test itself (its data, its locators, its timing, the environment it ran in). Then:
   - **Keep the assertion**, word for word what the case expects.
   - **A story's case that passed by hand:** say that the two results disagree: "<ID> <title> passed by hand, but its test fails at step <n>: expected …, got …". Name what could explain it (another environment, commits made after the manual run). **Don't change the case's status**; whether it goes back to open is the person's decision.
   - **Offer a bug** (`create_item` with `type: bug`) after showing it, with its story points and a one-line reason if the project uses them for bugs, by the Story points section of `${CLAUDE_SKILL_DIR}/../story/rules.md`. Link it `relates_to` the story or area task the case belongs to and, for a story's case, also `relates_to` **the case itself**.
   - **Offer to mark the failure as expected, for the failing check only**, never for the rest of the case. Ask first; on no, the test stays as it is and fails.
     - **Split it off:** move the failing check, and only the steps that depend on it, into a test of its own in the same spec, with the same case ID and what it checks in the title (`test('PLN-40 member exports an empty project: file name @regression', …)`). That test repeats the steps it needs to get there and is marked `test.fail()`, with the bug's ID and title in a comment (`test.fixme()` only if it can't run to its end, e.g. the app hangs). **Every other check stays in the case's main test, unmarked**, and keeps running. Run both again.
     - **It can't be split off** (the case's other checks all depend on it): when you ask, name the criteria or planned lines from the case's **Covers** that are no longer checked while the mark is there. Mark the whole test only after a yes to that.
     - Say in the summary that the mark must be removed when the bug is fixed: a `test.fail()` test that passes fails the run.
8. **Move passing area cases to Done.** Only for cases whose parent is a `Test area:` task: a story's case **keeps its status, whatever its test says**. After the last run, list the area cases whose tests **passed**, by ID and title, and ask **once**: "<n> cases pass. Move them to Done?" On yes, move exactly those cases to Done (`update_item` with `fields: { status: "done" }`); the `Automated in` comment is the record. Leave these as they are:
   - a case with any test that failed, was flaky, or didn't run;
   - a case with any test marked `test.fail()`, `test.fixme()` or `test.skip()`, also one split off in step 7;
   - a case already Done.

   On no, nothing moves. Say that the next wave of `/plannerq:test-cases-init` stays blocked until every case of the earlier waves is Done; running this command again on the area offers the passing cases again.

## Saving

- Code: in the repository (the person commits, or ask before committing).
- PlannerQ: `add_comment` on each case automated this run: `Automated in <spec file path> › "<test title>"`, for story cases and area cases alike. If a check was split off in step 7, a second line names that test the same way, with `(expected to fail: <bug ID> <bug title>)`. Don't tick checklist entries; people tick them when they run a case by hand. Statuses change only in step 8, after the yes, and only those of area cases.

## Guardrails

- **Never weaken an assertion to make a test pass**, never delete a failing case's check, and never skip a test silently.
- **A story's case is automated only when it is Done and marked `Automate: yes`**, or open and the person said yes to the question about that case.
- **This skill never changes the status of a story's case.**
- **An area case moves to Done only when all its tests passed in this run and the person said yes.** Never move a case whose test failed, was flaky or is marked to fail, fix or skip.
- Never run tests against production unless the profile names that environment as safe for tests and the person confirms.

## Finish

One short summary: spec files, tests written (with case IDs), pass or fail for each, cases skipped as already automated, bugs offered or filed, and checks marked as expected to fail. For a story: cases to **test by hand first**, manual-only cases, cases open again, and cases where the manual result and the test disagree. For areas: **cases moved to Done** and cases left open (and why). For area cases left open, say that the next wave waits until they are Done.

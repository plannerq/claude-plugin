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
- A **test case ID** (an item of type `test_case`) → that one case. A case marked `Automate: no` is never automated, and an open case of a story only after a yes for that case (step 1). Several IDs, or a story ID followed by case IDs, work too.

Cases are found by type, as **Finding cases** in `${CLAUDE_SKILL_DIR}/../test-cases/rules.md` says. Read that file's first four sections and its **Naming items** section before you start: the last of the four, **Case lifecycle**, says why a story's cases are tested by hand first and which cases count as an area's. **Whenever you tell the person to run cases by hand** (step 1 or the summary), name the environment, with the production data warning, as its **Where to run by hand** says.

If nothing was given, ask. **Anything else** (a bug, another task or epic, an ID that doesn't exist): say it accepts a story, a `Test area:` task, a `Test cases:` epic or one test case, and stop. A **task titled `Test: …`** isn't a test case: say so, say how to convert it (see the rules), and stop.

## Start

1. **Project.** Call `get_project_context` with `repo_url` from `git remote get-url origin`: the link set in PlannerQ is the source of truth. Only if no project is linked to this repository (or it has no remote), use the `project` from `.plannerq.json` at the repository root. If the repository is linked and `.plannerq.json` names a different project, use the linked one and tell the person the file is out of date (offer to delete it). If neither finds a project, call `list_projects` and ask which project this repository belongs to; recommend that a workspace admin links the repository in the project's settings in PlannerQ (GitHub), and offer `.plannerq.json` (`{"project": "<project id>"}`, to be committed) only where linking isn't possible.
2. **Not connected?** If the PlannerQ tools are missing or ask for a login, tell the person: run `/mcp`, pick `plugin:plannerq:plannerq`, choose Authenticate, then run this command again. Stop.
3. **Profile.** Take the e2e command, base URL (environments), test folder and the **names** of the login environment variables from the profile. Never guess them; if one is missing, ask. **No e2e command and no `playwright.config.*` in the repository:** don't ask; that is **No Playwright setup** in step 2.
4. **Types.** Check that the project context lists the `test_case` type. **If it is off, stop before writing anything** and say that an admin must switch it on (see the rules).

## Steps

1. **Read the cases** (`get_item` on the given ID, then on each case). The **parent** below is the story or area task the cases belong to.
   - **Story:** `list_items` with `parent` = the story and `type: ["test_case"]`; read them all, and the story for context. Then sort them as **Story cases** below says.
   - **Area task:** `list_items` with `parent` = the area task and `type: ["test_case"]`; read them. The ones marked `Automate: yes` are for this skill; keep the open ones marked `Automate: no` (not those marked `to delete`) for the summary. Read the area task for context instead of a story: what users do, roles, screens, code paths and its planned lines.
   - **`Test cases:` epic:** `list_items` with `parent` = the epic gives the `Test area:` tasks. List them by ID and title in the epic's order, with how many cases each has marked `Automate: yes`; areas still marked `test-cases-init: pending` have no cases yet, so list them apart as pending. Ask which to automate: all, or some. Then treat each chosen area as above, one spec per area.
   - **One test case:** read it and its parent for context. Marked `Automate: no`: don't automate it, whatever its parent; say that its first line must be changed to `Automate: yes` first, and that this is the person's decision. If its parent isn't a `Test area:` task, it is a story's case: **Story cases** below applies.
   - **Old `Test:` tasks:** look for them once under the story or area tasks you read (see the rules) and mention any before you write a spec.
   - **Already automated:** a case with an `Automated in …` comment is skipped, unless the person asks to rewrite it. For a story's case that is open, asking isn't enough: rewriting its test needs the yes to the question below, like automating it. Say which cases were skipped. If such a case is open, its existing test still runs in step 6: an area case can then move to Done in step 8; for a story's case, say that it is **open again** (or was automated before it passed by hand) and needs a manual run.
   - **Story cases** (every case whose parent isn't a `Test area:` task). Show this list before you write a test, leaving out empty lines:
     - **Automating now:** Done and `Automate: yes`, not automated yet; and Done cases whose test the person asked to rewrite.
     - **Test by hand first:** open (any status other than Done) and `Automate: yes`, not automated yet. **Not automated**, whatever the rest of the run does.
     - **Manual only:** `Automate: no`, Done or open. **Never automated**, also when named: say that its first line must be changed to `Automate: yes` first, and that this is the person's decision.
     - **Already automated**, as above.

     **An open case the person names** (in the input or after the list), marked `Automate: yes`, can be automated anyway, or its test rewritten. Ask **once for that case**: `<ID> "<title>" hasn't passed by hand yet. Automate it anyway?` (for a case open again: `<ID> "<title>" is open again. Rewrite its test anyway?`). Write its test only after a yes **to that question**: naming the case isn't the yes, a yes for one case isn't one for another, and "all of them" isn't a name (list the cases and ask for each). On no, leave it where it was listed.
   - **Nothing to automate:** if the area (or story) has no test case marked `Automate: yes`, say so, list its open cases as cases to run by hand, and stop. An area task still marked `test-cases-init: pending` has no cases yet: say so, point to `/plannerq:test-cases-init` to write its wave, and stop. If every case marked `Automate: yes` is already automated and none is to be rewritten, say so; run the existing tests of those that are open (step 6), or stop if all are Done.
   - **No story case has passed yet**: only when **Nothing to automate** doesn't apply, nothing is under "Automating now", and no open case got a yes. If no case of the story is Done, say `No test case of <ID> "<title>" has passed by hand yet`; if some are (automated already, or manual only), say `No other test case of <ID> "<title>" has passed by hand yet` instead. List the cases under "Test by hand first", say how to go on (run them by hand, move the passing ones to Done, run this again, or name one to automate anyway) and **write no test**. Run the existing tests of automated cases that are open again, if any (step 6); otherwise stop.
2. **Check the setup** before writing anything, and also before step 1 sends you to step 6 to run existing tests: a missing or blocked setup runs nothing. This skill doesn't set up Playwright and doesn't repair a setup; `/plannerq:e2e-init` does both. It only **suggests** that skill: it never starts it, and it never writes a test on a setup that is missing or blocked.
   - **No Playwright setup** (the repository has no `playwright.config.*`): say that the project has no Playwright setup yet, **suggest `/plannerq:e2e-init`**, and stop. Write no test, config, folder or script. Say that once `/plannerq:e2e-init` has finished and its smoke test passes, running `/plannerq:e2e <ID>` again automates the cases.
   - **Setup present, but blocked:** read the config. It is blocked when the base URL it uses (its default, or the variable it reads as set now), or a dev server it starts or reuses, **is production or shares production data**: judge this by the profile's environments (the production URL, the database or auth instance a local dev server uses) and any production markers in the config. Say what blocks it, with the file and line, **suggest `/plannerq:e2e-init`** (on an existing config it checks the setup item by item and fixes only what the person picks), and stop. Write no test and run none.
   - **Otherwise, read the existing setup:** `playwright.config.*`, the test folder, fixtures, helpers, page objects, and how existing tests log in. Follow their patterns.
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
   - **Run new and changed tests several times** before you say they pass or offer Done (step 8): one green run doesn't show a flaky test. Once they pass, run them again with `--repeat-each=3 --retries=0` (e.g. `<e2e command> <spec files> --repeat-each=3 --retries=0`). A test that fails in any repeat is **flaky**, even if it passed the other times: find out why and fix it (a race, data another test changed, a wait on the wrong thing), or offer a bug with its trace; it doesn't count as passing.
   - **Check why each `test.fail()` test failed**, in every run, also those written in earlier runs: Playwright counts any error after `test.fail()` as the expected failure and reports the test as passed. Run with the JSON reporter (`--reporter=json`, or add it to the reporters) and, for each test with `expectedStatus: "failed"`, read its result's `errorLocation` (file and line) and error message. It is the expected failure only if it failed **at the assertion its mark is for**, with the result its bug describes. A test that failed somewhere else, or with another result, **failed for another reason than its bug**: treat it as a failing test (rule out the test, then step 7 for the new cause) and say so in the summary; the run isn't green. A `test.fail()` above earlier steps (e.g. at the top of the test) lets any of them pass as the expected failure: move it right before the failing assertion, as step 7 says.
7. **A test that fails because the app is wrong** is a finding, not a test to bend. First rule out the test itself (its data, its locators, its timing, the environment it ran in). Then:
   - **Keep the assertion**, word for word what the case expects.
   - **A story's case that passed by hand:** say that the two results disagree: `<ID> "<title>" passed by hand, but its test fails at step <n>: expected …, got …`. Name what could explain it (another environment, commits made after the manual run). **Don't change the case's status**; whether it goes back to open is the person's decision.
   - **Offer a bug** (`create_item` with `type: bug`) after showing it, with its story points and a one-line reason if the project uses them for bugs, by the Story points section of `${CLAUDE_SKILL_DIR}/../story/rules.md`. Link it `relates_to` the story or area task the case belongs to and, for a story's case, also `relates_to` **the case itself**.
   - **Offer to mark the failure as expected, for the failing check only**, never for the rest of the case. **Only once there is a bug for it**, filed above or an existing one the person names: the mark carries its ID. No bug: no mark, and the test stays as it is and fails. **Before you ask, name the criteria or planned lines** from the case's **Covers** that are no longer checked while the mark is there: the failing check's, and those of the steps that stop running behind it. On no, the test stays as it is and fails.
     - **Split it off:** move the failing check, and only the steps that depend on it, into a test of its own in the same spec, with the same case ID and what it checks in the title (`test('PLN-40 member exports an empty project: file name @regression', …)`). That test repeats the steps it needs to get there, then calls `test.fail()` **in its body, right before the failing assertion**, with the bug's ID and title in a comment (`test.fixme()` only if it can't run to its end, e.g. the app hangs). Never declare the whole test as `test.fail(…)`: an error in the steps before it would then pass as the expected failure. **Every other check stays in the case's main test, unmarked**, and keeps running. A step "depends" only if it can't be checked without the failing one; if it can get to its state another way, it stays. Run both again and read in the report that the split test **fails at that assertion**, with the result the bug describes; if it fails anywhere else, the split test is wrong: fix it.
     - **It can't be split off** (the case's other checks all depend on it): mark the case's own test the same way, with `test.fail()` in its body right before the failing assertion, only after a yes to the lost criteria or planned lines you named.
     - Say in the summary that the mark must be removed when the bug is fixed: a `test.fail()` test that passes fails the run.
8. **Move passing area cases to Done.** Only for cases whose parent is a `Test area:` task: a story's case **keeps its status, whatever its test says**. After the repeated runs of step 6, list the area cases whose tests **passed in every run**, by ID and title, and ask **once**: "<n> cases pass. Move them to Done?" On yes, move exactly those cases to Done (`update_item` with `fields: { status: "done" }`); the `Automated in` comment is the record. Leave these as they are:
   - a case with any test that failed, was flaky (also in one repeat only), or didn't run;
   - a case with any test marked `test.fail()`, `test.fixme()` or `test.skip()`, also one split off in step 7;
   - a case already Done.

   On no, nothing moves. Say that the next wave of `/plannerq:test-cases-init` stays blocked until every case of the earlier waves is Done; running this command again on the area offers the passing cases again.

## Saving

- Code: in the repository (the person commits, or ask before committing).
- PlannerQ: `add_comment` on each case automated this run: `Automated in <spec file path> › "<test title>"`, for story cases and area cases alike. **For each check marked as expected to fail in step 7**, also when the case was automated in an earlier run, the comment has a line of its own (a new comment if there is already one): `Automated in <spec file path> › "<test title>" (expected to fail: <bug ID> "<bug title>")`, naming the test that has the mark. Don't tick checklist entries; people tick them when they run a case by hand. Statuses change only in step 8, after the yes, and only those of area cases.

## Guardrails

- **Never weaken an assertion to make a test pass**, never delete a failing case's check, and never skip a test silently.
- **A case marked `Automate: no` is never automated**, a story's or an area's, Done or open, also when named.
- **A story's case is automated, or its test rewritten, only when it is Done**, or open and the person said yes to the question about that case.
- **This skill never changes the status of a story's case.**
- **An area case moves to Done only when all its tests passed in every run and repeat of this run and the person said yes.** Never move a case whose test failed, was flaky or is marked to fail, fix or skip.
- **Never run tests against production** or anything that shares production data, whatever the profile or the person says: that is a blocked setup (step 2), and `/plannerq:e2e-init` is the way out.
- **Never start `/plannerq:e2e-init`** (or any other skill) from this one: suggest it and stop.

## Finish

One short summary: spec files, tests written (with their cases by ID and title), pass or fail for each, cases skipped as already automated, bugs offered or filed, and checks marked as expected to fail (with the criteria or planned lines not checked meanwhile). For a story: cases to **test by hand first**, manual-only cases, cases open again, and cases where the manual result and the test disagree. For areas: **cases moved to Done**, cases left open (and why), and the **open cases marked `Automate: no`, to run by hand**. For area cases left open, say that the next wave waits until they are Done.

**Next step**, by `${CLAUDE_SKILL_DIR}/../../rules/next-step.md`, named and never started:

- **Stopped at step 2** (no Playwright setup, or a blocked one): `/plannerq:e2e-init`, then `/plannerq:e2e <ID>` again once its smoke test passes. For a story that isn't merged, the alternative is `/plannerq:review <story ID>`: its cases can't be automated yet.
- **The story is merged** (by the rules): a test that shows an app bug → `/plannerq:fix <bug ID>` (no bug yet: file it first); a wrong test → fix it, then `/plannerq:e2e <story ID>` again; cases still open → run them by hand. Otherwise leave the line out. The story lines below are for a story that isn't merged.
- **A story's test shows an app bug**, also when marked as expected to fail: fix it on the story's branch, then `/plannerq:e2e <story ID>` again. A bug in code already on the default branch → `/plannerq:fix <bug ID>` is the alternative, and the line below goes on. A bug the person says to ship with: name it, and go on below.
- **A story's tests pass**, with no such bug left: `/plannerq:review <story ID>`, after committing the specs this run wrote if they aren't. Cases still to test by hand are listed above it, with the environment. A current review on the item: the first unfinished step after it.
- **A story's test fails because of the test:** fix it on the story's branch, then `/plannerq:e2e <story ID>` again.
- **Nothing was written because no story case has passed by hand:** run the cases by hand, move the passing ones to Done, then `/plannerq:e2e <story ID>` again.
- **Nothing to automate in the story**, and no case open (not counting those marked `to delete`): `/plannerq:review <story ID>`.
- **An area** (or several). Read the area tasks under the same parent, in its order (`list_items` with `parent`), and their open cases. The first that applies:
  1. **A test failed or was flaky because of the test:** fix it, then `/plannerq:e2e <Test area ID>` again.
  2. **A test shows an app bug**, also when marked as expected to fail: in merged code → `/plannerq:fix <bug ID>` (no bug yet: file it first); in code that isn't merged → fix it on its branch, then `/plannerq:e2e <Test area ID>` again. The alternative is the command of 3, if there is one.
  3. **Another written area has open cases marked `Automate: yes` with no `Automated in` comment:** `/plannerq:e2e <Test area ID>` for the first one.
  4. **Open cases marked `Automate: no`**, not marked `to delete`: run those by hand, in an environment named by **Where to run by hand**.
  5. **Only cases marked `to delete` are open:** a person deletes them.
  6. **Every case of the written waves Done and areas pending:** `/plannerq:test-cases-init`. Otherwise leave the line out.

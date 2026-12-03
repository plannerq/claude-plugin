---
name: test-cases
description: Writes test cases for a PlannerQ story as subtasks of type Test case, each with preconditions, test data, and steps with expected results in its checklist, covering the happy path, edge cases, permissions and error states, and marking which to automate. Where test-cases-init already wrote area cases, it reuses or extends them instead of writing duplicates. Use when asked for test cases or a test plan for a story in a PlannerQ project. For a feature area, the whole product, or a project that has no stories yet, use test-cases-init instead.
argument-hint: "<story ID, e.g. PLN-12>"
---

# PlannerQ: test cases

Story: $ARGUMENTS

**Read `${CLAUDE_SKILL_DIR}/rules.md` first.** Every case follows it. The case template is `${CLAUDE_SKILL_DIR}/templates/test-case.md`.

## Start

1. **Project.** Call `get_project_context` with `repo_url` from `git remote get-url origin`: the link set in PlannerQ is the source of truth. Only if no project is linked to this repository (or it has no remote), use the `project` from `.plannerq.json` at the repository root. If the repository is linked and `.plannerq.json` names a different project, use the linked one and tell the person the file is out of date (offer to delete it). If neither finds a project, call `list_projects` and ask which project this repository belongs to; recommend that a workspace admin links the repository in the project's settings in PlannerQ (GitHub), and offer `.plannerq.json` (`{"project": "<project id>"}`, to be committed) only where linking isn't possible.
2. **Not connected?** If the PlannerQ tools are missing or ask for a login, tell the person: run `/mcp`, pick `plugin:plannerq:plannerq`, choose Authenticate, then run this command again. Stop.
3. **Which skill?**
   - **A story ID:** continue here.
   - **No ID:** check whether the project has stories (`list_items` with `type: ["story"]`, `limit: 1`). If it has **none**, say that this skill writes cases for a story and the project has no stories yet, then hand over to `/plannerq:test-cases-init` (invoke the `plannerq:test-cases-init` skill, passing on any notes the person gave). If it has stories, ask for a story ID, and mention `/plannerq:test-cases-init` for covering whole areas of the product.
   - **A feature area or the whole product** instead of a story (e.g. "test cases for the board", "test the whole app"): say so and hand over to `/plannerq:test-cases-init` the same way, passing the area as its scope notes.
   - **An ID that isn't a story** (an epic, a bug, a task): say what it is. For an epic, offer to write cases for each of its stories; for a bug, its steps to reproduce are the test.
4. **Profile.** Read the environments, roles and e2e setup from the profile. Never guess them.
5. **Types and fields.** Check that the project context lists the `test_case` type. **If it is off, stop before writing anything** and say that an admin must switch it on (see the rules). Then check whether the checklist is on for test cases; if not, the steps go in the description (see the rules).
6. **Area cases.** Look for coverage written by `/plannerq:test-cases-init`: `list_items` with `text: "Test cases:"` and type `epic` (or `task` when epics are off), keeping only items whose title starts with `Test cases:`. Under each, its area tasks are the subtasks whose title starts with `Test area:` (`list_items` with `parent` = it). **If there is none, skip every step about area cases: the skill works as before.** Grouping the checks into runs (step 3 of Steps) isn't one of them: it applies to every check.
7. **Old `Test:` tasks.** Look for them once in the whole project (see the rules) and mention any under this story or under an area task, at the latest with the list in step 6 of Steps.

## Steps

1. **Read the story** (`get_item`): description, acceptance criteria (checklist), notes for testing, linked items. List its existing cases (`list_items` with `parent` = the story and `type: ["test_case"]`) and read them, so nothing is written twice.
2. **Find area cases** (only when step 6 found a `Test cases:` epic). Area cases are the test cases under the area tasks (`list_items` with `parent` = the area task and `type: ["test_case"]`).
   - **Areas the story touches:** read the area tasks' descriptions (what the area covers, its screens and code, its cases) and keep those whose screens or behaviour the story's criteria touch.
   - **Search by words:** for each criterion, `list_items` with `text` set to its key words (the screen, the action, the label) and `type: ["test_case"]`, keeping those whose parent is an area task. This finds cases in areas the first pass missed.
   - **Read each candidate** (`get_item`): its **Covers** line, preconditions, steps, which checklist entries are ticked, its status, and its comments. An `Automated in <spec> › "<test>"` comment means an e2e test runs it.
   - Planned lines of area tasks that aren't written yet (marked `test-cases-init: pending`) are not cases: don't reuse them or count them as cover.
3. **Mark, then group.** List what must be checked for every acceptance criterion, covering what the rules list (happy path, edge cases, permissions, error states, mobile where the story mentions it). What the story's existing cases already check isn't written again; extend one of them only if the person agrees. Behaviour a unit or database test proves better isn't written as a case (see the rules); note it for the comment. Where area cases were found, mark each criterion **before grouping anything**:
   - **covered by** `<ID> "<title>"`: an area case already tests the criterion's behaviour as the story describes it. No new case is proposed for it: no step of a new case checks it and no **Covers** line names it, even when a new case's run passes the same screen and could check it on the way. The area case is linked to the story when saved.
   - **extends** `<ID> "<title>"`: an area case tests part of it, and a few more steps (or another test data value) would cover the rest. Propose the change to that case's steps. If the person says no, a new case under the story covers the missing part instead.
   - **new:** checked by a case under the story, as when there are no area cases.
   - **Several area cases each cover part** of one criterion: list them all, and propose a new case (or an extension) for what none of them covers.
   - **The story changes behaviour an area case tests**, so its expected results would be wrong once the story ships: propose an **update** of that case (the changed steps and expected results). If it has an `Automated in` comment, say that this test (spec and test name) may need updating too. Say that the case describes the new behaviour from then on, so it fails if run before the story ships.
   - **A case of the story repeats an area case:** compare the story's existing cases (step 1) with these marks too, not only the new ones. Where one of them checks a criterion, or part of one, that an area case covers (marked covered by, or extends once the person agrees to that extension), propose taking it out of the story's case: the criterion leaves its **Covers** line, and the checks only that criterion needs leave its steps. A step that also checks another criterion stays, without that check, and so do steps the run needs to get somewhere. Show it before → after, with the warnings of **Changing an existing case** in the rules (ticked entries, Done, an automated test). If no check would be left in the case, propose marking it `Automate: no — to delete: repeats <ID> "<title>"` (the area case) for a person to delete instead. If the person says no, the case stays as it is and the criterion maps to both cases.

   **Then group** the checks still left by how they are run (**One run, one case** in the rules). **All of them when no area cases were found**: nothing is marked then, and every check is grouped. Otherwise only the criteria marked new, and the parts that an extension or several area cases leave uncovered. Criteria checked in the same run with the same setup share one case. Map each criterion to its case or cases. A new case may still pass a screen an area case checks (e.g. to reach the screen it tests), but it doesn't check that behaviour again.
4. **Automate or not** by the rules, with one line why when it is `no`. Reused area cases keep their own `Automate:` line.
5. **Untestable criteria.** If a criterion can't be tested as written, say so and suggest a testable wording.
6. **Show** the list. Its first line counts: "<n> cases cover <m> criteria", where n is the new cases under the story and m the criteria they cover. Add what else there is: "<a> area cases cover <b> more", "<k> criteria are covered by existing cases", "<u> by unit or database tests", "<x> not covered". Each criterion is counted once: by its new cases if it has any. When existing cases are changed, show those first: each **update** and **extends** of an area case, and each story case a criterion is taken out of (with the area case that covers it), with the case's ID and title, why it changes, its steps and **Covers** line before → after, and the warnings the rules ask for (ticked entries, Done, an automated test). Then each criterion with its mark (covered by, extends, new) and the cases it maps to, and each new case's title, automate yes/no, every criterion it covers, its setup (role, starting state and environment), and its steps. Revise until the person says yes. A change to an area case, or to a story case that repeats one, is applied only if the person agrees to it; they can approve the rest without it.
7. **Save.**
   - **New cases:** each with `create_item` (`type: test_case`, `parent` = the story, `title`, `description`, `checklist`, `fields: { status: "backlog" }`).
   - **Agreed changes to the story's own cases** (step 3: an extension, or a criterion taken out because an area case covers it): `update_item` with the changed description (its **Covers** too) and `set_checklist` with the case's full list of steps; a case marked `to delete` gets only its new first line. Keep the title and the status. Entries whose text is unchanged keep their ticks.
   - **Agreed changes to area cases** (extends, update): `update_item` with the changed description (preconditions, test data, and an **Also covers:** group for this story below **Covers**, with its ID, title and criteria, as in the template; the area's own lines and other stories' groups stay as they are) and `set_checklist` with the case's full list of steps. Keep the title, the parent and the status. Entries whose text is unchanged keep their ticks.
   - **Links:** `add_link` from each area case marked covered by, extended or updated, `relates_to` the story (`ref` = the area case, `other` = the story), unless that link is already there.
   - **Comment:** `add_comment` on the story with the mapping: one row per criterion, all of them, naming each case by ID and title. The same case is named in every row it covers. A reused area case is marked `(area case, reused)`, an extended one `(area case, extended)`; new cases have no mark:

   ```
   **Test cases**
   | Criterion | Cases |
   |---|---|
   | 1. Given … | PLN-40 "Member exports a project to CSV" |
   | 2. Given … | PLN-40 "Member exports a project to CSV", PLN-41 "Viewer can't export" |
   | 3. Given … | PLN-17 "Export a filtered list" (area case, reused) |

   **Area cases updated for this story:** PLN-18 "Export shows the file size": now expects the size in KB. Automated in `e2e/export.spec.ts` › "export shows the file size", which may need updating.

   **Taken out of story cases:** PLN-39 "Member exports a project": criterion 3, covered by PLN-17 "Export a filtered list".
   ```

   If a criterion couldn't be tested, isn't covered because the behaviour looks wrong, or is covered by a unit or database test instead, its row says so. Leave out the "Area cases updated" line when none was updated, and the "Taken out of story cases" line when no story case changed that way.

## Guardrails

- Every acceptance criterion is covered by at least one case (the story's own or an area case), or the comment says why not.
- Area cases change only with the person's yes, case by case. Never change an area task's description, and never move cases between a story and an area.
- Everything in the rules' Guardrails applies: show before saving, don't tick entries, new cases in Backlog.

## Finish

One short summary: cases created (ID and title), how many criteria they cover, how many to automate, area cases reused, extended or updated (ID and title), and criteria not covered. Say the new cases are in Backlog.

**Next step**, by `${CLAUDE_SKILL_DIR}/../../rules/next-step.md`, named and never started: test by hand, then automate (**Case lifecycle** in the rules). For the story's cases that aren't Done (not those marked `to delete`), **and every Done case this run changed** that the rules say needs a new run (a story's case; an area's case with no automated test). List those apart, by ID and title: "changed after it passed: move it back to open and run it again". Until then `/plannerq:e2e` takes a story's case among them as passed.

1. **Run them by hand** on the story's branch (merged, by the next step rules: on the default branch), in an environment from the profile (name it). Read what the profile says about each environment's data before you name one. If it says that the local environment uses production data, **warn first**: "Local runs use production data: what you save while testing is saved in production." Then name the profile's environment that doesn't, with its command or URL; if there is none, ask the person where to test instead of suggesting local. If the profile doesn't say what data an environment uses, say so and ask before suggesting it (**Where to run by hand** in the rules).
2. **Passed:** tick the steps and move the case to Done. **Failed:** leave the case open and link the bug filed for it to the case.
3. **Then `/plannerq:e2e <story ID>`**: it automates the cases that are Done and marked `Automate: yes`. If none is marked so, or the product is nothing Playwright can test, say that there is nothing to automate; **if the project has no e2e setup** (by the next step rules), say that they can't be automated yet. In all these cases name **`/plannerq:review <story ID>`** here instead of `e2e`. **Only with no setup, a case marked `Automate: yes` and a product Playwright can test**, add the alternative `/plannerq:e2e-init`. **The story is merged:** never `review`; nothing is named instead of `e2e`.

If no case has to be run by hand, the line is the first unfinished step after the manual run (`e2e` or `review`). Don't run the cases and don't start `/plannerq:e2e`: say it and stop. Name every changed case, the story's or an area's, whose automated test may need updating (`/plannerq:e2e <case ID>` rewrites it when asked).

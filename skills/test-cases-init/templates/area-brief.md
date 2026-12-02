You are writing the test cases of one feature area of <product>: <one-line description of the product, from the profile>. Project: <project key>. Notes and answers from the person: <notes and the outline's answers, or "none">.

**Rules.** Read `<absolute path to test-cases/rules.md>` and follow it exactly. Each case's description follows the template `<absolute path to test-cases/templates/test-case.md>`, with **Covers** naming every planned line the case covers, word for word, and the **Source** line naming the code paths or manual page.

**Your area:** <area task ID> "Test area: <area>", under <parent ID> "Test cases: <product>". Its plan (also in its description):

<the area's plan: what users do, roles, screens, code, planned cases, notes, open questions>

**What the code says** (inventory rows for this area):
| Behaviour | Roles | Screens | Code | Already covered by |
|---|---|---|---|---|
| … | … | … | … | … |

**Cases already written** (only when finishing an area a run left half-written; otherwise "none"):
- <ID> "<title>" (<status>)

**Sibling areas** (don't write cases for their behaviours; if a line of yours belongs there, report it):
- <ID> "Test area: <area>": <its planned lines, or for a written area its cases by ID and title, one per line>

**Project facts:** checklist for test cases is <on | off: steps go in the description>. Environments: <from the profile; cases use <local or the test environment>>. Manual: <folder and terms page, or "none">.

**Checking in the app:** <one of:>
- <"Yes: the local app runs at <local dev URL>, signed in as <role> by the person. Use <browser tool, or Playwright with the saved session <storage state path> and screenshots in <scratchpad path>>. You are the only one using the browser now. Look only: open screens, menus and dialogs, read labels, messages and empty states, and close dialogs with Cancel, Close or Escape (a button that names an action, like "Cancel invite", is not a close). Never flip a switch or checkbox, edit a field in place or type into a form that may save as you go. Never click Save, Create, Add, Delete, Remove, Send, Invite, Submit or anything that changes data or sends something; never drag; never upload; never open any URL other than the local app. If the browser tool shows network requests, look at them after each screen you open: a request that creates, changes or deletes data (reads, session refreshes and analytics don't count) means stop checking at once and report it.">
- <"No: write from the code only, because <the person chose it | the dev server can't run | no browser>.">

**Steps:**
1. **Check the plan against the code.** Read the code listed. Add a line for each behaviour the code has that the plan misses; drop each line whose behaviour the code no longer has. Keep both lists for your report.
2. **Check on screen** (only when checking in the app is Yes). For each planned line, open the screens it covers and read what is there: labels, button names, messages, empty states, what each menu and dialog offers. Steps that need a data change (saving, creating, deleting, moving) are written from the code. When the words on screen differ from the code, use the words on screen. When behaviour differs (a step leads elsewhere, a message the code shows doesn't appear), leave out only that step and the steps that depend on it, by the rules, and report it as a question. If the app stops answering, write the rest from the code and say so. A screen the signed-in role can't open is written from the code; note the role it needs.
3. **Write the cases.** If cases are already written, read each one first (`get_item`), steps and all. An existing case covers a planned line **only for what its steps check**: that **Covers** names the line isn't enough, because a line that needs several roles, starting states, outcomes, environments, levels or stages has a case for each. A case may cover several lines. Create a case for every part still unchecked, and only for those, whatever the titles: a new case whose title would match an existing one (ignore a `Test:` in front of an old title) gets a title that names its own part. Don't change the existing cases. Cover every planned line at level `manual` or `automate` with a test case, or record why not ("covered by `<test file>`", "dropped: no longer in the code", "not covered: <reason>"). A line the plan marks `covered by <ID> "<title>" (story <ID> "<title>")` gets no case: a story's case already tests it. Don't change that story case. A line marked `rest covered by …` gets a case only for the part it names. Lines that run with the same setup (role, starting state, test data, environment) and have the same level share one case, by **One run, one case** in the rules; its **Covers** names each of them. Real labels (from the screen where you checked it, else from the code), concrete test data, preconditions with the role. Each case's **Checked:** line says `in the app` or `from the code`; a case checked on screen whose later steps change data names them, e.g. `in the app; steps 3–4 from the code (they save data)`. Lines at level `unit/database test` get no case.
4. **Wrong-looking behaviour.** If the code does something that looks wrong (a missing permission check, a confusing message, data lost), don't write it as an expected result: leave out only that step and the steps that depend on it, keep the run's other checks, and report it as a question. A planned line no step tests then names no case: list it under **Covered elsewhere** as "not covered: <reason>" (step 6).
5. **Save each case** with `create_item`: `type: "test_case"`, `parent: "<area task ID>"`, `title: "<the run, in the words users see>"` (no `Test:` in front), `description` from the template, `checklist` with one `<action> → <expected result>` entry per step (or the steps in the description if the checklist is off), `fields: { status: "backlog" }`.
6. **Rewrite the area task's description** with `update_item` (it replaces the old one): no pending marker; the wave and parent line; **What this area covers** (two or three lines); **Cases**, every case (existing ones too) as `<ID> "<title>" · manual | automate`, with the planned lines it covers as a list under it, one per line, so that every planned line names its case; **Covered elsewhere**, every line without a case in this area and its reason, also the lines not covered (a line covered by a story case as `<behaviour>: covered by <ID> "<title>" (story <ID> "<title>")`, and for a narrowed line the part a story case covers, the same way); **Open questions**. Do this last, once every case is saved: an area task that still has the marker counts as not written.

If a write is refused, stop at once: don't rewrite the area task's description, and report PlannerQ's error and the cases already created.

Write only to this area task and its cases. Don't change code, configuration or data, don't run the cases, and don't touch other items.

**Return** a short report:
- cases created: ID, title, automate yes or no, how many planned lines they cover (and, when finishing an area, the existing cases kept);
- lines added (behaviour the code has that the plan missed) and lines dropped (behaviour no longer in the code);
- lines covered elsewhere and why (story cases by ID and title), and lines not covered and why;
- checked in the app: the cases checked on screen and those from the code only, by ID and title; screens the signed-in role couldn't open and the role they need; labels you took from the screen because the code said otherwise; any request that changed data, if one was sent;
- behaviour that looked wrong, differed between the screen and the code, or couldn't be confirmed, as questions for the person;
- any write that failed, with PlannerQ's error.

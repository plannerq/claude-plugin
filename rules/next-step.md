# Next step rules

How a skill's summary names the next step. Standard rule 11 is the short form; this file is the only place the order and the "already done" checks are defined. Each skill says in its own Finish which step usually follows it.

## The line

- The summary's last line: `**Next step:**` and **one main command with the ID filled in** (never `<ID>`), or the thing a person does (run the cases, merge the PR). At most **one alternative** after it, starting with "or". Name the item by ID and title, and say in a few words why this step, if it isn't plain.
- **Suggest, never start.** The line names the command and the skill stops there. It never invokes the next skill, also when that skill could be started by Claude. The person types it, or asks for it.
- **Never a step that is already done** (below): name the first unfinished one after it instead.
- **Leave the line out** when nothing sensible follows, or when the skill ran without an item and its own Finish names nothing for that.

## The order

Story: `pick` → `test-cases` (a change users see) → run the cases by hand → `e2e` → `review` → `security-review` (only where it applies) → `pr` → a person reviews and merges.
Task: `pick` → `review` → `security-review` (only where it applies) → `pr` → a person reviews and merges. Never `test-cases`: it takes stories only.
Bug: `fix` → `review` → `security-review` (a security bug, or where it applies) → `pr` → a person reviews and merges. Never `test-cases` or `e2e`: the fix has its own regression test.

**A change users see** changes a screen, a label, a message, a flow, or who may do what. Refactoring, tests, docs, configuration and internal logic with the same result on screen don't.

**Where `security-review` applies:** the change touches login, permissions, user input, payments or data export.

## Finding the first unfinished step

**First: is the item merged?** It is when its status is Done, or a pull request of it is merged (the item's development links, or `gh pr list --head <branch> --state merged --json number,headRefOid`). It isn't, whatever the status, while a pull request of it is open or the branch has commits after the merged one's `headRefOid` (`git log --oneline <headRefOid>..<branch>`). Don't conclude it from an empty `origin/<default>..<branch>`: a new branch looks the same, and after a squash merge the range isn't empty. **Merged:** `review`, `security-review` and `pr` are passed over, and a bug found in it goes to `/plannerq:fix <bug ID>`. Only the case steps can still follow; none left: leave the line out.

**Not merged:** go through the item's order from the step after the skill that just ran, and name the first one that isn't done. A step that can't be done is passed over.

- **`test-cases`:** done when the story has a case of its own (a subtask of type `test_case`, not marked `to delete`), or a comment that starts with `**Test cases**` and has the criteria table (its criteria may all be covered by area cases). Passed over when the change isn't one users see, or the project doesn't list the `test_case` type.
- **Run the cases by hand:** done when no case of the story is open. Otherwise the line says to run the open ones (how many) and move the passing ones to Done, with the environment and its production data warning, by **Where to run by hand** in `skills/test-cases/rules.md`.
- **`e2e`:** done when every case of the story that is Done and marked `Automate: yes` has an `Automated in` comment. Passed over when there is none marked so, or when **the project has no e2e setup** (the profile names no e2e command and the repository has no `playwright.config.*`) or nothing Playwright can test: after the manual run the step is then `/plannerq:review <ID>`. No setup, and a case is marked `Automate: yes`: the alternative is `/plannerq:e2e-init`.
- **`review`:** done when the item has a summary comment from `/plannerq:review` (it names the reviewer and level and has the criteria table) **newer than the last commit of the item's branch, with nothing uncommitted**, and **no kept finding open** (below). Compare the comment's time (UTC) with the newest of the branch's own commits: `TZ=UTC git log -1 --no-merges --date=iso-local --format=%cd origin/<default>..<branch>`. Clean merges from the default branch don't count, but **a merge with code of its own does** (conflicts resolved by hand, or an edit made in it): check each one newer than that commit (the same command with `--merges` instead of `-1 --no-merges`, and `%h %cd`) with `git show --remerge-diff --format= <merge>`. If it prints anything, or can't run, the merge counts as a commit. The same minute, or a time you can't tell, counts as not done.
- **`security-review`:** done when the item has a summary comment from `/plannerq:security-review`, by the same comparison and with no kept finding open. Where it applies and isn't done, it is **the alternative next to `pr`**, never the main command.
- **`pr`:** done when a pull request of the item is open and the branch has no commit that isn't pushed. Then the step is: a person reviews the pull request and merges it.

**Kept findings.** The findings the item's review comments filed (its subtasks) and the bugs its security review comments filed that are linked `caused_by` the item. One that isn't Done is open; one the person moved under another item no longer counts. While any is open, the step is never `review`, `security-review` or `pr`: name the open ones (ID and title) and **fix them on the item's branch, then run the review that found them again**. **Already fixed**, so that only the status is open (a newer review of the branch didn't find them again): the person moves them to Done, by ID and title, and the line names that and the step after it. No review again for that.

**Uncommitted files come first.** Before `review`, `security-review` or `pr`, look at `git status --porcelain` on the item's branch, also for what this run wrote. Anything there: the line starts with committing it, and after a review that didn't see it the step is **that review again, not `pr`**. Files the person says aren't the item's don't count.

## A bug in code that isn't merged

A failed manual case, an `e2e` finding or a security finding in an unmerged change is **fixed on the item's branch**, and the step that found it is run again. Don't suggest `/plannerq:fix` for it: that skill branches from the default branch, where the code doesn't exist yet. `/plannerq:fix <bug ID>` is for bugs in merged code.

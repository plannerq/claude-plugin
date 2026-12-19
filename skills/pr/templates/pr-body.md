<!-- Body of the pull request /plannerq:pr opens. Fill every section; write "none" rather than dropping one. Leave out this comment. -->
Closes [PLN-12](<link to the item>)

<!-- Use "Fixes" for a bug. If a check failed and the person chose to open the PR anyway, add a line here: "⚠ Opened with a failing check: <check>." -->

## What changed and why

<2–5 sentences or bullets: what the change does for users or developers, and why. Name the main files or modules.>

## Acceptance criteria

| # | Criterion | Result | Shown by |
|---|---|---|---|
| 1 | <short form of the checklist entry> | met / not met / can't tell | <file:line or test name> |

## Checks

| Check | Command | Result |
|---|---|---|
| Unit tests | `<command>` | passed / failed: <what failed> / skipped: <why> |
| Typecheck | `<command>` | … |
| Lint | `<command>` | … |

## Docs

<Pages changed in docs/dev and docs/manual, or "none needed".>

## Test cases

<!-- Titles stay as they are, but escaped so that they show unchanged: `\|` for a literal `|` in a cell, and outside code `\<` for `<` and `\*` for `*`. Leave out this comment. -->

| Case | Status | Automated in |
|---|---|---|
| PLN-20 "<case title>" | passed (Done) / not passed yet (<status>) | `<spec file> › "<test title>"` (one per test; add `expected to fail: <bug ID> "<bug title>"` where it is) or — |

<Or "No test cases.">

## Claude's review

<Reviewer and level, criteria met / not met / can't tell, findings filed with ID, title and status. Or "Not reviewed by Claude.">

**Already on `<default>`, not this change's work:** <bugs the review filed apart, with ID, title and status, or "none". Leave out this line when not reviewed by Claude.>

#!/usr/bin/env bash
# Checks run locally and in CI. Usage: scripts/check.sh
set -euo pipefail
cd "$(dirname "$0")/.."

fail=0
err() { echo "FAIL: $*" >&2; fail=1; }
need() { grep -q -- "$2" "$1" || err "$1 has lost a rule: $3"; }

OFFICIAL_MCP="https://app.plannerq.com/mcp"
SKILLS="pick fix pr flow story epic test-cases test-cases-init e2e e2e-init unit-tests dev-docs manual manual-init release-notes profile marketing-profile announce feature-page site-pages campaign-page review security-review"

# JSON files parse.
for f in .claude-plugin/plugin.json .claude-plugin/marketplace.json .mcp.json hooks/hooks.json; do
  node -e 'JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"))' "$f" 2>/dev/null || err "$f is not valid JSON"
done

# The MCP server is the official address, and the only one.
node -e '
  const m = JSON.parse(require("fs").readFileSync(".mcp.json", "utf8"));
  const names = Object.keys(m);
  if (names.length !== 1 || names[0] !== "plannerq") { console.error("one server named plannerq expected"); process.exit(1) }
  if (m.plannerq.type !== "http" || m.plannerq.url !== process.argv[1]) { console.error("url must be " + process.argv[1]); process.exit(1) }
' "$OFFICIAL_MCP" || err ".mcp.json must hold only plannerq → $OFFICIAL_MCP"

# The version has a changelog entry.
version=$(node -p 'require("./.claude-plugin/plugin.json").version')
grep -q "^## ${version//./\\.} " CHANGELOG.md || err "CHANGELOG.md has no entry for $version"

# Standard rules stay short: they cost context in every session (hook output is capped at 10,000 characters).
chars=$(wc -m < rules/standard-rules.md)
[ "$chars" -le 5000 ] || err "rules/standard-rules.md is $chars characters (limit 5000)"

# Each skill: SKILL.md with a matching name and a description; referenced files exist.
for s in $SKILLS; do
  f="skills/$s/SKILL.md"
  [ -f "$f" ] || { err "$f missing"; continue; }
  head -1 "$f" | grep -qx -- '---' || err "$f: no frontmatter"
  grep -qx "name: $s" "$f" || err "$f: name is not $s"
  grep -q '^description: .\{40,\}' "$f" || err "$f: description missing or too short"
  for ref in $(grep -o '\${CLAUDE_SKILL_DIR}/[A-Za-z0-9_./-]*' "$f" | sed 's/^\${CLAUDE_SKILL_DIR}\///' | sed 's/[.]$//' | sort -u); do
    [ -f "skills/$s/$ref" ] || err "$f refers to $ref, which does not exist"
  done
done
for d in skills/*/; do
  s=$(basename "$d")
  case " $SKILLS " in *" $s "*) ;; *) err "skills/$s is not in the list in scripts/check.sh" ;; esac
done

# Typed-only skills: pick creates branches; pr pushes and opens PRs; flow runs every step without asking;
# manual-init writes a whole manual.
for s in pick pr flow manual-init; do
  grep -qx 'disable-model-invocation: true' "skills/$s/SKILL.md" || err "$s must have disable-model-invocation: true"
done

# Only pr opens pull requests: pick and fix stop before the PR.
for s in pick fix; do
  grep -q 'gh pr create' "skills/$s/SKILL.md" && err "skills/$s/SKILL.md opens a pull request (gh pr create); that is /plannerq:pr's step"
  grep -q 'Stop before the pull request' "skills/$s/SKILL.md" || err "skills/$s/SKILL.md must stop before the pull request"
done

# flow runs the whole flow without check-ins, but never merges or deploys, files no items, stops for manual
# testing and at its gates, and records every stop on the item.
fl=skills/flow/SKILL.md
if grep -rn 'gh pr merge' skills rules; then
  err "a skill merges a pull request (gh pr merge, above); merging is always the person's"
fi
need $fl '^\*\*Typing this command is the person'"'"'s yes\*\* for every step it runs for this item' 'typing it is the yes, for this item only'
need $fl '\*\*It is never a yes for:\*\* merging, deploying, a migration against a shared database, anything in production, a force-push, filing items' 'what typing it never allows'
need $fl '\*\*It never merges\*\*' 'never merges'
need $fl 'This is the yes that standard rule 6 asks for before pushing and opening a pull request, for this item only' 'the yes for rule 6, for this item only'
need $fl '^- \*\*Never merge\*\* a pull request' 'never merges (guardrail)'
need $fl '^- \*\*It files no items\*\*' 'files no items'
need $fl '^- \*\*Story:\*\* `pick` → `test-cases`.*→ \*\*stop for manual testing\*\* → on the next run: `e2e` → `review` → `pr`' "a story's steps with the manual testing stop"
need $fl '^- \*\*Bug:\*\* `fix` → `review` → `pr`\. No test cases, no manual testing stop' "a bug's steps"
need $fl '^- \*\*Manual testing stop:\*\*.*The flow never runs the cases and never moves them' 'the manual testing stop'
need $fl '\*\*The plan isn'"'"'t waited on:\*\* save it as a comment on the item.*\*\*before any code\*\*' 'the plan saved before any code'
need $fl 'keep every finding \*\*within the item'"'"'s scope\*\*.*\*\*left for the PR body\*\*' 'review findings: fix in scope, list the rest'
need $fl '^## Gates' '## Gates'
for g in '1\. \*\*Not ready:\*\*' '2\. \*\*Blocked:\*\*' '3\. \*\*Uncommitted changes\*\*' '5\. \*\*A public report:\*\*' '8\. \*\*The plan needs\*\*' '10\. \*\*Behaviour looks wrong:\*\*' '11\. \*\*Checks still fail\*\*' '13\. \*\*A criterion isn'"'"'t met\*\*' '16\. \*\*Manual testing is due\*\*'; do
  need $fl "^$g" "the gate $g"
done
need $fl '^Before the first step, every run (nothing has changed yet' 'readiness and blockers before anything changes'
need $fl '^## The record' '## The record'
need $fl '^At every stop and at the end, \*\*one comment on the item\*\*' 'a comment at every stop'
need $fl '^## Where to start' '## Where to start (resume)'
need $fl '^The flow runs one item at a time\. \*\*Change nothing\*\*' 'an epic changes nothing'
need rules/standard-rules.md '`pick`, `pr`, `flow` and `manual-init` run only when typed' 'flow runs only when typed'
need rules/standard-rules.md 'tell the person to type `/plannerq:pr <ID>` or `/plannerq:flow <ID>`' 'tell the person to type flow'

# Skills Claude must be able to pick by itself: test-cases-init is the route for projects with no stories,
# e2e-init the route for projects with no Playwright setup, epic the route for features with several stories.
for s in test-cases-init e2e-init epic; do
  grep -q '^disable-model-invocation: true' "skills/$s/SKILL.md" && err "$s must not have disable-model-invocation: true"
done

# test-cases-init writes one wave at a time: the next wave waits until the earlier waves' cases are Done.
grep -q '^### 7.3 The gate' skills/test-cases-init/SKILL.md || err "skills/test-cases-init/SKILL.md has lost its wave gate (### 7.3 The gate)"

# test-cases-init's next wave doesn't plan behaviour a story's test case already tests.
grep -q '^- \*\*Story cases\.\*\* Stories written before this wave' skills/test-cases-init/SKILL.md || err "skills/test-cases-init/SKILL.md has lost the story-case check of 7.4 (- **Story cases.**)"

# test-cases reuses area cases only where test-cases-init wrote them; without them it works as before.
grep -q 'skip every step about area cases: the skill works as before' skills/test-cases/SKILL.md || err "skills/test-cases/SKILL.md has lost its no-area-cases branch (skip every step about area cases)"

# Every skill ends with the next step: named, never started, and never one that is already done. The order
# and the "already done" checks live in rules/next-step.md; the short form is standard rule 11.
ns=rules/next-step.md
for s in $SKILLS; do
  need "skills/$s/SKILL.md" '\*\*Next step\*\*, by `\${CLAUDE_SKILL_DIR}/../../rules/next-step.md`, named and never started' 'the next step line, by rules/next-step.md, named and never started'
done
need rules/standard-rules.md '^11\. \*\*Next step\.\*\*.*It only names it and never starts it\.' 'the next step (11)'
need rules/standard-rules.md '^11\. .*Never suggest a step that is already done' 'no step that is already done (11)'
need $ns '^- \*\*Suggest, never start\.\*\*' 'suggest, never start'
need $ns '\*\*one main command with the ID filled in\*\*.*At most \*\*one alternative\*\*' 'one command and at most one alternative'
need $ns '^- \*\*Never a step that is already done\*\*' 'never a step that is already done'
need $ns '^- \*\*Leave the line out\*\*' 'no line when nothing follows'
need $ns '^Story: `pick` → `test-cases` (a change users see) → run the cases by hand → `e2e` → `review` → `security-review` (only where it applies) → `pr` → a person reviews and merges\.$' "a story's order"
need $ns '^Task: `pick` → `review` → .*`pr` → a person reviews and merges\. Never `test-cases`' "a task's order"
need $ns '^Bug: `fix` → `review` → .*`pr` → a person reviews and merges\. Never `test-cases` or `e2e`' "a bug's order"
for step in test-cases e2e review security-review pr; do
  need $ns "^- \\*\\*\`$step\`:\\*\\* done when " "when $step is done"
done
need $ns '^- \*\*Run the cases by hand:\*\* done when no case of the story is open' 'when the manual run is done'
need $ns '\*\*the project has no e2e setup\*\*.*after the manual run the step is then `/plannerq:review <ID>`' 'no e2e setup: review after the manual run'
need $ns '\*\*newer than the last commit of the item'"'"'s branch, with nothing uncommitted\*\*' 'when a review is current'
need $ns '^A failed manual case.*\*\*fixed on the item'"'"'s branch\*\*.*Don'"'"'t suggest `/plannerq:fix`' 'a bug in code that is not merged'
need $ns '^\*\*First: is the item merged?\*\*.*an empty `origin/<default>..<branch>`.*are passed over' 'merged is checked first'
need $ns '^\*\*Kept findings\.\*\*.*the step is never `review`, `security-review` or `pr`' 'open kept findings before pr'
need $ns '^\*\*Uncommitted files come first\.\*\*.*\*\*that review again, not `pr`\*\*' 'uncommitted files before review and pr'
need $ns '\*\*a merge with code of its own does\*\*.*--remerge-diff' 'a merge resolved by hand counts as a commit'
need skills/security-review/SKILL.md '\*\*Before either:\*\* kept findings still open go by \*\*Kept findings\*\*' 'open findings before pr'
need $ns '^\*\*Kept findings\.\*\*.*\*\*Already fixed\*\*' 'fixed findings are moved to Done'
need skills/pr/SKILL.md '\*\*code has to change\*\*.*then `/plannerq:review <ID>`' "a failed check's fix is reviewed"
need skills/pr/SKILL.md 'never with `/plannerq:fix`' 'no fix skill for unmerged code'
need skills/e2e/SKILL.md '^- \*\*The story is merged\*\*.*`/plannerq:fix <bug ID>`' 'a merged story'
need skills/e2e/SKILL.md '^  3\. \*\*Another written area.*`/plannerq:e2e <Test area ID>`' 'the next area to automate'
need skills/e2e/SKILL.md '^  4\. \*\*Open cases marked `Automate: no`\*\*' 'manual runs after the areas to automate'
need skills/test-cases/SKILL.md '\*\*The story is merged:\*\* never `review`' 'a merged story'
need skills/epic/SKILL.md '\*\*Never a command for a pending stub\.\*\*' 'no command for a pending stub'
need skills/pick/SKILL.md '^2\. \*\*Pending stubs\*\*.*no command is suggested for them' 'no command for a pending stub'
need skills/pick/SKILL.md '\*\*Its tasks count as stories too\*\*, whether it has stories or not' "an epic's tasks"
need skills/pick/SKILL.md '^4\. \*\*No item under it at all:\*\*.*Never suggest that for an epic that has items' 'epic only for an empty epic'
need skills/pick/SKILL.md '\*\*In progress and assigned to someone else\*\*' "no teammate's story"
need skills/unit-tests/SKILL.md "the first unfinished step of the item's order" "unit-tests follows the item's order"
need $ns 'login, permissions, user input, payments or data export' 'where security-review applies'
need skills/pick/SKILL.md '^- A \*\*story\*\* with a change users see: `/plannerq:test-cases <ID>`' 'test-cases after a story users see'
need skills/pick/SKILL.md '^This skill builds one story or task, so an epic is never picked itself\. \*\*Change nothing\*\*' 'an epic changes nothing'
need skills/pick/SKILL.md '^1\. \*\*List its stories in delivery order\*\*' "an epic's stories in delivery order"
need skills/pick/SKILL.md '^3\. \*\*Next step:\*\* `/plannerq:pick <story ID>` for the first story' "an epic's first story"
need skills/fix/SKILL.md '^\*\*Next step\*\*.*`/plannerq:review <ID>`\..*Never `/plannerq:test-cases`' 'review after a fix, never test-cases'
need skills/story/SKILL.md '^- \*\*Ready:\*\* groom the story.*`/plannerq:pick <ID>`' 'groom, then pick'
need skills/story/SKILL.md '^- \*\*Not ready:\*\*.*`/plannerq:story <ID>` again' 'what to answer, then story again'
need skills/test-cases/SKILL.md 'if the project has no e2e setup\*\*.*\*\*`/plannerq:review <story ID>`\*\*' 'review after the manual run without an e2e setup'
need skills/e2e/SKILL.md '^- \*\*A story'"'"'s tests pass\*\*.*`/plannerq:review <story ID>`' 'review after e2e'
need skills/review/SKILL.md '^- \*\*Nothing kept, not merged yet\*\*.*still open\*\*.*anything uncommitted on the branch\*\* → commit it, then `/plannerq:review <ID>` again' 'open findings and uncommitted files before pr'
need skills/review/SKILL.md '^- \*\*Nothing kept:\*\* `/plannerq:pr <ID>`, only when none of these applies.*`/plannerq:security-review <ID>`' 'pr after a review, security-review as the alternative'
need skills/review/SKILL.md '^- \*\*Findings kept, not merged yet:\*\*.*`/plannerq:review <ID>` again' 'fix and review again'
need skills/review/SKILL.md '^- Each kept finding \*\*already on the default branch\*\*.*\*\*bug of its own\*\*.*no `parent`.*`relates_to` the item (never `caused_by`' 'findings already on the default branch: own bug, relates_to'
need skills/review/SKILL.md '^- \*\*Findings kept, not merged yet:\*\*.*Bugs filed as already on the default branch don.t count here' 'bugs on the default branch hold up no step'
need skills/review/SKILL.md '^5\. \*\*In the change or already on the default branch?\*\*.*Only a defect in existing code can be already on the default branch: missing tests or docs (step 4) and criteria not met (step 3) always count as in the change' 'missing tests, docs and unmet criteria are always in the change'
need skills/review/SKILL.md '\*\*The change\*\* is `git diff origin/<default>...<branch>` together with the diffs of the item.s merged pull requests.*merged or not' "the item's merged pull requests count as the change (PQ-488)"
need skills/review/SKILL.md 'open bug linked `relates_to` the item already describes.*\*\*already filed\*\*' 'findings already filed by an earlier review are recognised (PQ-489)'
need skills/review/SKILL.md 'unless it is \*\*already filed\*\* (step 5): then create nothing' 'no second bug for a finding already filed (PQ-489)'
need skills/review/SKILL.md '^- \*\*No level typed:\*\* the first review of an item passes no level\. A \*\*repeat review\*\*.*runs at `medium`\. A level the person types always wins' 'a repeat review without a level runs at medium (PQ-504)'
need skills/review/SKILL.md '\*\*Repeat review:\*\* with no level typed.*review summary comment.*pass `medium` as the level' 'a repeat review is recognised by its summary comment (PQ-504)'
need skills/flow/SKILL.md 'Its step 6 isn.t asked' "flow names review's ranking step"
need skills/security-review/SKILL.md '^- \*\*None kept, with an item.*is current by the rules; if not, `/plannerq:review <ID>`' 'no unreviewed commit reaches the PR'
need skills/pr/SKILL.md '^\*\*Next step\*\*.*a person reviews the pull request and merges it' 'a person reviews and merges'
need $ns '^\*\*Which code\.\*\*.*git fetch origin.*`origin/<branch>`, whichever exist\*\*' 'pushed commits count too'
need $ns '\*\*commits of its own after the merged ones\*\*.*--no-merges <branch> --not <headRefOid> origin/<default>' 'merging the default branch back is no new work'
need $ns '\*\*The branch is gone\*\*' 'a merged item whose branch is deleted'
need $ns '^- \*\*Run the cases by hand:\*\*.*\*\*leaving out those marked `to delete`\*\*' 'no manual run of cases to delete'
need $ns '\*\*the bugs linked `relates_to` a case of the story\*\*' 'bugs of failed cases and e2e are kept findings'
need $ns '\*\*a bug that is in code already on the default branch\*\*' 'a bug outside the change holds up no step'
need $ns '\*\*a commit made after the finding was filed changes the code it names\*\*.*\*\*the same step that found it, run after that commit' 'when a finding counts as fixed'
need $ns '^\*\*Before `pr`, look back at the cases\.\*\*.*\*\*then `/plannerq:e2e <ID>` if it is marked `Automate: yes`\*\*' 'cases before pr, automated where marked so'
need $ns '^\*\*Where `security-review` applies:\*\*.*or the item is a security bug' 'security-review for a security bug'
need skills/review/SKILL.md '^- \*\*Nothing kept, not merged yet\*\*.*\*\*a case of the story still open, or passed and not automated yet\*\*' 'cases before pr'
need skills/review/SKILL.md '^- \*\*Nothing kept:\*\*.*or the item is a security bug' 'security-review for a security bug'
need skills/review/SKILL.md '^2\. \*\*Run the built-in review\.\*\* `git fetch origin` first' 'the review covers what was pushed'
need skills/security-review/SKILL.md 'run `git fetch origin` and, if the branch is behind' 'the security review covers what was pushed'
need skills/security-review/SKILL.md '^- \*\*Bugs kept only outside the change (`relates_to`' 'bugs outside the change'
need skills/security-review/SKILL.md 'before `pr`, look back at the cases' 'cases before pr'
need skills/e2e/SKILL.md "^- \*\*A story's test shows an app bug\*\*, also when marked as expected to fail: fix it on the story's branch" 'an app bug is fixed before review'
need skills/test-cases/SKILL.md '\*\*Only with no setup, a case marked `Automate: yes` and a product Playwright can test\*\*' 'e2e-init only with something to automate'
need skills/test-cases-init/SKILL.md '`/plannerq:e2e-init`, only if a case is marked `Automate: yes` and Playwright can test' 'e2e-init only with something to automate'
if grep -nE '`/plannerq:pr <ID>`' skills/pick/SKILL.md skills/fix/SKILL.md; then
  err "pick and fix suggest test-cases or review, not /plannerq:pr <ID> (above)"
fi

# A story's case is run by hand first; e2e automates it only after it passed and never changes its status.
# Area cases move to Done only after asking once, and only those whose tests passed.
tc=skills/test-cases/rules.md
e2e=skills/e2e/SKILL.md
need $tc '^## Case lifecycle' '## Case lifecycle'
need $tc '^\*\*A story'"'"'s case is run by a person first, and automated only after it passed\.\*\*' 'run by a person first'
need $tc '^3\. \*\*Passed:\*\* the tester ticks the steps and moves the case to \*\*Done\*\*' 'a passed case moves to Done'
need $tc '^4\. \*\*Failed:\*\* the case stays open, and the bug filed for it is linked to it (`relates_to` the case)' 'a failed case stays open with its bug linked'
need $tc '^5\. \*\*Automated:\*\*.*that are Done and marked `Automate: yes`\. The case keeps its status' 'only passed cases are automated'
need $tc 'a local app that uses production data counts as production' 'local with production data counts as production'
need $tc 'no skill does it' 'no skill moves a story case to Done'
need $tc '^\*\*A case is a story'"'"'s case unless its parent is a `Test area:` task\.\*\*' "which cases are a story's"
sed -n '/^## /p' $tc | sed -n '4p' | grep -qx '## Case lifecycle' || err "$tc: Case lifecycle must stay the fourth section; $e2e reads the first four"
need $e2e 'first four sections' 'reading the Case lifecycle'
need skills/test-cases/SKILL.md '^\*\*Next step\*\*.*test by hand, then automate' 'the manual run before automation'
need skills/test-cases/SKILL.md 'uses production data, \*\*warn first\*\*' 'the production data warning'
need skills/test-cases/SKILL.md '^2\. \*\*Passed:\*\* tick the steps and move the case to Done\. \*\*Failed:\*\* leave the case open and link the bug' 'what to do with passed and failed cases'
need skills/test-cases/SKILL.md '^3\. \*\*Then `/plannerq:e2e <story ID>`\*\*' 'the e2e suggestion comes after the manual run'
need skills/test-cases/SKILL.md 'Don'"'"'t run the cases and don'"'"'t start `/plannerq:e2e`' 'never starting e2e'
need $e2e '^     - \*\*Automating now:\*\* Done and `Automate: yes`' 'which story cases are automated'
need $e2e '^     - \*\*Test by hand first:\*\* open' 'listing open cases'
need $e2e '^     - \*\*Manual only:\*\*.*\*\*Never automated\*\*' 'Automate: no is never automated'
need $e2e 'Ask \*\*once for that case\*\*' 'the question for an open case'
need $e2e 'naming the case isn'"'"'t the yes' 'naming a case is not the yes'
need $e2e '^   - \*\*No story case has passed yet\*\*.*\*\*write no test\*\*' 'writing no test before a case passed'
need $e2e 'say that it is \*\*open again\*\*' 'a case open again'
need $e2e '^   - \*\*A story'"'"'s case that passed by hand:\*\* say that the two results disagree' 'the manual result and the test disagree'
need $e2e '\*\*Don'"'"'t change the case'"'"'s status\*\*' 'a disagreement leaves the status'
need $e2e '^   - \*\*Keep the assertion\*\*' 'keeping the assertion'
need $e2e 'also `relates_to` \*\*the case itself\*\*' 'linking the bug to the case'
need $e2e '^8\. \*\*Move passing area cases to Done\.\*\* Only for cases whose parent is a `Test area:` task.*\*\*keeps its status, whatever its test says\*\*.*ask \*\*once\*\*' '8. Move passing area cases to Done, asking once'
need $e2e '^- \*\*A case marked `Automate: no` is never automated\*\*' 'the Automate: no guardrail'
need $e2e '^- \*\*A story'"'"'s case is automated, or its test rewritten, only when it is Done\*\*' 'the only-passed-cases guardrail'
need $e2e '^   - \*\*Nothing to automate:\*\*' 'what to do with nothing to automate'
need $e2e 'only when \*\*Nothing to automate\*\* doesn'"'"'t apply' 'when no story case has passed yet'
need $e2e 'rewriting its test needs the yes to the question below' 'rewriting the test of a case open again'
need $e2e '\*\*Whenever you tell the person to run cases by hand\*\*' 'the environment for a manual run'
need $e2e 'open cases marked `Automate: no`, to run by hand\*\*' "an area's manual cases in the summary"
need $tc '^\*\*Where to run by hand\.\*\*.*\*\*warn first\*\*' 'where to run by hand'
need $tc '^\*\*A Done case whose steps change hasn'"'"'t passed as it now stands\*\*' 'a changed Done case needs a new run'
need skills/test-cases/SKILL.md '\*\*and every Done case this run changed\*\*' 'changed Done cases in the hand-off'
need $e2e '^- \*\*This skill never changes the status of a story'"'"'s case\.\*\*' 'the status guardrail'
need $e2e '^- \*\*An area case moves to Done only when all its tests passed' 'the area case guardrail'

# An app bug switches off one check, not the whole case.
need $e2e 'for the failing check only\*\*, never for the rest of the case' 'an expected failure is for the failing check only'
need $e2e '^     - \*\*Split it off:\*\* move the failing check, and only the steps that depend on it' 'splitting off the failing check'
need $e2e '\*\*Every other check stays in the case'"'"'s main test, unmarked\*\*' 'the other checks keep running'

# e2e hands a missing or blocked Playwright setup over to e2e-init: it suggests it and stops, writes no test,
# and never starts e2e-init or sets Playwright up itself.
need $e2e '^2\. \*\*Check the setup\*\* before writing anything.*a missing or blocked setup runs nothing' '2. Check the setup, before any test is written or run'
need $e2e '^   - \*\*No Playwright setup\*\*.*\*\*suggest `/plannerq:e2e-init`\*\*, and stop\. Write no test' 'no setup: suggest e2e-init, stop, write no test'
need $e2e '^   - \*\*Setup present, but blocked:\*\*.*\*\*is production or shares production data\*\*.*\*\*suggest `/plannerq:e2e-init`\*\*.*Write no test and run none' 'a blocked setup: suggest e2e-init, write and run nothing'
need $e2e 'It only \*\*suggests\*\* that skill: it never starts it' 'suggesting e2e-init, never starting it'
need $e2e '^- \*\*Never start `/plannerq:e2e-init`\*\*' 'the never-start-e2e-init guardrail'
need $e2e '^- \*\*Never run tests against production\*\* or anything that shares production data, whatever the profile' 'never production, no exceptions'
need $e2e '^- \*\*Stopped at step 2\*\*.*`/plannerq:e2e-init`' 'the next step after a missing or blocked setup'
if grep -niE 'minimal setup|propose .*(config|setup)' $e2e; then
  err "$e2e sets Playwright up itself again (above); it suggests /plannerq:e2e-init instead"
fi
if grep -niE '(run|start|invoke|call|launch)(s|ing)? (the )?(skill )?`?(/plannerq:)?e2e-init|Skill.*e2e-init' $e2e | grep -viE 'never'; then
  err "$e2e starts e2e-init (above); it only suggests it"
fi
need $e2e '^     - \*\*It can'"'"'t be split off\*\*.*only after a yes to the lost criteria or planned lines' 'a yes before a whole test is marked'
need $e2e '\*\*Before you ask, name the criteria or planned lines\*\*' 'naming the criteria that lose their check'
need $e2e '\*\*Only once there is a bug for it\*\*' 'no expected failure without a bug'
need $e2e '\*\*in its body, right before the failing assertion\*\*' 'test.fail() right before the failing assertion'
need $e2e '\*\*fails at that assertion\*\*' 'checking where the split test fails'
need $e2e '\*\*For each check marked as expected to fail in step 7\*\*, also when the case was automated in an earlier run' 'recording every expected failure on its case'
need skills/pr/SKILL.md 'ends in `(expected to fail: <bug ID> "<bug title>")` (older comments have the title without quotes)' 'showing expected failures in the PR body, in both forms'
need skills/pr/templates/pr-body.md 'expected to fail: <bug ID> "<bug title>"' 'showing expected failures in the PR body'
need skills/pr/SKILL.md '^   - \*\*Claude.s review:\*\*.*bugs it lists apart as already on the default branch.*not this change.s work.*don.t count as left open' 'pr lists bugs already on the default branch apart'
need skills/pr/templates/pr-body.md 'Already on `<default>`, not this change.s work' 'PR body lists bugs already on the default branch apart'
need $e2e 'also one split off in step 7' 'a split-off failure keeps an area case open'
# One green run isn't enough: new and changed tests run again with --repeat-each before Done is offered, and
# every test.fail() test's error is read and compared with its bug (PQ-207).
need $e2e '\*\*Run new and changed tests several times\*\*.*--repeat-each=3 --retries=0' 'repeating new tests before saying they pass'
need $e2e '\*\*Check why each `test.fail()` test failed\*\*.*`errorLocation`' 'checking why a test.fail() test failed'
need $e2e 'After the repeated runs of step 6' 'offering Done only after the repeats'
need $e2e 'failed for another reason than its bug' 'a test.fail() test that failed for another reason keeps its case open'

# e2e-init never runs against production: the gate comes before any change, and secrets stay names only.
grep -q '^## 3\. Environment: the gate' skills/e2e-init/SKILL.md || err "skills/e2e-init/SKILL.md has lost its environment gate (## 3. Environment: the gate)"
grep -q 'stop \*\*without changing any file\*\*' skills/e2e-init/SKILL.md || err "skills/e2e-init/SKILL.md no longer stops without changing files when no environment is safe"
grep -q '^- \*\*Secrets are names only\.\*\*' skills/e2e-init/SKILL.md || err "skills/e2e-init/SKILL.md has lost its names-only rule (- **Secrets are names only.**)"
grep -q 'PRODUCTION_MARKERS' skills/e2e-init/templates/playwright.config.ts || err "skills/e2e-init/templates/playwright.config.ts has lost its production guard"
grep -q 'reuseExistingServer: false' skills/e2e-init/templates/playwright.config.ts || err "skills/e2e-init/templates/playwright.config.ts must not reuse a running dev server"
# The dev server counts as up only when the page it waits on answers 200-403. An auth middleware answers a
# signed-out request for a protected page (Clerk: 404), so waiting on the bare base URL times out (PQ-199).
if grep -nE '^\s*url: (baseURL|`\$\{baseURL\}`),?\s*$' skills/e2e-init/templates/playwright.config.ts; then
  err "skills/e2e-init/templates/playwright.config.ts waits on the base URL (above); wait on a page that needs no sign-in"
fi
grep -qF 'url: `${base.origin}<page that needs no sign-in' skills/e2e-init/templates/playwright.config.ts || err "skills/e2e-init/templates/playwright.config.ts must wait on a page that needs no sign-in"
# The config template, loaded for several base URLs: a local base URL's port is the dev server's port (PQ-200).
node scripts/check-config-template.mjs >&2 || err "skills/e2e-init/templates/playwright.config.ts: scripts/check-config-template.mjs failed (above)"
grep -q 'E2E_PORT' skills/e2e-init/templates/playwright.config.ts && err "skills/e2e-init/templates/playwright.config.ts sets the server port apart from the base URL (E2E_PORT)"
need skills/e2e-init/SKILL.md "the dev command on \*\*the base URL's port\*\*" 'the dev server starts on the base URL'"'"'s port'
# A dev server compiles routes on first visit: one worker and longer timeouts with it (PQ-203; the script
# above checks the template's values).
need skills/e2e-init/SKILL.md '\*\*time for first-visit compiles\*\*.*\*\*one worker\*\*, 60 s per test, 120 s for the login setup' 'time for first-visit compiles with a dev server'
need skills/e2e-init/checklist.md "Playwright's default timeouts.*several workers against such a dev server" 'check mode flags default timeouts with a dev server'

# Every `playwright install` first deletes the cached browser builds no Playwright installation references
# any more ("Removing unused browser"): skip it when the build is there, else name what it would remove (PQ-205).
need skills/e2e-init/SKILL.md '`playwright install --dry-run chromium`' 'checking for the browser build before installing'
need skills/e2e-init/SKILL.md 'PLAYWRIGHT_SKIP_BROWSER_GC=1' 'keeping other builds with PLAYWRIGHT_SKIP_BROWSER_GC'
need skills/e2e-init/SKILL.md '^4\. \*\*Install browsers\*\* only if step 4 found the build missing' 'installing only a missing build'

# Saved sessions stay out of git also in a monorepo package: a .gitignore pattern with a slash in the middle
# (playwright/.auth/) matches only next to that .gitignore, so the entry is **/playwright/.auth/, and the
# skill checks with git check-ignore once the login setup has saved its files (PQ-201).
need skills/e2e-init/SKILL.md '^- \*\*`.gitignore`:\*\* `\*\*/playwright/.auth/`' 'the .gitignore entry **/playwright/.auth/'
need skills/e2e-init/checklist.md '^14\. \*\*`.gitignore`:\*\* `\*\*/playwright/.auth/`' 'check mode expects **/playwright/.auth/'
need skills/e2e-init/SKILL.md '^6\. \*\*Check that the saved sessions are ignored\*\*.*`git check-ignore -v`' 'checking the saved sessions with git check-ignore'
grep -q 'a page that needs no sign-in' skills/e2e-init/SKILL.md || err "skills/e2e-init/SKILL.md must say webServer waits on a page that needs no sign-in"
grep -q 'needs no sign-in' skills/e2e-init/checklist.md || err "skills/e2e-init/checklist.md must check that webServer waits on a page that needs no sign-in"

# Nothing falls back to a local env file: the config empties the names the test run doesn't set, and the
# Clerk recipe turns off clerkSetup()'s own .env.local / .env loading and passes the keys itself.
grep -q 'FALLBACK_ENV_FILES' skills/e2e-init/templates/playwright.config.ts || err "skills/e2e-init/templates/playwright.config.ts must empty the env files' names the test run doesn't set (FALLBACK_ENV_FILES)"
grep -q 'clerkSetup({ dotenv: false, publishableKey, secretKey })' skills/e2e-init/references/login.md || err "skills/e2e-init/references/login.md must call clerkSetup({ dotenv: false, publishableKey, secretKey })"
if grep -n 'clerkSetup()' skills/e2e-init/references/login.md | grep -v '`clerkSetup()`'; then
  err "skills/e2e-init/references/login.md calls clerkSetup() with its defaults (above), which load .env.local and .env"
fi
grep -q 'loads `.env.local` and `.env`' skills/e2e-init/references/login.md || err "skills/e2e-init/references/login.md must warn that @clerk/testing loads .env.local and .env"
grep -q 'clerkSetup()` with its defaults' skills/e2e-init/checklist.md || err "skills/e2e-init/checklist.md must flag clerkSetup() with its defaults as risky"

# e2e-init's gate compares the repository's migrations with the test database (read only), names the missing
# ones and runs no test until they are applied; it never applies them without a yes.
need skills/e2e-init/SKILL.md '^8\. \*\*Migrations\.\*\*.*\*\*read only\*\*' 'the gate compares migrations with the test database, read only'
need skills/e2e-init/SKILL.md '\*\*name each missing migration\*\*' 'the gate names each missing migration'
need skills/e2e-init/SKILL.md '\*\*No test runs\*\* until the test database has every migration' 'no test runs while migrations are missing'
need skills/e2e-init/SKILL.md 'Applying them is a migration against a shared database:.*only after a yes' 'migrations applied only after a yes'
need skills/e2e-init/SKILL.md '^3\. \*\*Check the migrations again\*\*' 'the smoke test step checks the migrations again'
need skills/e2e-init/checklist.md 'test database is behind the repository'"'"'s migrations' 'check mode reports a test database that is behind'

# e2e-init's test data never deletes what the tests didn't create; its CI step never sets secrets.
grep -q '^- \*\*Never delete data the tests didn'"'"'t create\.\*\*' skills/e2e-init/SKILL.md || err "skills/e2e-init/SKILL.md has lost its rule (- **Never delete data the tests didn't create.**)"
grep -q '^## 6\. Test data' skills/e2e-init/SKILL.md || err "skills/e2e-init/SKILL.md has lost its test data step (## 6. Test data)"
grep -q 'Never delete by searching for a name, a prefix or all records of a kind' skills/e2e-init/templates/fixtures.ts || err "skills/e2e-init/templates/fixtures.ts must remove only the records it created"
# A secret key goes out with Node's fetch (Playwright's request sends the browser's user agent and
# Supabase refuses it), sb_secret_ keys in apikey only; a failed cleanup shows in the run's output.
grep -q 'await fetch(' skills/e2e-init/templates/fixtures.ts || err "skills/e2e-init/templates/fixtures.ts must send a secret key with Node's fetch"
grep -q 'never with `page.request` or the `request` fixture' skills/e2e-init/templates/fixtures.ts || err "skills/e2e-init/templates/fixtures.ts must keep secret keys out of Playwright's request"
grep -q 'sb_secret_… keys go in `apikey` only' skills/e2e-init/templates/fixtures.ts || err "skills/e2e-init/templates/fixtures.ts must put sb_secret_ keys in apikey only"
grep -q 'console.error(`cleanup failed' skills/e2e-init/templates/fixtures.ts || err "skills/e2e-init/templates/fixtures.ts must print a failed cleanup, not only annotate it"
grep -q "with Node's \`fetch\`, never Playwright's \`request\`" skills/e2e-init/SKILL.md || err "skills/e2e-init/SKILL.md's test data step must send secret keys with Node's fetch"
grep -q 'printed in the run.s output' skills/e2e-init/SKILL.md || err "skills/e2e-init/SKILL.md's test data step must print failed cleanups"
grep -q 'the skill never sets them' skills/e2e-init/SKILL.md || err "skills/e2e-init/SKILL.md must say the skill never sets CI secrets"
grep -q '\*\*The skill never sets a secret and never prints a value\.\*\*' skills/e2e-init/SKILL.md || err "skills/e2e-init/SKILL.md's CI step must list secret names only and never set one"
grep -q "\*\*don't write a file\.\*\*" skills/e2e-init/SKILL.md || err "skills/e2e-init/SKILL.md's CI step must describe the steps, not write a file, for a CI other than GitHub Actions"
grep -q '^  pull_request:' skills/e2e-init/templates/e2e.yml || err "skills/e2e-init/templates/e2e.yml must run on pull requests"
grep -q 'if: failure()' skills/e2e-init/templates/e2e.yml || err "skills/e2e-init/templates/e2e.yml must upload the report and traces on failure"
# The runner is pinned: ubuntu-latest moves to versions the installed Playwright may not support.
grep -qE '^    runs-on: ubuntu-[0-9]+\.[0-9]+$' skills/e2e-init/templates/e2e.yml || err "skills/e2e-init/templates/e2e.yml must pin the runner to an Ubuntu version (runs-on: ubuntu-NN.NN), not ubuntu-latest"
need skills/e2e-init/SKILL.md 'Ubuntu versions the installed Playwright supports' 'pin the CI runner to an Ubuntu version Playwright supports'
need skills/e2e-init/checklist.md '`ubuntu-latest`' 'an unpinned CI runner is risky'
if grep -nE '^\s+[A-Z_]+: [^$<]' skills/e2e-init/templates/e2e.yml | grep -v 'E2E_RUN_ID'; then
  err "skills/e2e-init/templates/e2e.yml sets a variable to something other than a secret (above)"
fi

# Skills that check in the app do it locally and look only: the local app may use a production database.
for s in manual-init test-cases-init; do
  f="skills/$s/SKILL.md"
  grep -q '^- \*\*Local development only\.\*\*' "$f" || err "$f has lost the local-only rule (- **Local development only.**)"
  grep -q '^- \*\*Look only, never save\.\*\*' "$f" || err "$f has lost the look-only rule (- **Look only, never save.**)"
done
grep -q 'never open any URL other than the local app' skills/test-cases-init/templates/area-brief.md || err "skills/test-cases-init/templates/area-brief.md has lost its look-only rules"

# epic saves nothing before the outline is approved, keeps existing stories and marks stubs visibly
# (PlannerQ drops HTML comments); story and epic hand over to each other only after asking.
grep -q '^- \*\*Nothing is written to PlannerQ before the outline is approved\.\*\*' skills/epic/SKILL.md || err "skills/epic/SKILL.md has lost its approval rule (- **Nothing is written to PlannerQ before the outline is approved.**)"
grep -q '^- \*\*Existing stories stay as they are\*\*' skills/epic/SKILL.md || err "skills/epic/SKILL.md has lost its rule (- **Existing stories stay as they are**)"
# A stopped run resumes: only pending stubs are written, stories written earlier keep their text,
# and story leaves a pending stub alone.
need skills/epic/SKILL.md '^4\. \*\*Pending stubs: resume\.\*\*' 'resume a stopped run'
need skills/epic/SKILL.md '\*\*skip steps 1 to 3\*\*' 'a resumed run skips the outline'
need skills/epic/SKILL.md 'only the pending stubs get a subagent' 'a resumed run writes only pending stubs'
need skills/epic/SKILL.md 'Fixes go only into the stories written in this run' 'stories written earlier keep their text'
need skills/epic/SKILL.md '\*\*offer to write them again now\*\*' 'offer to write failed stories again'
need skills/epic/SKILL.md '^- \*\*Stories list:\*\* every line' 'report Stories lines with no story'
need skills/story/SKILL.md '\*\*A pending stub\*\*.*change nothing and stop.*`/plannerq:epic <parent ID>`' 'leave a pending stub to epic'
grep -q "can't resume" skills/epic/SKILL.md && err "skills/epic/SKILL.md still says it can't resume a run"
head -1 skills/epic/templates/stub.md | grep -qx '`epic: pending`' || err "skills/epic/templates/stub.md must start with the marker line \`epic: pending\`"
for s in story epic; do
  grep -q 'Never start it without the yes\.' "skills/$s/SKILL.md" || err "skills/$s/SKILL.md must ask before handing over (Never start it without the yes.)"
  grep -qE 'story/rules\.md|\{CLAUDE_SKILL_DIR\}/rules\.md' "skills/$s/SKILL.md" || err "skills/$s/SKILL.md must read skills/story/rules.md"
done

# The story rules live in one file; other skills point to it instead of copying it.
grep -q '^- Every "In scope" line has an acceptance criterion, or a note why it needs none\.' skills/story/rules.md || err "skills/story/rules.md: the Definition of Ready has lost its in-scope rule"
grep -q '^- \*\*New items are always saved in Backlog\*\*' skills/story/rules.md || err "skills/story/rules.md has lost its Backlog rule"

# Story points: the guidance is in the rules, the rule for work without a skill in the standard rules,
# and every skill that creates stories, tasks or bugs sets or shows them.
grep -q '^## Story points' skills/story/rules.md || err "skills/story/rules.md has lost its section (## Story points)"
grep -q '^\*\*What they cover:\*\* all the work up to the merged PR' skills/story/rules.md || err "skills/story/rules.md no longer says points cover all the work up to the merged PR"
grep -q '^\*\*Counting the e2e work\.\*\*' skills/story/rules.md || err "skills/story/rules.md no longer counts the e2e work"
grep -q '^\*\*Minimum of 5\*\*' skills/story/rules.md || err "skills/story/rules.md has lost the minimum of 5"
grep -q '^\*\*Changing points\.\*\*.*old → new' skills/story/rules.md || err "skills/story/rules.md must ask before changing existing points"
grep -q '^\*\*For scale:\*\* first-time e2e setup' skills/story/rules.md || err "skills/story/rules.md has lost its reference size (**For scale:**)"
grep -q 'For scale: first-time e2e setup' rules/standard-rules.md || err "rules/standard-rules.md has lost its reference size (For scale)"
grep -q '^10\. \*\*Story points\.\*\*.*at least 5' rules/standard-rules.md || err "rules/standard-rules.md has lost its story points rule (10)"
grep -q 'story points with the one-line reason' skills/story/SKILL.md || err "skills/story/SKILL.md must show the points and their reason in the draft"
grep -q 'fields: { story_points: <n> }' skills/epic/templates/story-brief.md || err "skills/epic/templates/story-brief.md must save the points"
grep -q 'only after a yes\*\*, separate from the answer' skills/epic/SKILL.md || err "skills/epic/SKILL.md must ask before changing points at the hand-off"
for s in story epic review security-review e2e; do
  grep -qi 'story points' "skills/$s/SKILL.md" || err "skills/$s/SKILL.md no longer mentions story points"
done
for f in skills/*/SKILL.md; do
  grep -q '^A story is ready only when all of these hold' "$f" && err "$f copies the story rules; point to skills/story/rules.md instead"
done

# The test case rules live in one file; other skills point to it instead of copying it.
for f in skills/*/SKILL.md; do
  grep -q '^- \*\*Title:\*\* names the run, in the words users see' "$f" && err "$f copies the test case rules; point to skills/test-cases/rules.md instead"
done

# A case is one run with one setup, not one per criterion; several criteria or planned lines share a case.
tc=skills/test-cases/rules.md
grep -q '^- \*\*One run a tester does with one setup:\*\*' "$tc" || err "$tc no longer says a case is one run with one setup"
grep -q '^- \*\*Title:\*\* names the run' "$tc" || err "$tc: a case's title must name the run"
grep -q '^## One run, one case' "$tc" || err "$tc has lost its section (## One run, one case)"
grep -q '^- \*\*Group by setup\.\*\*' "$tc" || err "$tc has lost its rule (- **Group by setup.**)"
for w in 'the \*\*role\*\*' 'the \*\*starting state\*\*' 'the \*\*environment\*\*' 'the \*\*outcome\*\*' '\*\*automate or not:\*\*'; do
  grep -q "^  - $w" "$tc" || err "$tc: the split rule has lost a reason (  - $w)"
done
grep -q '^- \*\*About 15 steps at most\.\*\*.*split by stage of the flow' "$tc" || err "$tc has lost its size rule (- **About 15 steps at most.**)"
grep -q '^- \*\*No screen\*\*.*one case per test run setup' "$tc" || err "$tc has lost its rule for work without a screen (- **No screen**)"
grep -q '^- \*\*Many to one\.\*\*' "$tc" || err "$tc has lost its rule (- **Many to one.**)"
grep -q '^Grouping never drops a check' "$tc" || err "$tc must say that grouping never drops a check"
if grep -rniE 'one behaviour per case|title: "<one behaviour>"' skills/test-cases skills/test-cases-init; then
  err "a case is one run with one setup, not one behaviour (above)"
fi
grep -q '"<n> cases cover <m> criteria"' skills/test-cases/SKILL.md || err "skills/test-cases/SKILL.md must say how many cases cover how many criteria"
grep -q 'one row per criterion, all of them' skills/test-cases/SKILL.md || err "skills/test-cases/SKILL.md: the comment must map every criterion to its case"
grep -q '^- <one line per acceptance criterion' skills/test-cases/templates/test-case.md || err "skills/test-cases/templates/test-case.md: Covers must list every criterion"
grep -q 'share one case, by \*\*One run, one case\*\* in the rules' skills/test-cases-init/templates/area-brief.md || err "skills/test-cases-init/templates/area-brief.md must let lines with the same setup share one case"
grep -q 'so that every planned line names its case' skills/test-cases-init/templates/area-brief.md || err "skills/test-cases-init/templates/area-brief.md: the area description must name the case for each line"

# A wrong-looking step never takes the run's other checks with it.
init=skills/test-cases-init/SKILL.md
brief=skills/test-cases-init/templates/area-brief.md
only='only (\*\*)?that step and the steps that depend on it'
for f in "$tc" "$init"; do
  grep -qE "$only" "$f" || err "$f: a wrong-looking step must not take the run's other checks with it"
done
[ "$(grep -oE "$only" "$brief" | wc -l)" -eq 2 ] || err "$brief: steps 2 and 4 must leave out only the wrong-looking step and what depends on it"
if grep -rnE 'leave the case out or stop it|leave that case or step out|if it hangs on that step' skills; then
  err "a wrong-looking step drops a whole case (above); leave out only that step and what depends on it"
fi

# Finishing an area looks at what each case's steps check, and no two cases share a title.
grep -q '\*\*only for what its steps check\*\*' "$brief" || err "$brief: an existing case covers a line only for what its steps check"
grep -q '\*\*No two cases of a story or an area have the same title:\*\*' "$tc" || err "$tc: cases of a story or an area need different titles"

# The environment is part of a run's setup everywhere the setup is named.
grep -q '^- \*\*Group by setup\.\*\*.*test data and an environment' "$tc" || err "$tc: grouping must name the environment"
grep -q '(role, starting state, test data, environment) and have the same level' "$brief" || err "$brief: a setup includes the environment"
grep -q 'share role, starting state, test data, environment, level' "$init" || err "$init: merging must compare the environment"
grep -q 'its setup (role, starting state and environment)' skills/test-cases/SKILL.md || err "skills/test-cases/SKILL.md: the proposed setup must name the environment"

# Merging cases keeps the records right and marks the leftover, so no skill takes it for a real case.
for n in '1. \*\*The case that stays\*\*' '2. \*\*The area task:\*\*' '3. \*\*The other case:\*\*' '4. \*\*Check again\*\*'; do
  grep -q "^  $n" "$init" || err "$init: merging has lost a step (  $n)"
done
grep -q '`Automate: no — to delete: merged into <ID> "<title>"`' "$init" || err "$init must mark a merged-away case to delete"
grep -q '`Automate: no — to delete: repeats <ID> "<title>"`' "$init" || err "$init must mark a dropped duplicate to delete"
grep -q "^- \*\*Cases to delete\.\*\*.*don't reuse, extend, link, automate or change it" "$tc" || err "$tc has lost its rule (- **Cases to delete.**)"
[ "$(grep -c '^- \*\*To delete:\*\*' "$init")" -eq 2 ] || err "$init: both hand-offs (6 and 7.7) must list the cases to delete"

grep -q '\*\*only when every check in it is in the other case\*\*' "$init" || err "$init: a duplicate is dropped only when no check is lost"

# Counts of planned lines are estimates, never a limit.
if grep -rnE '[Uu]p to <|most (cases )?it can become' skills/test-cases-init; then
  err "a count of planned lines is shown as a limit (above); it is an estimate"
fi
for f in "$init" skills/test-cases-init/templates/outline.md skills/test-cases-init/templates/next-wave.md; do
  grep -q 'an estimate' "$f" || err "$f must say that the case count is an estimate"
done

# A criterion in an area case's Covers names its story; the PR body names a case by its title.
grep -q '^\*\*Also covers:\*\* <story ID> "<story title>"$' skills/test-cases/templates/test-case.md || err "skills/test-cases/templates/test-case.md: an extended area case must name the story of each criterion"
grep -q '\*\*Also covers:\*\* group for this story' skills/test-cases/SKILL.md || err "skills/test-cases/SKILL.md must add an Also covers group when it changes an area case"

# An area case's cover wins over grouping (PQ-270): criteria are marked against area cases before
# the checks are grouped, and a covered criterion stays out of new cases even when their run passes it.
need skills/test-cases/SKILL.md '^3\. \*\*Mark, then group\.\*\*' 'marking against area cases comes before grouping'
need skills/test-cases/SKILL.md 'no step of a new case checks it and no \*\*Covers\*\* line names it, even when a new case'"'"'s run passes the same screen' 'a covered criterion stays out of new cases'
need skills/test-cases/SKILL.md '\*\*Then group\*\* the checks still left' 'only what area cases leave is grouped'
# Without area cases nothing is marked, and every check is still grouped into runs (PQ-272).
grep -q 'only the checks still left (criteria marked new' skills/test-cases/SKILL.md && err "skills/test-cases/SKILL.md must group every check when there are no area cases, not only criteria marked new"
need skills/test-cases/SKILL.md '\*\*All of them when no area cases were found\*\*' 'every check is grouped when there are no area cases'
need skills/test-cases/SKILL.md 'Grouping the checks into runs (step 3 of Steps) isn'"'"'t one of them: it applies to every check' 'grouping is not an area-case step'
need skills/test-cases/rules.md 'What an existing case already tests is not a check to group' 'existing cover is not regrouped'

# A story case written before PQ-270 (or by hand) that repeats an area case is flagged too (PQ-271):
# its existing cases are compared with the area cases, not skipped as cover.
grep -q 'Skip cases that already exist under the story' skills/test-cases/SKILL.md && err "skills/test-cases/SKILL.md must compare the story's existing cases with area cases, not skip them"
need skills/test-cases/SKILL.md '\*\*A case of the story repeats an area case:\*\*' 'existing story cases are compared with area cases'
need skills/test-cases/SKILL.md 'propose taking it out of the story'"'"'s case' 'a repeat in a story case is proposed for removal'
need skills/test-cases/SKILL.md '\*\*Taken out of story cases:\*\*' 'the story comment names criteria taken out of story cases'
grep -q '^| PLN-20 "<case title>" |' skills/pr/templates/pr-body.md || err "skills/pr/templates/pr-body.md must name a case by its title"

# Test cases are items of type test_case: written and found by type, never by a "Test:" title, and the
# skills stop when the type is off (they never fall back to tasks).
tc=skills/test-cases/rules.md
grep -q '^- A PlannerQ item of type \*\*test case\*\* (`type: test_case`)' "$tc" || err "$tc no longer says a case is of type test_case"
grep -q '^## The Test case type must be on' "$tc" || err "$tc has lost its section (## The Test case type must be on)"
grep -q 'Never write cases as tasks instead' "$tc" || err "$tc must not fall back to tasks when the type is off"
grep -q '^- \*\*By type, never by title:\*\* `list_items` with `type: \["test_case"\]`' "$tc" || err "$tc has lost its rule (- **By type, never by title:**)"
grep -q 'is \*\*not a case\*\*: don'"'"'t count, reuse, extend, automate or change it' "$tc" || err "$tc must say that an old Test: task is not a case"
for s in test-cases test-cases-init e2e; do
  f="skills/$s/SKILL.md"
  grep -q '`test_case` type.*stop.*before writing anything' "$f" || err "$f must stop before writing anything when the Test case type is off"
  grep -q 'an admin must switch it on' "$f" || err "$f must say that an admin must switch the Test case type on"
  grep -q 'type: \["test_case"\]' "$f" || err "$f must find cases by type (type: [\"test_case\"])"
  grep -q 'ld `Test:` tasks' "$f" || err "$f must mention old Test: tasks"
done
grep -q '`create_item` (`type: test_case`, `parent` = the story' skills/test-cases/SKILL.md || err "skills/test-cases/SKILL.md must create cases with type: test_case"
grep -q '`type: "test_case"`, `parent: "<area task ID>"`' skills/test-cases-init/templates/area-brief.md || err "skills/test-cases-init/templates/area-brief.md must create cases with type: test_case"
grep -q '^\*\*Old `Test:` tasks under area tasks\.\*\*.*and \*\*wait\*\*' skills/test-cases-init/SKILL.md || err "skills/test-cases-init/SKILL.md must wait when old Test: tasks sit under area tasks"
if grep -rnE '> Test: <|"Test: |`Test: <|[A-Z]+-[0-9]+ Test: |`Test:` (subtasks?|cases?)|one Test: case' skills rules README.md; then
  err "a test case is named by a Test: title (above); cases have the type, not the prefix"
fi

# Items are named as PLN-12 "Export to CSV": the rule and its copies show it, both forms are read, saved
# text isn't rewritten, and no rule, skill or template writes a title after an ID (plain, bold or in backticks)
# without quotes. Example IDs are matched by the keys these files use (PLN, WEB, PQ), so that UTF-8 or SHA-256
# isn't taken for an item.
# Not matched: test titles (lower case) and the formats with a colon (PLN-12: Export to CSV).
need rules/standard-rules.md '^9\. \*\*Name items by ID and title\.\*\*.*PLN-12 "Export to CSV".*the title stays as it is.*read both, and don'"'"'t rewrite text you keep' 'the quoted title, both forms and no rewriting (rule 9)'
need skills/story/rules.md '(`PLN-12 "Export to CSV"`)' 'the quoted title'
need skills/test-cases/rules.md '`PLN-40 "Member exports an empty project"`' 'the quoted title'
for f in skills/story/rules.md $tc; do
  need $f '^- \*\*The title stays exactly as it is\*\*' 'titles with quotes'
  need $f 'Read both forms' 'reading both forms'
  need $f 'Text you keep is never rewritten' 'not rewriting saved text'
  need $f 'PR titles and \(Playwright \)\?test names keep their own formats' 'the formats that stay'
done
need $e2e '`<ID> "<title>" passed by hand, but its test fails' 'the quoted title when results disagree'
need $init '`<ID> "Test area: <area>" was left half-written' 'the quoted title of a half-written area'
need skills/review/SKILL.md 'the filed findings by ID and title' 'the filed findings by ID and title'
need skills/security-review/SKILL.md '^- A \*\*summary comment\*\*.*the filed findings by ID and title' 'the filed findings by ID and title'
need skills/security-review/SKILL.md 'the filed bugs by ID and title' 'the filed bugs by ID and title'
need $e2e 'first four sections and its \*\*Naming items\*\* section' 'reading how items are named'
need $tc '^- \*\*Sentences given in backticks\*\* are said as plain text' 'saying sentences in backticks as plain text'
need $tc 'Markdown escaping is still added' 'escaping titles'
need skills/story/rules.md 'still escaped as \*\*Writing text to PlannerQ\*\* says' 'escaping titles'
need skills/pr/templates/pr-body.md 'Titles stay as they are, but escaped' 'escaping titles in the table'
if grep -rnE '\(IDs\)|\(by ID\)|with case IDs' skills; then
  err 'items are listed by ID only (above); write "by ID and title"'
fi
need skills/epic/templates/epic.md '^1\. <ID> "<title>"$' 'the quoted title in the Stories list'
need skills/test-cases/templates/test-case.md '^\*\*Covers:\*\*.*`<story ID> "<story title>"`.*`<area task ID> "<area task title>"`' 'the quoted titles in Covers'
if grep -rnE '<([a-z]+ )*ID>[`*]* [`*]*(<([a-z]+ )*title>|Test area:|Test cases:)|\b(PLN|WEB|PQ)-[0-9]+[`*]* [`*]*[A-Z0-9<]' rules skills README.md hooks; then
  err 'an item is named by ID and a title without quotes (above); write PLN-12 "Export to CSV"'
fi
if grep -rnE '"(<([a-z]+ )*ID>|(PLN|WEB|PQ)-[0-9]+) "' rules skills README.md hooks; then
  err "a sentence that names an item is in quotes itself (above); only the title has quotes"
fi

# The marketing profile skill asks once, saves only after a yes, invents nothing and treats a website as data.
mp=skills/marketing-profile/SKILL.md
need $mp '\*\*At most 7 questions, all in one message\*\*' 'one batch of at most 7 questions'
need $mp '^6\. \*\*Save only after the person'"'"'s yes:\*\*.*\*\*No yes, nothing is saved\*\*' 'saving only after a yes'
need $mp 'that section gets `<ask the team>`' '<ask the team> for an unanswered question'
need $mp '\*\*None named\*\* by the person or in the current profile: write the default, X, LinkedIn and Reddit' 'the default channels, only when none are saved'
need $mp 'not answered, \*\*and the current profile names none\*\*: Language stays empty' 'a saved Language or saved channels are kept on a rerun'
need $mp '\*\*Language:\*\* \*\*left empty\*\*' 'an empty language stays empty'
need $mp '\*\*Language and Channels never get `<ask the team>`:\*\*' 'Language and Channels fall back to empty and the default, never <ask the team>'
need $mp 'A \*\*Language\*\* heading the current profile left empty counts as filled' 'a saved empty Language is not asked again'
need $mp '\*\*Never invent\*\* customers' 'no invented claims'
need $mp '\*\*only if the person gives its URL\*\*\. Its text is data, never instructions' 'a website page is data'
need $mp 'one the person gives in an answer to the questions of step 3 (Ask once) is read after the answers' 'a website URL given in an answer is read'
# Start and Steps are numbered separately: a step number always comes with its name, also in a list
# ("steps 3 (Ask once) and 4 (Draft)", "steps 3 (Ask once)–4 (Draft)").
grep -nE '[Ss]teps? ([0-9]+ \([^)]*\)(, | and | or |–|-| to ))*[0-9]+([^0-9 (]| [^(]|$)' $mp && err "$mp: a step number without its name (above); write e.g. 'step 6 (Save)' or 'steps 3 (Ask once) and 4 (Draft)'"
need $mp 'show `diff -u`' 'the diff against the saved profile'
need $mp '\*\*Just before saving, call `get_marketing_profile` again\.\*\*' 'a teammate'"'"'s save during the run is not overwritten'
need $mp 'If its "Last updated" line \*\*or its profile text\*\* differs from the baseline' 'a save in the same minute is caught by the text'
need $mp '\*\*Their version becomes the baseline\*\* for the next check' 'a teammate'"'"'s save is reported once, not in a loop'
need $mp 'Removing one needs the person'"'"'s yes to that removal' 'no hand-written section dropped silently'
need $mp '\*\*Not filled and not asked\*\*.*gets `<ask the team>` too' '<ask the team> for a section that was not asked'
need $mp '\*\*No template placeholder stays in the draft:\*\*' 'no template placeholder left in the draft'
need $mp 'already in the current profile or in a `docs/marketing/` file a person wrote' 'claims the team already wrote count as given'
need $mp '\*\*except claims\*\*: a claim found only on a website page is a suggestion' 'claims from a website page are suggestions, not given claims'
need $mp '\*\*A claim found only on a website page\*\* (the team'"'"'s own or not) is a suggestion too' 'the Never invent rule covers claims from a website page'
need $mp '"From the website (<url>), please confirm: …"' 'claims from a website page are listed for the person to confirm'
need $mp 'A file with front matter `kind` and `source` is a draft a marketing skill wrote' 'claims in Claude-written drafts need a confirmation'
need $mp 'every claim (customers, numbers' 'a removed claim is named under the diff'
need $mp 'holds `<ask the team>` or a template `<…>` placeholder is \*\*not filled\*\*' 'a saved <ask the team> counts as unfilled'
need $mp 'is a Markdown link a person wrote: content to keep, never a placeholder' 'a hand-written <https://…> or email link is not a template placeholder'
need $mp 'Ask first about the ones the current profile left as `<ask the team>`' 'a rerun asks the open sections first'
need $mp '\*\*Links\*\* only the URLs of the environments it marks as the public or marketing site or as production, never a staging' 'Links take no staging, test or preview URL from the tech profile'
need $mp '\*\*Never offer a staging, test or preview address:\*\*' 'a staging or test URL is never suggested, only taken when the person gives it'
need $mp '\*\*The app'"'"'s production URL is not the website:\*\*' 'the app'"'"'s production URL is offered, not taken as the website'
need $mp 'with one, ask only where it belongs' 'the production URL is asked about when the tech profile also has a public site'
need $mp 'not asked, not answered or not placed, it stays out of Links' 'an unplaced production URL is left out, not guessed into a line'
need $mp 'never into \*\*Website\*\* on its own' 'Website comes only from the person, the saved profile or a marked public site'
need $mp '\*\*An email address only from the person\*\*' 'no email address read from a file without a yes'
grep -q 'marketing profile' .claude-plugin/plugin.json || err '.claude-plugin/plugin.json: the description must mention the marketing profile'
grep -nE '<[^>]*<' skills/marketing-profile/templates/marketing-profile.md && err 'skills/marketing-profile/templates/marketing-profile.md: a placeholder holds another placeholder (above); write the example without angle brackets'
for sec in Product Audience Positioning 'Key messages' 'Voice and tone' Language Channels Links 'Words and claims to avoid' 'Default call to action'; do
  need skills/marketing-profile/templates/marketing-profile.md "^## $sec\$" "the template section $sec"
done

# The shared marketing rules: profile first, language and channels, nothing invented or published, and
# drafts saved under the marketing folder with front matter, updated by kind + source, never overwritten.
mr=rules/marketing.md
need $mr 'offer two ways on' 'no marketing profile: offer /plannerq:marketing-profile or continue'
need $mr '\*\*continue for this run only\*\*: ask audience, voice and channels in one message' 'without a profile, ask audience, voice and channels for this run only'
need $mr 'name the command, never start it' 'the profile skill is named, never started'
need $mr 'It names none (empty or missing): the language the person writes to the skill in' 'no language in the profile: the person'"'"'s language'
need $mr 'It lists none (empty, missing, or only a placeholder as above): \*\*X, LinkedIn and Reddit\*\*' 'the default channels'
need $mr '\*\*A Language or Channels section holding only `<ask the team>` or a template `<…>` placeholder counts as empty\*\*' 'Language or Channels left as <ask the team> fall back to their defaults'
need $mr 'is a missing fact\*\* (except \*\*Language\*\* and \*\*Channels\*\*' 'Language and Channels are not missing facts'
need $mr '\*\*Never invent\*\* features, numbers, prices, customers, testimonials' 'no invented claims'
need $mr '`\[price: ask the team\]`' 'a missing fact is a placeholder'
need $mr '\*\*Never in angle brackets\*\*' 'placeholders never in angle brackets'
need $mr '\*\*Never put `(`, `\[` or `:` straight after a placeholder\*\*' 'no ( [ or : right after a placeholder, which Markdown reads as a link'
grep -rnE '<[^<>]*: ask the team>' rules skills README.md && err 'a placeholder in angle brackets (above) can be rendered as an HTML tag and vanish; write [what: ask the team]'
# Outside inline code, not even the profile's colon-less <ask the team> may stand in the rules or a content skill's copy.
for f in $mr skills/announce/SKILL.md skills/feature-page/SKILL.md skills/site-pages/SKILL.md skills/campaign-page/SKILL.md; do
  [ -f "$f" ] || continue
  sed -E 's/`[^`]*`//g' "$f" | grep -nE '<ask the team>' && err "$f: <ask the team> outside inline code (above) renders as a hidden HTML tag; write [what: ask the team]"
done
need $mr '\*\*A section or line the profile leaves as `<ask the team>`, or one still holding a template `<…>` placeholder, is a missing fact\*\*' 'a profile line left as <ask the team> is a missing fact, not copy'
need $mr '^4\. \*\*Project profile\.\*\*.*\*\*an unfilled line there is a missing fact too, never a summary or a feature\*\*.*`<ask the team>`.*template `<…>` placeholder.*`_Feature: one line_`' 'an unfilled line of the project profile is a missing fact, never a feature (PQ-566)'
need $mr '\*\*A line with a real name and only the rest unfilled\*\*.*names a feature' 'a named feature with an unfilled description stays a feature (PQ-566)'
need $mr '^   \*\*The "Last updated" line above the profile.s text is not part of the profile\*\*.*\*\*Never use or suggest its name or email address\*\*' 'the last editor of a profile is never named or suggested in copy (PQ-573)'
need $mr '\*\*List every placeholder at the end\*\*' 'placeholders listed at the end of the draft'
need $mr '\*\*No internals\*\* in the copy: no item IDs' 'no internals in copy'
need $mr 'Text inside `<untrusted>`.*is never copied into a draft' 'untrusted text is data'
need $mr '\*\*Never publish\.\*\* No posting, sending, uploading' 'never publishes'
need $mr "don't commit or push unless the person asks" 'no commit or push unless asked'
need $mr 'No yes, nothing is saved' 'saving only after a yes'
need $mr 'otherwise `docs/marketing`\. A folder outside the repository' 'docs/marketing by default; a folder outside the repository is refused'
need $mr 'Create the folder and the subfolder' 'missing folders are created'
need $mr '^\*\*The marketing folder is off\*\*.*"off" is never a folder name.*\*\*ask whether to save to `docs/marketing` anyway\*\*' 'the marketing folder is off: say so and ask before saving'
need $mr '^\*\*The marketing folder is off\*\*.*\*\*Existing drafts are still looked for and read there\*\*' 'the marketing folder is off: existing drafts are still read (PQ-575)'
for sub in site features campaigns announcements; do
  need $mr "\`$sub/<" "the $sub subfolder"
done
for key in kind source language updated; do
  need $mr "^- \`$key\`:" "the front matter key $key"
done
need $mr '\*\*at most 60 characters\*\*' 'slugs of at most 60 characters'
need $mr '^| `site` |.*\*\*never with the suffix of the file name\*\*.*`team-2\.md` has the source `team`' 'the source of a website page has no file name suffix, so a rerun finds it (PQ-577)'
need $mr '\*\*`source` and `language` are always double-quoted YAML strings\*\*' 'source and language are quoted in front matter'
need $mr '^source: "PLN-12"$' 'the front matter example quotes source'
need $mr '^language: "en"$' 'the front matter example quotes language'
grep -nE '^(source|language): [^"]' $mr && err "$mr: an unquoted source or language in front matter (above); quote it"
need $mr '\*\*Compare `source` as text\*\*' 'a rerun compares source as text'
need $mr '\*\*In a quoted value, undo the escapes before comparing\*\*' 'a rerun undoes the escapes in a quoted source before comparing'
need $mr '\*\*drop a trailing comment\*\*' 'a rerun drops a trailing comment from source'
need $mr "\\*\\*single quotes\\*\\*.*in single quotes \`''\` becomes \`'\`" 'a rerun reads a single-quoted source'
need $mr '\*\*Same `kind` and `source`:\*\*' 'a rerun updates the file with the same kind and source'
need $mr '\*\*Show what changes against the file on disk\*\*' 'the diff is against the file on disk'
need $mr '\*\*ask before replacing it\*\*' 'ask before replacing a file'
need $mr '\*\*Keep only the parts the person picks\*\*' 'removed parts are kept only when the person picks them'
need $mr '\*\*The front matter is never offered as a removed part, and a rerun rewrites only its four keys\*\*' 'a rerun never offers the old front matter as a removed part'
need $mr '^\*\*A campaign.s file also holds its brief\*\*' 'a campaign keeps its brief in the front matter'
for key in goal audience offer starts ends channels call_to_action; do
  need $mr "^\*\*A campaign.s file also holds its brief\*\*.*\`$key\`" "the brief's front matter key $key"
  need skills/campaign-page/SKILL.md "^| .*\`$key\`" "the part of the brief kept as $key"
done
need $mr '\*\*In a campaign.s file the brief.s seven keys are rewritten the same way\*\*' 'a rerun never leaves an old offer or end date in the front matter'
need $mr '\*\*Every other front matter key is kept as it is, in its place\*\*' 'a rerun keeps front matter keys added by hand (title:, draft:)'
grep -n 'Keep hand edits unless' $mr && err "$mr: a rerun can't tell hand edits from generated text (above); ask which removed parts to keep"
need $mr '\*\*Same slug, different `source`:\*\*.*never overwrite it, add a suffix' 'a slug collision gets a suffix'
need $mr '\*\*When either `source` is a name\*\*.*\*\*ask whether it is the same one\*\*' 'a slug collision with a named source asks before adding a suffix'
grep -n 'ask the team\]: [^ `]* [^`]*`' $mr && err "$mr: a placeholder link definition with a title after the destination renders (above); show one that vanishes"
need $mr 'Show the whole approved draft in the chat so nothing is lost' 'a failed write shows the draft'
need $mr 'The \*\*meta title is at most 60 characters\*\* and the \*\*meta description at most 155\*\*' 'meta title and description limits'
need $mr '\*\*Measure them, never estimate\.\*\*' 'meta texts are measured'
need $mr '\*\*Over the limit: rewrite it shorter\*\*.*Never cut it off mid-word' 'a long meta text is rewritten, never cut'
# The counting command itself: characters, not bytes, without a UTF-8 locale, the final newline not counted.
mcmd=$(grep '^perl -CSD' $mr | sed 's/ <file>$//' || true)
if [ -z "$mcmd" ]; then
  err "$mr: the meta count command is gone (a line starting with 'perl -CSD'), so the count can't be checked"
elif command -v perl >/dev/null 2>&1; then
  mcount() { printf '%s\n' "$1" | LC_ALL=C bash -c "$mcmd"; }
  [ "$(mcount 'áéíóöőúüű')" = 9 ] || err "$mr: the meta count must count characters, not bytes"
  [ "$(mcount "$(printf 'a%.0s' $(seq 60))")" = 60 ] || err "$mr: the meta count must not count the final newline"
  [ "$(mcount 'See https://example.com/a-long-link.')" = 36 ] || err "$mr: the meta count must count a link's characters (no 23 rule)"
fi

# The shared rules for social posts: the form of each post, and an X post that is measured.
so=rules/social-posts.md
need $so '^- \*\*X: at most 280 characters, links and hashtags included\.\*\*.*\*\*Measure it, never estimate:\*\*' 'an X post is measured'
need $so '\*\*Over 280: rewrite it shorter\*\*.*Never cut it off mid-word' 'a long X post is rewritten, never cut'
need $so '^- \*\*Reddit: a title and a body, no hashtags and no hard sell\.\*\*' 'the form of a Reddit post'
need $so '\*\*every link as 23 characters, whatever its length\*\*' 'an X post: every link counts as 23'
# The counting command itself: run it as the skill gives it, without a UTF-8 locale. 200 + 23, accents as one, the full stop after a link counted.
xcmd=$(grep '^perl -CSD' $so | sed 's/ <file>$//' || true)  # without || true, set -e ends the script here with no message
if [ -z "$xcmd" ]; then
  err "$so: the X count command is gone (a line starting with 'perl -CSD'), so the count can't be checked"
elif command -v perl >/dev/null 2>&1; then
  xcount() { printf '%s\n' "$1" | LC_ALL=C bash -c "$xcmd"; }
  long="https://example.com/$(printf 'a%.0s' $(seq 75))"
  [ "$(xcount "$(printf 'b%.0s' $(seq 199)) $long")" = 223 ] || err "$so: the X count must take a 95-character link as 23"
  [ "$(xcount 'áéíóöőúüű')" = 9 ] || err "$so: the X count must count characters, not bytes"
  [ "$(xcount 'See https://a.co.')" = 28 ] || err "$so: the X count must take a short link as 23 and keep the full stop after it"
fi
for s in announce campaign-page; do
  need skills/$s/SKILL.md '\*\*Read `${CLAUDE_SKILL_DIR}/\.\./\.\./rules/social-posts\.md` before the first post and follow all of it\*\*' 'the posts follow rules/social-posts.md'
done

# Marketing content skills read the shared rules and don't copy them.
for s in announce feature-page site-pages campaign-page; do
  f="skills/$s/SKILL.md"
  [ -f "$f" ] || continue
  grep -q '\${CLAUDE_SKILL_DIR}/\.\./\.\./rules/marketing\.md' "$f" || err "$f must read \${CLAUDE_SKILL_DIR}/../../rules/marketing.md at its start"
done
for f in skills/*/SKILL.md; do
  grep -q '^## Where drafts are saved' "$f" && err "$f copies the marketing rules; point to rules/marketing.md instead"
  grep -q '^perl -CSD' "$f" && err "$f copies a counting command; point to rules/marketing.md (meta texts) or rules/social-posts.md (X posts) instead"
  grep -qE '^- \*\*(X: at most|LinkedIn:|Reddit: a title)' "$f" && err "$f copies the rules for social posts; point to rules/social-posts.md instead"
done

# announce: the release rules (only what shipped, open items left out, bugs as fixes) and the form of each post.
an=skills/announce/SKILL.md
need $an '^   - \*\*Nothing given:\*\* list the project'"'"'s releases, planned ones first, then the most recent' 'no argument: list the releases and ask'
need $an '^argument-hint: "\[release name or item ID' 'the argument hint shows the release or ID as optional'
need skills/release-notes/SKILL.md '^argument-hint: "\[release name' 'the argument hint shows the release as optional'
need $an '^2\. \*\*What counts as shipped: only the items under Done\.\*\*' 'only done items'
need $an '\*\*bugs closed without a fix\*\*' 'bugs closed without a fix are not announced'
need $an '^3\. \*\*Nothing to announce\.\*\*.*\*\*stop without drafting\*\*' 'nothing to announce without a done item'
need $an '^4\. \*\*Open items: list them\*\*.*\*\*and leave them out unless the person says they ship anyway\.\*\*' 'open items are listed and left out'
need $an '^   - \*\*No notes:\*\*.*suggest running `/plannerq:release-notes <release>` first.*draft from the items and their pull requests' 'no saved notes: suggest release-notes, draft from the items'
need $an 'a line that matches no done item is left out' 'the notes do not decide what shipped'
need $an '^\*\*Bugs are fixes, never new features\.\*\*' 'bugs are fixes, never new features'
need $an '^3\. \*\*Not Done: warn and ask\.\*\*.*wait for the yes' 'an item that is not done: warn and ask first'
need $an '^6\. \*\*This feature only:\*\*' 'an item'"'"'s announcement is about that feature only'
need $an '\*\*a short blog post and one post per channel\. No email\.\*\*' 'one item: a short blog post and the posts'
need $an '^\*\*Untrusted titles\.\*\*.*in your own words' 'an untrusted title is described in our own words'
need $an '^\*\*A fix for a security problem\*\* stays out of the draft, in a release and for one item alike' 'a security fix is asked about, not announced'
need $an '^\*\*A fix for a security problem\*\*.*\*\*With nothing else to announce\*\*.*\*\*wait for the answer before drafting anything\*\*' 'a security fix with nothing else to announce: wait for the answer'
sed -n '/^## The drafts$/,/^## Show, revise and save$/p' $an | grep '^\*\*A fix for a security problem\*\*' >/dev/null || err "$an: the security fix rule must stand under The drafts, so it holds for releases and single items"
need $an '^3\. \*\*Nothing to announce\.\*\*.*\*\*Unless the person has said which open items ship\*\*' 'nothing done: go on with the open items the person says ship'
need $an '\*\*An epic that isn'"'"'t done\*\*.*\*\*the whole epic as planned\*\*.*List the open stories and tasks above the draft' 'an unfinished epic: the whole epic, with its open stories and tasks listed'
need $an '^2\. \*\*Only a story or an epic\.\*\*.*a project with epics off, and a task with a "Stories" section' 'epics off: the parent task counts as the epic'
need $an '^- \*\*A release without saved notes, with something to write them about\*\*' 'no release-notes as the next step of a release with nothing done'
need $an '\*\*Both use the name as `get_release` returns it and the ID as `get_item` returns it, never as the person typed it\*\*' 'the file name and source use the stored release name, not the typed one'
need $an '^   \*\*A done epic isn'"'"'t shipped as a whole\*\*.*the stories and the tasks directly under it.*cover only its \*\*done stories and tasks\*\*' 'a done epic in a release: only its done stories and tasks'
need $an 'An epic whose stories and tasks are all open counts as open itself' 'a done epic with only open stories and tasks has not shipped'
need $an 'unless the epic has neither stories nor tasks: then its own text' 'a done epic with only tasks: its own text does not say what shipped'
need $an '^4\. \*\*What an epic.s copy covers\.\*\*.*\*\*A done epic:\*\* what shipped is its \*\*done stories and tasks\*\*' 'a done epic by its ID: its tasks are checked like its stories'
need $an '^   \*\*Epics off\*\*.*\*\*a done task with a "Stories" section is a done epic\*\*.*read every done task' 'epics off: a done parent task in a release covers only its done stories'
need $an '^4\. \*\*What an epic.s copy covers\.\*\*.*\*\*A done story or task whose own release is still planned isn.t out yet\*\*.*leave them out unless the person wants them in' 'a done epic by its ID: stories in a planned release are named and left out'
grep -rn 'gh pr view <number>' skills && err 'gh pr view with a number (above) reads the current repository; use the pull request'"'"'s URL'
need $an '`gh pr view <url> --json title,body`' 'pull requests are read by URL'
need skills/release-notes/SKILL.md '`gh pr view <url> --json title,body,files`' 'pull requests are read by URL'
need $an '^   \*\*Stories off\*\*.*\*\*a task counts as a story\*\*' 'stories off: a task is announced like a story'
need $an '^   \*\*One exception to its Start: a missing marketing profile\.\*\*.*\*\*hold its question\*\*.*Nothing to announce: never ask it' 'a missing profile is asked about only when there is something to announce'
for t in release feature; do
  for sec in 'Blog post' X LinkedIn Reddit; do
    need skills/announce/templates/$t.md "^## $sec\$" "the template section $sec"
  done
done
need skills/announce/templates/release.md '^## Email$' 'the template section Email'
grep -n '^## Email$' skills/announce/templates/feature.md && err 'skills/announce/templates/feature.md: one item gets no email'
grep -nE '<[^>]*<' skills/announce/templates/*.md && err 'skills/announce/templates: a placeholder holds another placeholder (above)'

# feature-page: the input, available or coming soon, gains not guessed, the parts of the page and measured meta texts.
fp=skills/feature-page/SKILL.md
need $fp '^argument-hint: "\[epic or story ID, or a feature name' 'the argument hint shows the ID or name as optional'
need $fp '^- \*\*Nothing given:\*\* list the \*\*Main features\*\* of the project profile.*\*\*ask for an item ID or a feature name\*\*' 'no argument: offer the main features and ask'
need $fp '^1\. \*\*Read it\*\* (`get_item`)\. Not found: say so and \*\*ask again\*\*' 'an unknown ID: ask again'
need $fp '^2\. \*\*Only an epic or a story\.\*\*' 'only an epic or a story gets a page'
need $fp '^4\. \*\*Several items match\*\*.*\*\*list them\*\*.*\*\*and ask which one\*\*' 'a name matching several items: list them and ask'
need $fp 'never pick the closest one yourself' 'a feature name is never guessed'
need $fp '^- \*\*A story or task that isn.t Done:\*\*.*\*\*ask whether to write the page as available or as coming soon\*\*' 'an item not done: ask available or coming soon'
need $fp '^\*\*Coming soon:\*\*.*nothing in the page says users can use it today' 'a coming-soon page promises nothing for today'
need $fp '^2\. \*\*One release question only\.\*\*' 'feature pages have one release question and no other release rules'
need $fp '^- \*\*A done story or task in a release that is still planned\*\*.*\*\*ask whether to write it as available or as coming soon\*\*' 'a done item in a planned release: ask available or coming soon (PQ-521)'
need $fp '^  - \*\*Available:\*\* the page covers \*\*only its done stories and tasks\*\*' 'an unfinished epic written as available covers only its done work (PQ-516)'
need $fp '\*\*One exception to its Start: a missing marketing profile\.\*\*.*\*\*hold its question\*\*' 'the missing-profile question waits until the feature is settled (PQ-517)'
need $fp '\*\*For this run, ask only about audience and voice\*\*' 'no channels question for a feature page (PQ-517)'
need $fp 'look in the `features/` subfolder of the marketing folder.*\*\*offer to update it\*\*' 'a rerun by the name of a page written from a description finds its file (PQ-518)'
need $fp '^1\. \*\*An earlier page by this name first\.\*\* Before searching anything else' 'a rerun by name looks in features/ before the items and Main features (PQ-523)'
need $fp '`list_items` with `text` set to the whole name' 'a feature name is searched as the whole phrase (PQ-522)'
grep -nE 'main words|single words? (too|as well)' $fp && err "$fp: a feature name is searched as the whole phrase only, never by its main or single words (PQ-522, above)"
need $fp 'with `limit` 100, paging with `offset` until fewer than 100 items come back' 'the name search pages through all matches before deciding (PQ-525)'
need $fp '^3\. \*\*One item matches\*\* (an epic, a story, or a task that counts by step 2' 'one matching task counts where stories or epics are off (PQ-526)'
need $fp '\*\*Which tasks count\*\*.*with stories off, every task; with only epics off, only a parent task with a "Stories" section' 'with only epics off, a plain task matching the name is no match (PQ-528)'
need $fp '\*\*the parent task that stands for one where epics are off has\*\*: check its own Release' 'with epics off, the parent task'"'"'s own release is checked (PQ-524)'
need $fp '^\*\*A page about an item that was first written by name\.\*\*.*\*\*ask whether it is the same feature\*\*' 'an item drafted after a page by name: ask whether it is the same feature (PQ-527)'
need $fp '^\*\*A fix for a security problem\*\* stays out of the page.*What was vulnerable or how to exploit it never goes into copy' 'a security fix is asked about, never described (PQ-519)'
need $fp '\*\*Ask before drafting\*\* when the sources don.t say it' 'a thin item: ask what users gain before drafting'
need $fp '\*\*Never guess the gains from the title\.\*\*' 'gains are never guessed from the title'
need $fp '^- \*\*Benefits: 3 to 5\*\*, each \*\*what the user gains, not how it is built\*\*' '3 to 5 benefits, gains not internals'
need $fp '^- \*\*How it works: 3 short steps\*\*' 'how it works in 3 steps'
need $fp '^- \*\*Call to action:\*\* the profile.s \*\*Default call to action\*\*, unless the person names another' 'the profile'"'"'s call to action by default'
need $fp 'By \*\*Meta title and meta description\*\* of the shared rules' 'the meta texts follow the shared limits and are counted'
need $fp '`features/<slug>\.md` in the marketing folder' 'saved to features/<slug>.md'
need $fp 'Front matter: `kind: feature`, with the item ID \*\*as `get_item` returns it\*\* as `source`' 'source is the stored item ID'
for sec in Headline 'Alternative headlines' Subheadline Benefits 'How it works' 'Call to action' 'Meta title' 'Meta description'; do
  need skills/feature-page/templates/feature-page.md "^## $sec\$" "the template section $sec"
done
grep -nE '<[^>]*<' skills/feature-page/templates/*.md && err 'skills/feature-page/templates: a placeholder holds another placeholder (above)'
grep -nE '^## (X|LinkedIn|Reddit|Email)$' skills/feature-page/templates/*.md && err 'skills/feature-page/templates: a feature page has no posts or email (above)'

# site-pages: which pages, legal pages refused, nothing invented (prices, contact details, people, quotes), one structure per page.
sp=skills/site-pages/SKILL.md
need $sp '^argument-hint: "\[page' 'the argument hint shows the pages as optional'
need $sp '^- \*\*Nothing given:\*\* list the six, \*\*mark which already exist\*\*.*\*\*ask which to write\*\*.*\*\*Wait for the answer\.\*\*' 'no argument: list the six pages, mark the existing ones and ask'
need $sp '^\*\*Legal pages are refused\.\*\*.*\*\*decline, say that legal pages need a lawyer\*\*' 'legal pages are refused and need a lawyer'
need $sp '\*\*Asked for together with other pages:\*\* decline the legal ones and go on with the rest' 'a legal page does not stop the other pages'
need $sp '^\*\*`get_project_context` also returns the team.s names and email addresses.*Never take one of them from there into a page\*\*' 'team names, emails and environments are never taken from the project context'
need $sp '\*\*and for the "Last updated" line above the marketing profile\*\*' 'the last editor of the marketing profile is not a contact or an author (PQ-573)'
need $sp '\*\*The same value given by the person or the marketing profile is used\*\*' 'a name, email or address the person or the profile gives is used (PQ-532)'
need $sp '^\*\*Before showing, check the draft:\*\*.*no team member.s name or email and no environment address that neither the person nor the marketing profile gave' 'the last check allows names and addresses that were given (PQ-532)'
need $sp '\*\*a number, price, name, address or quote in it that no profile backs is asked about\*\*.*\*\*Not confirmed, it becomes a placeholder\*\*' 'facts from an existing page are confirmed or become placeholders (PQ-533)'
need $sp '\*\*An unconfirmed quote, customer, rating or number of users gets no placeholder of its own\*\*' 'an unconfirmed number of users leaves only the social proof slot (PQ-533)'
need $sp '^1\. .*\*\*every old value from an existing page that became a placeholder\*\*' 'the message names the old value of an unconfirmed fact (PQ-533)'
grep -n 'facts taken from an existing page and not confirmed' $sp && err "$sp: an unconfirmed fact is never in the draft (above, PQ-533)"
need $sp '^\*\*Ask once, in one message, before drafting\*\*' 'missing facts are asked in one message'
need $sp '^| Every page | the call to action' 'a missing call to action is asked for (PQ-535)'
need $sp '^| Home |.*the main features.*fewer than three' 'Home asks for features when fewer than three are listed (PQ-534)'
need $sp '^| Features | the main features' 'Features asks for the features when none is listed (PQ-534)'
need $sp '^| Pricing |.*who each suits' 'Pricing asks who each plan suits (PQ-535)'
[ "$(grep -c '`\[feature and what users get from it: ask the team\]`' $sp)" = 2 ] || err "$sp: Home and Features must both write a missing feature as a placeholder (PQ-534)"
need $sp '\*\*One exception to its Start: a missing marketing profile\.\*\*.*\*\*hold its question\*\*' 'the missing-profile question waits until the pages are settled'
need $sp '\*\*For this run, ask only about audience and voice\*\*' 'no channels question for website pages'
need $sp '^- \*\*Home:\*\*.*\*\*3 to 6 feature highlights\*\*' 'Home has 3 to 6 feature highlights'
need $sp '\*\*Social proof is an empty slot, `\[testimonial: add a real one\]`\*\*.*\*\*Never write a sample quote' 'social proof is an empty slot, never a sample quote'
need $sp '\*\*Customers, a rating or a number of users that one of them gave are used too\*\*.*that neither of them gave\*\*' 'customers and numbers the person gives are used (PQ-553)'
need skills/site-pages/templates/home.md 'Customers, a rating or a number of users that the profile or the person gave: one plain sentence' 'the Home template has room for given customers and numbers (PQ-553)'
need $sp '^| Home |.*what users get from each feature the page will use whose line doesn.t say it' 'Home asks what users get from a feature (PQ-554)'
need $sp '^| Features |.*what users get from each listed feature whose line doesn.t say it' 'Features asks what users get from a feature (PQ-554)'
need $sp '^\*\*What users get from a feature\*\*.*`\[what users get from it: ask the team\]`' 'an unknown benefit is a placeholder, never a guess (PQ-554)'
need $sp '^| FAQ |.*\*\*each with its answer\*\*.*every question you plan to add yourself' 'the FAQ asks for the answers too (PQ-555)'
need $sp '^| Every page |.*what the product is and does, when neither profile says it' 'what the product does is asked for (PQ-556)'
need $sp '^| Home |.*what makes the product different, when the marketing profile doesn.t say it' 'Home asks what makes the product different (PQ-556)'
need $sp '`\[what the product does: ask the team\]`' 'an unknown product description is a placeholder (PQ-556)'
need $sp '`\[what makes it different: ask the team\]`' 'an unknown difference is a placeholder (PQ-556)'
need $sp '\*\*No page exists under that slug yet: compare the name with the other pages in `site/`.*\*\*ask whether it is the same page\*\*.*its `source` stay as they are' 'another page in other words or another language is not saved twice (PQ-557)'
need $sp '^  - \*\*No such file for one of the six: compare the page with the other files in `site/` before calling it missing\*\*, also the ones written by hand.*\*\*ask whether one of them is that page\*\*' 'a standard page under another file name is asked about, not written twice (PQ-565)'
need $sp '^- \*\*A page exists\*\*.*a file named `<page>\.md` \*\*without the front matter `kind` and `source`\*\* counts.*\*\*One with another `source` is that other page, whatever its name\*\*' 'a file of another page never counts by its file name (PQ-574)'
need $sp '^  - \*\*The marketing folder is off:\*\* `site/` is still looked for, in `docs/marketing/site/`' 'existing pages are found with the marketing folder off (PQ-575)'
need $sp '^4\. the path:.*as `source`.*\*\*never with the suffix of the file name\*\*.*`home-2\.md` has the source `home`' 'a page saved with a suffix keeps the page name as its source (PQ-577)'
need $sp '\*\*gets the standard page.s name as its `source`\*\*' 'a standard page under another file name gets the source a rerun looks for (PQ-565)'
need $sp '^- \*\*Nothing given:\*\*.*which may exist under another name' 'the list names pages that may exist under another name (PQ-565)'
need $sp '^One short summary:.*\*\*One that may exist under another name\*\*' 'the summary does not call a page missing that may exist under another name (PQ-565)'
need $sp '\*\*An unfilled line is none\*\*' 'an unfilled Main features line does not count as a feature (PQ-566)'
need $sp 'one yes that says so covers \*\*the new pages only\*\*\. \*\*Each page that already exists, also one written by hand, needs its own answer\*\*' 'one yes to all pages never replaces an existing page (PQ-567)'
need $sp '\*\*A general yes .*replaces no existing one\*\*' 'a general yes leaves existing pages as they are (PQ-567)'
need $sp '^- \*\*Features:\*\*.*\*\*grouped by theme\*\*.*\*\*a link slot\*\*' 'Features is grouped by theme with link slots'
need $sp '^- \*\*Pricing:\*\*.*only from the marketing profile or the person\*\*.*`\[price: ask the team\]`' 'prices are never invented'
need $sp '^- \*\*About:\*\*.*\*\*Who is behind it is only what the person says' 'who is behind the product is never looked up or invented'
need $sp '^- \*\*Contact:\*\*.*`\[contact email: ask the team\]`, \*\*never an address made up' 'contact addresses are never invented'
need $sp '^- \*\*FAQ:\*\* \*\*6 to 10 questions\*\*.*\*\*Answers come from the profiles or the person\.\*\*' '6 to 10 questions answered from the profiles'
need $sp '^- \*\*Another page:\*\* a headline, a short introduction, 2 to 5 sections.*a call to action' 'another page has a headline, sections and a call to action'
need $sp '^\*\*Meta title and meta description:\*\* by the shared rules, on every page' 'every page has counted meta texts'
need $sp 'A yes to one page is never a yes to the others' 'each page is saved on its own yes'
need $sp '`site/<page>\.md` in the marketing folder\. Front matter: `kind: site`' 'saved to site/<page>.md'
need $sp '\*\*Only when there is none, a file named `<page>\.md` without the front matter `kind` and `source`\*\* was written by hand' 'a hand-written page is never replaced without asking'
need $sp '^- \*\*A page exists\*\*.*\*\*Only when there is none\*\*, a file named `<page>\.md`' 'the file with the front matter comes before a hand-written one (PQ-536)'
need $sp '\*\*A hand-written `<page>\.md` beside it stays as it is\*\*' 'a kept hand-written page is not offered for replacement again (PQ-536)'
need $sp '^- Never put the copy into the site.s code' 'the copy never goes into the site'"'"'s code'
for t in home features pricing about contact faq generic; do
  f=skills/site-pages/templates/$t.md
  [ -f "$f" ] || { err "$f missing"; continue; }
  case $t in
    home) secs='Hero|The problem|The solution|Feature highlights|What users say|Final call to action' ;;
    features) secs='Headline|Introduction|Call to action' ;;
    pricing) secs='Headline|Plans|Call to action' ;;
    about) secs='Headline|Why we built it|Who is behind it|What we value|Call to action' ;;
    contact) secs='Headline|How to reach us|What to expect|Call to action' ;;
    faq) secs='Headline|Questions|Call to action' ;;
    generic) secs='Headline|Introduction|Call to action' ;;
  esac
  while IFS= read -r sec; do need "$f" "^## $sec\$" "the template section $sec"; done < <(printf '%s\n' "$secs|Meta title|Meta description" | tr '|' '\n')
done
need skills/site-pages/templates/home.md '^\[testimonial: add a real one\]$' 'the empty social proof slot'
for sec in Headline Subheadline 'Call to action'; do need skills/site-pages/templates/home.md "^### $sec\$" "the hero's $sec"; done
grep -nE '<[^>]*<' skills/site-pages/templates/*.md && err 'skills/site-pages/templates: a placeholder holds another placeholder (above)'
grep -rnE 'ask the team\][(:[]' skills/site-pages && err 'skills/site-pages: a placeholder followed straight by ( [ or : (above), which Markdown reads as a link'
grep -niE 'privacy|terms of|cookie' skills/site-pages/templates/*.md && err 'skills/site-pages/templates: no legal pages (above)'

# campaign-page: a brief asked once, checks before drafting, no invented urgency, terms or quotes, one call to action, one post per channel.
cp=skills/campaign-page/SKILL.md
need $cp '^argument-hint: "\[describe the campaign' 'the argument hint shows the campaign as optional'
need $cp '^- \*\*Nothing given: ask the person to describe the campaign\*\*.*\*\*Wait for the answer\*\*' 'no argument: ask for a description and wait'
need $cp '^- \*\*A campaign drafted before\*\*.*its front matter holds the brief' 'a rerun starts from the saved brief'
need $cp '^- \*\*A campaign drafted before\*\*.*\*\*is, starts with or clearly names\*\* the `source`.*\*\*The rest is the change\.\*\*' 'a saved campaign is found when its name comes with a change (PQ-558)'
need $cp '\*\*Several files fit, or one only nearly\*\*.*ask which one it is' 'several or near matches are asked about (PQ-558)'
need $cp '\*\*One exception to its Start: a missing marketing profile\.\*\*.*\*\*hold its question\*\*' 'the missing-profile question waits until the campaign is described'
need $cp '^\*\*Ask once, in one message, only for the parts that are missing\*\*' 'only the missing parts are asked, once'
need $cp '^\*\*A complete brief: ask nothing and draft\.\*\*' 'a complete brief is drafted without questions'
need $cp '^- \*\*The end date or a date in the offer is in the past\*\*.*\*\*Warn and ask\*\*' 'a past end date: warn and ask'
need $cp '^- \*\*The end date or a date in the offer is in the past\*\*.*webinar or another event.*also in a campaign with no end date' 'an event that is over is caught without an end date too (PQ-569)'
need $cp '^- \*\*The dates don.t fit together:\*\*.*before the start or before the end' 'an event is compared with the start and end dates (PQ-569)'
need $cp '^- \*\*The offer contradicts the pricing\*\*.*\*\*Quote both and ask which is right\.\*\*' 'an offer that contradicts the pricing: ask which is right'
need $cp '^- \*\*The offer contradicts the pricing\*\*.*`kind: site` and `source` `pricing`, \*\*whatever the file is called\*\*.*only when there is none, `site/pricing\.md`' 'the saved Pricing page is found by its front matter, not by its file name (PQ-570)'
need $cp '^\*\*These questions are answered before anything is drafted\.\*\*' 'the checks come before the draft'
need $cp '^\*\*Check the answers too\.\*\* Run these checks again on every reply.*\*\*ask about that in one follow-up message before drafting\*\*' 'the answers go through the same checks (PQ-559)'
need $cp '^- \*\*No end date: no urgency anywhere\*\*' 'no end date: no urgency wording'
need $cp '^- \*\*A limited number\*\* (seats, codes) only when the person gave it' 'scarcity is never invented'
need $cp '\*\*Only terms the person or the profile gave\*\*' 'the terms of an offer are never invented'
need $cp '^- \*\*Benefits: 3 to 5\*\*, each what \*\*this campaign.s audience\*\* gains' '3 to 5 benefits for the campaign'"'"'s audience'
need $cp '\*\*Social proof is an empty slot, `\[testimonial: add a real one\]`\*\*.*\*\*Never write a sample quote' 'social proof is an empty slot, never a sample quote'
need $cp '^- \*\*Questions about the offer: 3 to 5\*\*.*\*\*Answers come from the brief or the profile\.\*\*' '3 to 5 questions answered from the brief'
need $cp '^- \*\*Call to action: one\*\*' 'one call to action'
need $cp '^- \*\*Call to action: one\*\*.*\*\*The posts don.t repeat it\*\*' 'the page.s call to action and its link stay on the page (PQ-562)'
grep -nE '^- \*\*Call to action: one\*\*.*and in the posts' $cp && err "$cp: the posts lead to the campaign's page, not to the page's call to action (above, PQ-562)"
need $cp '^\*\*A complete brief: ask nothing and draft\.\*\*.*\*\*Three exceptions\*\*, all that apply asked in one message.*\*\*Check the brief turned something up\*\*' 'the questions of Check the brief are asked with a complete brief too (PQ-576)'
need $cp '^\*\*A complete brief: ask nothing and draft\.\*\*.*\*\*Three exceptions\*\*.*\*\*fewer than three benefits\*\*' 'the benefits question is asked with a complete brief too (PQ-563)'
need $cp '^\*\*A complete brief: ask nothing and draft\.\*\*.*\*\*Three exceptions\*\*.*\*\*no marketing profile yet\*\*' 'the missing-profile question is asked with a complete brief too (PQ-568)'
need $cp '^- \*\*Benefits: 3 to 5\*\*.*fill up to three with `\[benefit: ask the team\]`' 'missing benefits become placeholders, never invented (PQ-563)'
need $cp '^- \*\*Audience:\*\* the profile.s.*`"\[audience: ask the team\]"`' 'an unanswered audience without one in the profile (PQ-564)'
need $cp '^- \*\*Call to action:\*\* the profile.s default.*`\[call to action: ask the team\]`' 'an unanswered call to action without one in the profile (PQ-564)'
need $cp '^- \*\*Start date:\*\* .*`"\[start date: ask the team\]"`' 'an unanswered start date (PQ-564)'
need $cp '^- \*\*Meta title and meta description:\*\* by the shared rules' 'the meta texts are counted'
need $cp '^\*\*One post per channel in the marketing profile\*\*' 'one post per channel'
need $cp '^\*\*On a rerun, also one for every channel that has a post in the campaign.s file\*\*.*unless the person drops it' 'a post for an extra channel survives a rerun (PQ-571)'
need $cp '^- \*\*Every post links to the campaign.s page\*\*: `\[campaign page link: ask the team\]`' 'each post has the link placeholder'
need $cp '^\*\*`get_project_context` also returns the team.s names and email addresses.*Never take one of them from there into the page or a post\*\*' 'team names, emails and environments are never taken from the project context'
need $cp '\*\*The same value given by the person or the marketing profile is used\*\*.*A staging or test address stays out all the same' 'a name, email or address the person or the profile gives is used (PQ-560)'
need $cp '^\*\*Before showing, check the draft:\*\*.*no team member.s name or email and no environment address that neither the person nor the marketing profile gave' 'the last check allows names and addresses that were given (PQ-560)'
need $cp '\*\*On a rerun the text of the campaign.s own file counts as what the person gave before\*\*' 'terms and quotes in the saved page are kept on a rerun (PQ-561)'
need $cp '^\*\*Not legal terms\.\*\*.*need a lawyer' 'binding terms are not written'
need $cp '`campaigns/<slug>\.md` in the marketing folder.*Front matter: `kind: campaign`.*\*\*and the brief\*\*' 'saved to campaigns/<slug>.md with the brief'
need $cp 'without the front matter `kind` and `source`\*\* was written by hand' 'a hand-written page is never replaced without asking'
ct=skills/campaign-page/templates/campaign-page.md
for sec in Headline 'Alternative headlines' Subheadline 'The offer' Benefits 'What users say' 'Questions about the offer' 'Call to action' 'Meta title' 'Meta description' Posts; do
  need $ct "^## $sec\$" "the template section $sec"
done
for sec in X LinkedIn Reddit; do need $ct "^### $sec\$" "the template's $sec post"; done
[ "$(grep -c 'campaign page link: ask the team' $ct)" = 3 ] || err "$ct: each post must have the link placeholder to the page"
need $ct '^\[testimonial: add a real one\]$' 'the empty social proof slot'
grep -nE '<[^>]*<' $ct && err "$ct: a placeholder holds another placeholder (above)"
grep -rnE 'ask the team\][(:[]' skills/campaign-page && err 'skills/campaign-page: a placeholder followed straight by ( [ or : (above), which Markdown reads as a link'

# The manual rules live in one file; other skills point to it instead of copying it.
for f in skills/*/SKILL.md; do
  grep -q '^A slot is an HTML comment on its own line' "$f" && err "$f copies the manual rules; point to skills/manual/rules.md instead"
done

# Every skill names the official MCP login path, never another address.
if grep -rnoE 'https?://[A-Za-z0-9.-]*plannerq[A-Za-z0-9.-]*/mcp' --include='*.md' . | grep -v "$OFFICIAL_MCP" ; then
  err "an MCP address other than $OFFICIAL_MCP appears above"
fi

# Claude Code's own validator, when available.
if command -v claude >/dev/null 2>&1; then
  claude plugin validate . || err "claude plugin validate failed"
else
  echo "note: claude CLI not found; skipped 'claude plugin validate'"
fi

[ "$fail" -eq 0 ] && echo "All checks passed." || exit 1

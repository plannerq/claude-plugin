<!-- The record /plannerq:flow writes on the item at every stop and at the end. Fill every line; write "none" rather than dropping one. Leave out this comment. -->
**Flow** · <stopped at <step> | finished> · <YYYY-MM-DD HH:MM> UTC

| Step | Result |
|---|---|
| <pick / fix> | done: <n> commits on `<branch>`, checks passed |
| test-cases | done: <n> cases / passed over: <why> |
| Manual testing | waiting: <n> cases open / done |
| e2e | done: <n> cases automated / passed over: <why> / not reached |
| review | done: <n> findings fixed, <m> left for the PR / not reached |
| pr | opened / updated / not reached |

**Where it stopped:** <the gate and why, with errors exactly as they are> / finished: the pull request is open.

**Next:** <what the person does: run the cases by hand in <environment>, answer a question, fix a check…, then `/plannerq:flow <ID>` again / a person reviews and merges the pull request>.

**Pull request:** <link> / none

**Checks:** <each check and its result> (only when `pr` ran)

**Criteria:** <the criteria table from `pr`> (only when `pr` ran)

**Left open:** <cases still open (ID and title), criteria that can't be told, findings left for the PR, area case changes waiting for a yes (ID and title, steps before → after), uncommitted files> / none

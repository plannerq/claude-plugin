Automate: <yes | no — one line why not>

**Covers:** <for a story case: `<story ID> "<story title>"` · for an area case: `<area task ID> "<area task title>"`>
- <one line per acceptance criterion: criterion <n>: <short wording> · for an area case, one line per planned line, word for word without its level>

<Only in an area case extended or updated for a story, one group per story below the area's own lines; leave it out otherwise:>
**Also covers:** <story ID> "<story title>"
- criterion <n>: <short wording>

**Source:** <area cases only: the code paths or manual page the expected results come from. Leave this line out of story cases.>

**Checked:** <area cases only: `in the app` or `from the code`; when only some steps were seen on screen, e.g. `in the app; steps 3–4 from the code (they save data)`. Leave this line out of story cases.>

**Preconditions**
- <Signed in as … (role)>
- <State the app must be in before step 1>

**Test data**
- <Exact values to use: names, numbers, files>

**Environment:** <environment from the profile, e.g. local>

<The steps go in the checklist, one per entry: "<action> → <expected result>". Leave this line out. If the checklist is off for test cases, put the steps here instead as a numbered list in the same form.>

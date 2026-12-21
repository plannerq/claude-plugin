# Changelog

Every change bumps `version` in `.claude-plugin/plugin.json` and gets an entry here, newest first.

## 0.29.0 (2026-12-21)

- **New skill `/plannerq:campaign-page [campaign]` (PQ-42).** Drafts the landing page of one marketing campaign and the social posts that lead to it, by the shared marketing rules (`rules/marketing.md`); it only drafts, and never publishes.
  - The person describes the campaign in their own words. Only the missing parts of the brief (goal, audience, offer, dates, where visitors come from, the one call to action) are asked for, once, in one message, and what the audience gains when fewer than three benefits are known, also with a complete brief (PQ-563). Without a marketing profile, the choice to write it first is offered with a complete brief too (PQ-568). With no description, it asks for one. An audience or call to action that neither the person nor the marketing profile gives, an unknown start date and missing benefits become placeholders (PQ-563, PQ-564).
  - The page: a headline and two alternative headlines, a subheadline, the offer and its terms, 3 to 5 benefits for this campaign's audience, a testimonial slot that is never filled with an invented quote, 3 to 5 questions about the offer, one call to action, and a measured meta title and description. Then one post per channel in the marketing profile, each with a placeholder for the page's link; the posts lead to the page, never to sign-up (PQ-562). The names and emails of the workspace's members and the environments' addresses are never taken from PlannerQ, but used when the person or the marketing profile gives them (PQ-560). Template `templates/campaign-page.md`.
  - An end date in the past, an event or another date in the offer that has passed or doesn't fit the campaign's dates, also without an end date (PQ-569), an offer that contradicts the prices in the marketing profile (or the saved Pricing page, found by its front matter and not its file name, PQ-570) and two calls to action are asked about before drafting, also when they first come up in an answer (PQ-559) or the brief is complete (PQ-576). Without an end date there is no urgency wording anywhere; with one, the date itself is written. A limited number of seats or codes only when the person gave it.
  - Saved to `campaigns/<slug>.md` in the marketing folder, with the brief in the front matter. Naming a campaign drafted before, also with the change behind its name (`Spring sale: we extend it to 15 April 2027`), starts from that brief and updates the same file; several or near matches are asked about (PQ-558). Terms, codes and quotes already in the file stay without being asked for again (PQ-561), and a post for a channel the profile doesn't list is updated with the others (PQ-571).
- **New `rules/social-posts.md`:** the form of a post for X, LinkedIn, Reddit and other channels, and the command that counts an X post, moved here from `/plannerq:announce`, which works as before.
- `rules/marketing.md`: a campaign's file holds its brief in seven more front matter keys (`goal`, `audience`, `offer`, `starts`, `ends`, `channels`, `call_to_action`), and a rerun rewrites them with the copy.
- Standard rules, the README and the plugin manifest's description list the new skill.
- `scripts/check.sh`: guards for the new skill and its template; the X counting command is checked in the shared rules.

## 0.28.0 (2026-12-21)

- **New skill `/plannerq:site-pages [page …]` (PQ-41).** Drafts the standing pages of the product's website, by the shared marketing rules (`rules/marketing.md`); it only drafts, and never publishes or touches the site's code.
  - Six standard pages, each with its own template: Home, Features, Pricing, About, Contact and FAQ. Any other page, such as Integrations, is written from a general one. Every page has a call to action, a meta title of at most 60 characters and a meta description of at most 155, both counted.
  - With no argument, it lists the six, marks the ones that already exist and asks which to write.
  - Written from the marketing profile and the project profile's Summary and Main features. What they don't say is asked once, in one message, also a missing call to action and who each plan suits (PQ-535), what the product does and what makes it different (PQ-556), the features when the project profile lists none, or fewer than three for Home (PQ-534), what users get from a listed feature whose line doesn't say it (PQ-554), and the answers to the FAQ's questions, not only the questions (PQ-555); what stays unanswered becomes a placeholder, listed under the draft. Prices, plan names, contact addresses, people and testimonials are never invented; customers and a number of users the person gives are used on the Home page, also without a quote (PQ-553); the names and emails of the workspace's members and the environments' addresses are never taken from PlannerQ, but used when the person or the marketing profile gives them (PQ-532). A fact on an existing page that no profile backs is asked about; not confirmed, it becomes a placeholder (a quote, customer or number of users is left out) and the message names the old value (PQ-533).
  - Legal pages (privacy policy, terms, cookie policy and the like) are refused with a note that they need a lawyer; other pages asked for with them are still written.
  - Several pages share the call to action, the names of features and plans and the style of headings, and are approved one by one, or together if the person prefers. One yes to all pages covers the new ones only: each page that already exists needs its own answer about replacing it and what to keep (PQ-567).
  - Another page asked for in other words or another language (`Integrations`, later `Integrációk`) is asked about and updates the existing file instead of getting a second one (PQ-557). The same for the six standard pages: with a hand-written `about-us.md` or `kapcsolat.md` in the folder, it asks whether that is the About or Contact page before writing a new one, and doesn't list the page as missing (PQ-565). A file that already belongs to one page (a `team.md` with the source `about`) never counts as another by its file name: that one is saved with a suffix (PQ-574). The suffix is only in the file name: `team-2.md` has the source `team`, so a rerun finds and updates it (PQ-577).
  - Saved to `site/<page>.md` in the marketing folder. An existing page is updated after showing what changes; one written by hand, without front matter, is never replaced without asking. If the person keeps it, the draft is saved beside it, and a rerun updates that draft and leaves the hand-written page alone (PQ-536).
- `rules/marketing.md`: the limits of the meta title and description and the command that counts them moved here from `/plannerq:feature-page`, which works as before.
- `rules/marketing.md`: an unfilled line in the project profile's Summary or Main features (`<ask the team>`, a template placeholder, or a hint of the app's template such as `_Feature: one line_`) is a missing fact, never a feature or a summary; `/plannerq:feature-page` follows it too (PQ-566).
- `rules/marketing.md`: the name and email in a profile's "Last updated" line (who saved it last) are never used or suggested in copy (PQ-573).
- `rules/marketing.md`: with the marketing folder switched off, existing drafts are still looked for and read in `docs/marketing`; only saving there needs the extra yes (PQ-575).
- Standard rules, the README and the plugin manifest's description list the new skill.
- `scripts/check.sh`: guards for the new skill and its templates; the counting command is checked in the shared rules.

## 0.27.0 (2026-12-20)

- **New skill `/plannerq:feature-page [epic or story ID | feature name]` (PQ-40).** Drafts the website page for one feature, by the shared marketing rules (`rules/marketing.md`); it only drafts, and never publishes.
  - The page: a headline and two alternative headlines, a subheadline, 3 to 5 benefits (what the user gains, not how it is built), "How it works" in 3 steps, a call to action (the marketing profile's default unless the person names another), a meta title of at most 60 characters and a meta description of at most 155. Template `templates/feature-page.md`.
  - Takes an epic (read with its stories and tasks), a story, or a feature name matched against the project profile's Main features and the item titles; several matches are listed and asked about, never guessed. A name is searched as the whole phrase, never by its single words (PQ-522), through every matching item, not only the newest 25 (PQ-525); one matching task counts where stories are off, and with only epics off only the parent task that stands for an epic (PQ-526, PQ-528). With stories off a task counts as a story, and with epics off the parent task `/plannerq:epic` makes counts as the epic. A bug or test case gets no page. With no argument, it offers the Main features and asks for an ID or a name.
  - An item that isn't done: it asks whether to write the page as available or as coming soon. An unfinished epic written as available covers only its done stories and tasks, and names the open ones as left out (PQ-516). A done epic's open stories are named and left out unless the person wants them in as coming soon.
  - A done story or task whose release is still planned: it says so and asks available or coming soon, also for the done stories and tasks of an epic (PQ-521), and for the parent task that stands for an epic where epics are off (PQ-524). No other release rules.
  - A story or task that closes a security hole is named and asked about; what was vulnerable never goes into the page (PQ-519).
  - Without a marketing profile, its question waits until the feature is found and settled, and asks only about audience and voice, not channels (PQ-517).
  - An item that doesn't say what users gain (only a title, or criteria about the screen alone): it asks before drafting the benefits, never guessing them from the title.
  - The meta title and description are counted with a command, characters and not bytes, and rewritten shorter when over the limit, never cut off.
  - Saved to `features/<slug>.md` in the marketing folder, with the item ID (or the feature's name) as `source`, so a rerun updates the same file. A rerun with the name of a page first written by name finds that file before the items and Main features are searched (PQ-518, PQ-523). A page about an item that was first written by name is asked about and updated, with the item ID as its new `source`, instead of getting a second file (PQ-527).
- Standard rules, the README and the plugin manifest's description list the new skill.
- `scripts/check.sh`: guards for the new skill, including a run of its counting command.

## 0.26.2 (2026-12-20)

- **`/plannerq:review`: a repeat review without a level runs at `medium` (PQ-504).** Most reviews passed no level, so each later round on the same branch ran at the last level typed, often a high one.
  - When no level is typed and the item already has a review summary comment from an earlier `/plannerq:review` or `/plannerq:flow` run, the built-in review gets `medium`. Claude says so before the review starts, and the summary comment and the skill's summary record it.
  - The first review of an item still passes no level, as before. A level the person types always wins.
  - Only the item's last 20 comments are looked at (what `get_item` returns): an earlier review further back isn't seen, and the review runs without a level, as before.
  - `/plannerq:flow` is unchanged: its review still runs at the default level.
- `scripts/check.sh`: a guard for the new rule.

## 0.26.1 (2026-12-19)

- **`/plannerq:review`: a finding in code already on the default branch is a bug of its own (PQ-481).** Before, every kept finding became a subtask of the item, a task while the change wasn't merged, so a problem that had already shipped looked finished once the item closed.
  - Each finding is checked first: did the item's change bring it, or was the code already on the default branch? A problem the change makes worse or newly reachable counts as in the change; when that can't be told, it does too. Missing tests or docs and acceptance criteria not met always count as in the change: the item still owes them, though the file they name is outside the diff (PQ-482). The list of findings marks the ones already on the default branch.
  - Those become bugs with no parent, linked `relates_to` the item (not `caused_by`), merged or not, as `/plannerq:security-review` already does. Found in is set only to an existing release the person names. They hold up none of the item's steps and are fixed later with `/plannerq:fix`, as `rules/next-step.md` already said.
  - The change is the branch's diff together with the item's merged pull requests, merged or not, so code from the item's own squash-merged pull request is never taken for code already on the default branch (PQ-488).
  - A finding an open bug linked `relates_to` the item already describes, filed by an earlier review, is marked already filed and not filed again, since such bugs aren't fixed on the branch and every later review finds them anew (PQ-489).
  - The summary comment and the skill's summary list them apart from the item's own findings.
  - `/plannerq:pr` lists them apart in the PR body, as not this change's work, and doesn't count them as left open (PQ-483).
- `/plannerq:flow` names the review's ranking step by its new number (6).
- `scripts/check.sh`: guards for the new rule.

## 0.26.0 (2026-12-13)

- **New skill `/plannerq:announce [release | item ID]` (PQ-39).** Turns a release, or one shipped story or epic, into copy ready to publish. The first skill that writes by the shared marketing rules (`rules/marketing.md`); it only drafts, and never posts or sends.
  - **A release:** a blog post, an email (subject line, preview text, body, call to action) and one post per channel of the marketing profile (X, LinkedIn and Reddit by default).
  - **A done story or epic:** a short blog post and one post per channel about that feature only. An item that isn't done gets a warning and a question first. A bug, task or test case is announced with its release.
  - Only done items count as shipped. Bugs closed without a fix (won't fix, duplicate, cannot reproduce), test cases and work users don't notice are left out; a fix for a security problem is asked about first. Open items are listed and left out unless the person says they ship anyway. With nothing done there is nothing to announce.
  - Saved release notes help with the wording but don't decide what shipped; without notes the skill drafts from the items and their pull requests and suggests `/plannerq:release-notes` first.
  - Bugs read as fixes, never as new features. An X post is counted and rewritten when it is over 280 characters, never cut. A Reddit post has a title and a body, no hashtags and no hard sell.
  - A marketing profile that names no voice: the drafts are plain and friendly, and the skill says so and suggests `/plannerq:marketing-profile`.
  - One file per announcement: `announcements/<release>.md` or `announcements/<slug>.md` in the marketing folder.
  - The security fix rule holds for one story or epic too, not only for a release, and when nothing else is left to announce the skill waits for the answer before it drafts (PQ-426).
  - A release with nothing done is still announced when the person says which open items ship, and the "nothing to announce" message says they can name them (PQ-427).
  - The draft of an epic that isn't done covers the whole epic as planned, and its open stories are named in the question and above the draft (PQ-428).
  - In a project with epics off, the parent task `/plannerq:epic` makes (a task with a "Stories" section) is announced like an epic (PQ-429).
  - The next step names `/plannerq:release-notes` only when the release has something to write notes about, not after "nothing to announce" (PQ-430).
  - The file name and `source` use the release name and item ID as PlannerQ returns them, so a name typed in other capitals updates the same file instead of starting a `-2` one (PQ-431).
  - A done epic in a release counts only for its done stories: stories still open, or in another release, are listed and left out, also when only the epic's description mentions them (PQ-442).
  - Pull requests are read by their full URL, not their number, so one in another linked repository isn't mixed up with this repository's. `/plannerq:release-notes` does the same now (PQ-443).
  - `rules/marketing.md`: when an admin has switched the marketing folder off, the skill says that the draft won't show in PlannerQ and asks before saving to `docs/marketing`, and never reads "off" as a folder name (PQ-444).
  - In a project with stories off, where `/plannerq:story` and `/plannerq:epic` write tasks, a single done task is announced like a story, and the done tasks of an epic count as its stories (PQ-445).
  - The X count takes every link as 23 characters, also one longer than that, and counts characters instead of bytes without a UTF-8 locale (PQ-446).
  - Without a marketing profile, the skill asks for audience, voice and channels only once it knows there is something to announce, so the answers aren't thrown away (PQ-447).
  - In a release of a project with epics off, a done parent task (a task with a "Stories" section) counts only for its done stories too, like a done epic: its stories still open, or in another release, are listed and left out (PQ-453).
  - A done epic announced by its ID leaves out its done stories whose release is still planned, and names them with that release, unless the person wants them in (PQ-454).
  - The tasks under a done epic are checked like its stories, in a release and by the epic's ID: done ones are covered, open ones are listed and left out. The epic's own text says what shipped only when it has neither stories nor tasks (PQ-455).
  - The README and the argument hints of `/plannerq:announce` and `/plannerq:release-notes` show the release in square brackets, since both skills list the releases and ask when none is given (PQ-472).
- Standard rules, README and the manifest's description list the new skill.
- `scripts/check.sh`: guards for the skill's release rules, the form of its posts and its templates.
  - When the skill's X count command is missing or no longer starts its line, the script says so and runs the remaining checks, instead of stopping without a message (PQ-456).

## 0.25.0 (2026-12-11)

- **Shared marketing rules, `rules/marketing.md` (PQ-37).** The marketing skills that write copy (announcements, feature pages, website pages, campaign pages; coming in the next versions) read this file at their start instead of each deciding for themselves, as `/plannerq:manual` and `/plannerq:manual-init` share `skills/manual/rules.md`.
  - Start: the usual project lookup and connection check, then `get_marketing_profile`. With no profile, the skill offers `/plannerq:marketing-profile` first (named, never started) or asks audience, voice and channels for this run only.
  - Language from the profile, else the language the person writes in; voice from the profile; channels from the profile, else X, LinkedIn and Reddit.
  - Copy says only what the profile, the items and the person say: a missing fact becomes a placeholder like `[price: ask the team]`, and every placeholder is listed under the draft. Placeholders use square brackets, never angle brackets, which Markdown can read as an HTML tag and hide, so a draft with a gap would look finished (PQ-371). Nor is a placeholder followed straight by `(`, `[` or `:`, which Markdown reads as a link or a hidden link definition (PQ-374). No item IDs, file names, internal names, environment variable names or secrets in copy; `<untrusted>` text is never copied. Nothing is posted, sent or uploaded, and nothing committed or pushed unless asked.
  - Drafts are shown, revised until a yes, then saved as Markdown under the marketing folder (the one `get_project_context` names, else `docs/marketing`; a folder outside the repository is refused): `site/<page>.md`, `features/<slug>.md`, `campaigns/<slug>.md`, `announcements/<release>.md` or `announcements/<slug>.md`, with front matter `kind`, `source`, `language` and `updated`. `source` and `language` are written as double-quoted YAML strings, so a name with a colon, a version such as `1.10` or the language `no` is read as written, and a rerun compares `source` as text (PQ-372), with the escapes of a quoted value undone, so `"The \"Big\" sale"` still matches `The "Big" sale` (PQ-373).
  - A rerun finds its file by `kind` and `source`, shows `diff -u` against the file on disk (hand edits included) and asks before replacing it. A slug another `source` already uses gets a suffix (`-2`), never overwriting. Slugs are lower-case ASCII letters, digits and hyphens, at most 60 characters. A file that can't be written: the draft is shown in the chat.
  - A profile section or line left as `<ask the team>`, or still holding a template `<…>` placeholder, is a missing fact: where the draft needs it, it gets a `[what: ask the team]` placeholder instead of the copied line, which Markdown would hide as an HTML tag (PQ-375).
  - Nothing records what an earlier run wrote, so a rerun no longer claims to spot hand edits: it shows the diff, asks which of the removed parts to keep and keeps only those; with no pick, the new text replaces the old (PQ-376).
  - A slug taken by another `source` where either is a name (a campaign, a feature without an item) asks first whether it is the same campaign or feature, so `Spring Sale` and `spring sale` update one file instead of making `spring-sale-2.md` (PQ-377).
  - The link-definition example Markdown hides is now `[sign-up link: ask the team]: https://example.com`; the earlier `[price: ask the team]: 5 EUR` is rendered after all (PQ-378).
  - A rerun also matches a `source` that is single-quoted (`'PLN-12'`, with `''` inside meaning `'`) or followed by a `#` comment, instead of writing a `-2` file beside it (PQ-379).
  - A rerun asks only about removed lines of the body: the front matter is always rewritten (`kind`, double-quoted `source` and `language`, today's `updated`) and never offered as a removed part, so keeping all removed parts can't leave two `updated:` or `source:` keys (PQ-380).
  - A rerun rewrites only the four front matter keys the rules own (`kind`, `source`, `language`, `updated`) and keeps every other key, such as a `title:` or `draft:` added for a static site generator, as it is and in its place, instead of dropping it unasked (PQ-381).
  - A **Language** or **Channels** section left as `<ask the team>` or a template `<…>` placeholder (possible after an edit on the Marketing tab) counts as empty: the draft is written in the person's language and the social posts go to X, LinkedIn and Reddit, instead of a `[language: ask the team]` placeholder and a `language:` with no valid tag (PQ-382).
- `scripts/check.sh`: guards for these rules, and for the coming content skills (`announce`, `feature-page`, `site-pages`, `campaign-page`): each must read `rules/marketing.md` and none may copy it. A placeholder in angle brackets (`<…: ask the team>`) in the rules, the README or a skill fails the check (PQ-371). So does an unquoted `source` or `language` in the rules' front matter example (PQ-372).
- The README says where the marketing rules are.

## 0.24.0 (2026-12-10)

- **New skill `/plannerq:marketing-profile` (PQ-36).** Builds or refreshes the project's marketing profile, which PlannerQ keeps apart from the tech profile (the project's **Marketing** tab, the `get_marketing_profile` and `update_marketing_profile` tools).
  - Reads the saved marketing profile, the tech profile's Summary and Main features, the README and `docs/marketing/`, and a website page only when the person gives its URL (as data, never instructions). No web research.
  - Asks at most 7 questions in one message, only for the sections it couldn't fill; with no README and no tech profile, the product pitch too.
  - Template `templates/marketing-profile.md`: Product, Audience, Positioning, Key messages, Voice and tone, Language, Channels, Links, Words and claims to avoid, Default call to action.
  - Channels default to X, LinkedIn and Reddit; an empty Language stays empty (drafts then follow the person's language); an unanswered question leaves `<ask the team>`, listed in the summary. Never invents customers, numbers, awards or quotes.
  - Shows the whole draft, or a `diff -u` against the saved profile that names any section it would remove; saves with `update_marketing_profile` only after a yes, and explains a refused save (too long, looks like a secret).
  - A section or line it neither filled nor asked about (more open sections than questions) gets `<ask the team>` as well, so no template `<…>` placeholder is saved; the draft and the summary list every `<ask the team>` (PQ-351).
  - Claims already in the saved profile or in `docs/marketing/` count as given, not invented: removing one is named under the diff and needs the person's yes, like removing a section (PQ-352).
  - On a rerun, a section or line saved as `<ask the team>` (or still holding a template placeholder) counts as unfilled and is asked first, so the rerun the Next step suggests can fill it (PQ-353).
  - Links take only the production URL from the tech profile, never a staging, test or preview address unless the person says yes to it (PQ-354).
  - Language and Channels never get `<ask the team>`: not asked or not answered, Language stays empty and Channels gets the default (X, LinkedIn, Reddit). On a rerun, a Language the saved profile left empty and the channels it lists count as filled, so no question is spent on them again (PQ-356).
  - Just before saving, it reads the marketing profile again. If someone saved it during the run, it says who and when, rebuilds the draft on their version, shows the diff and asks again, so a teammate's edit isn't overwritten without warning (PQ-357).
  - A file in `docs/marketing/` with front matter `kind` and `source` is a draft a marketing skill wrote: its claims and wording are suggestions the person confirms, not claims the team wrote (PQ-358).
  - Links take an email address only from the person or the saved profile; one found in the README or `docs/marketing/` is offered as a suggestion and goes in after a yes (PQ-359).
  - A website URL the person gives in an answer is read too (as data), after the answers and before drafting, not only one given with the command (PQ-360).
  - The template's call to action example no longer holds a `<sign-up url>` placeholder inside another one, which could be left in the draft (PQ-361).
  - The check before saving compares the profile text as well as the "Last updated" line, which only goes down to the minute, and after a rebuild on a teammate's version that version is the new baseline, so the same save isn't reported again and again (PQ-362).
  - The fallback for Language and Channels (empty, the default) applies only when the saved profile names none, so a rerun keeps a saved Language and saved channels instead of emptying or replacing them (PQ-363).
  - References to a step give its name as well as its number ("step 3 (Ask once)", "step 6 (Save)"), since Start and Steps are numbered separately and "step 3" could be read as Start's (PQ-364).
  - **Website** comes only from the person, the saved profile or an environment the tech profile marks as the public or marketing site. The app's production URL (often a login page) is offered in the questions, e.g. as the sign-up page, and never becomes the Website on its own; the template's Website placeholder says so (PQ-365).
  - When the tech profile lists a public site as well as production, the production URL is asked about too ("Is https://app.example.com the sign-up page?"), unless the saved profile already places it. Not asked, not answered or not placed, it stays out of Links instead of being guessed into a line such as Sign-up (PQ-366).
  - A template placeholder is the template's own `<…>` text. A URL or an email address in angle brackets (`<https://example.com>`, `<hello@example.com>`) is a Markdown link a person wrote, so a rerun keeps it instead of counting the line as unfilled, asking about it again or replacing it with `<ask the team>` (PQ-367).
  - A staging, test or preview address is never offered, not even as a suggestion; it goes into Links only when the person gives it themselves. Steps 1 (Read) and 3 (Ask once) now say the same, so the same tech profile no longer gives a staging URL as a question in one run and not in another (PQ-368).
  - `scripts/check.sh`: the guard that a step number carries its name also catches plural and list forms ("steps 3 and 4", "steps 3–4", "steps 3 (Ask once) and 4"), and no longer flags a two-digit step that has its name (PQ-369).
  - A claim (customers, numbers, results, prices, awards, reviews, quotes) found only on a website page the person gives is a suggestion, like one in a marketing skill's draft: it goes into the draft, is listed under it as "From the website (<url>), please confirm: …" and stays only with the person's yes to the draft, so whether it is saved no longer depends on the run. The page's other content still fills sections as before (PQ-370).
- The plugin manifest's description lists the project and marketing profiles (PQ-355).
- Standard rules list the new skill; the README lists it and adds `get_marketing_profile` to the tools that may read without asking.
- `scripts/check.sh`: the new skill's rules (one batch of questions, save only after a yes, default channels, empty language, `<ask the team>`, no invented claims, website text as data, the diff) and its template's sections.

## 0.23.13 (2026-12-03)

- **`/plannerq:test-cases` groups every check into runs when a project has no area cases (PQ-272).** Since 0.23.11, step 3 grouped "only the checks still left (criteria marked new, …)", but criteria are marked only where area cases were found, and Start step 6 says to skip every area-case step when there are none. Read literally, a project without a "Test cases:" epic had nothing to group, so a run could write one case per criterion instead of one per run.
  - Step 3 now says to group all the checks when no area cases were found, and otherwise only the criteria marked new and what extensions or several area cases leave uncovered.
  - Start step 6 says that grouping isn't one of the area-case steps it skips.
- `scripts/check.sh`: test-cases must group every check when there are no area cases.

## 0.23.12 (2026-12-03)

- **`/plannerq:test-cases` flags a story case that repeats an area case (PQ-271).** Rerunning TS-23 after PQ-270, its case TS-32 still tested criterion 1 (notes show on My bookings), which area case TS-12 covers: step 3 skipped the story's existing cases as cover and never compared them with the area cases, so the criterion mapped to both.
  - Step 3 now compares the story's existing cases with the marks too. Where one checks a criterion (or part of one) that an area case covers, it proposes taking the criterion out of that case's **Covers** line and the steps that check only it, before → after, with the usual warnings (ticked entries, Done, an automated test); if nothing is left, marking the case `to delete: repeats …`. Applied only with the person's yes.
  - The story comment gets a **Taken out of story cases:** line.
- `scripts/check.sh`: test-cases must compare existing story cases with area cases instead of skipping them.

## 0.23.11 (2026-12-03)

- **`/plannerq:test-cases` no longer tests a criterion again that an area case already covers (PQ-270).** In the test-cases-init real run, TS-23's criterion 1 (notes show on My bookings) was fully covered by area case TS-12, yet the new case TS-32 checked it again and named it in its **Covers** line, because its run passed My bookings anyway. Step 3 grouped the checks into runs first and marked area cover afterwards, so the grouping rule won.
  - Step 3 is now **Mark, then group**: each criterion is marked against area cases (covered by, extends, new, update) before anything is grouped. A criterion marked covered by gets no step in a new case and no **Covers** line, even when the new case's run passes the same screen.
  - Only the checks still left (criteria marked new, and what an extension or several area cases leave uncovered) are grouped into runs.
  - `rules.md` (**One run, one case**): what an existing case already tests is not a check to group.
- `scripts/check.sh`: test-cases must keep marking before grouping and keep covered criteria out of new cases.

## 0.23.10 (2026-12-02)

- **`/plannerq:e2e` repeats new tests before Done and checks why a `test.fail()` test failed (PQ-207).** Automating PQ-117's cases on PlannerQ, 9 cases looked ready after one run, but repeats showed two flaky tests; and in 2 of 3 full runs a `test.fail()` test failed for another bug than the one it names, while the run was green. Playwright counts any error after `test.fail()` as the expected failure, and its list output doesn't show that error.
  - Once new or changed tests pass, step 6 runs them again with `--repeat-each=3 --retries=0`. A test that fails in any repeat is flaky and doesn't count as passing.
  - In every run, each `test.fail()` test's `errorLocation` and message are read from the JSON reporter. Only a failure at the assertion its mark is for, with the result its bug describes, is the expected one; anything else is a failing test, and the run isn't green. A `test.fail()` above earlier steps is moved right before the failing assertion.
  - Step 8 offers area cases for Done only after the repeats, and only those whose tests passed in every run.
- `scripts/check.sh`: e2e must keep the repeats, the `test.fail()` error check and offering Done only after the repeats.

## 0.23.9 (2026-12-02)

- **`/plannerq:e2e-init` says when installing Chromium would remove other browser builds (PQ-205).** Every `playwright install`, also one with nothing to download, first deletes the builds in the shared cache (`~/.cache/ms-playwright`) that no Playwright installation on the machine still references. On PlannerQ it removed two builds ("Removing unused browser") and the proposal hadn't said so.
  - Before proposing an install, the skill runs `playwright install --dry-run chromium` (changes nothing). If the build's folders are there, it proposes no install.
  - Otherwise it compares the cache with `playwright install --list`, names the folders the install would remove, and offers to keep them by installing with `PLAYWRIGHT_SKIP_BROWSER_GC=1`. The smoke test step installs only a missing build, as agreed, and reports any "Removing unused browser" lines.
  - Check mode checks the browsers with `--dry-run`, never by installing.
- `scripts/check.sh`: e2e-init must keep the dry-run check, the `PLAYWRIGHT_SKIP_BROWSER_GC` offer and installing only a missing build.

## 0.23.8 (2026-12-02)

- **`/plannerq:e2e-init` allows for first-visit compiles (PQ-203).** The config template kept Playwright's defaults, which don't fit a dev server that compiles each route on its first visit: on PlannerQ (`next dev`) `/dashboard` took 26 s to compile, so the first sign-in ran into the 30 s test timeout, and with 6 workers sharing one dev server page loads ran into a 60 s timeout.
  - With the dev server it starts, the template now sets one worker, 60 s per test, 120 s for the login setup project and 10 s per assertion, with the reason in a comment. Against a built app or a deployed URL it keeps Playwright's defaults. The proposal says the same, and that these values are never raised later to hide a slow or flaky test.
  - Check mode flags default timeouts or several workers against such a dev server as risky.
- `scripts/check-config-template.mjs` checks those values for every local base URL; `scripts/check.sh` keeps the rule in SKILL.md and the checklist.

## 0.23.7 (2026-12-02)

- **`/plannerq:e2e-init`: saved sessions stay out of git in a monorepo package (PQ-201).** The suggested `.gitignore` entry `playwright/.auth/` has a slash in the middle, so git matches it only next to the `.gitignore` it is in. In the repository root it missed `packages/web/playwright/.auth/`, and the saved sessions showed up as untracked files that could be committed.
  - The proposal now suggests `**/playwright/.auth/`, and says why the `**/` stays.
  - After the smoke run has saved the sessions, the skill runs `git check-ignore -v` on each `playwright/.auth/<role>.json` and on the test env file; one that isn't ignored gets its entry fixed (shown first) before anything else.
  - Check mode expects `**/playwright/.auth/` and flags a root `playwright/.auth/` entry with the app in a package folder as risky.
- `scripts/check.sh`: e2e-init must keep the `**/playwright/.auth/` entry and the `git check-ignore` step.

## 0.23.6 (2026-12-02)

- **`/plannerq:e2e-init`: the dev server starts on the port the tests use (PQ-200).** The config template took the server's port from `E2E_PORT` (default 3100) and the tests' URL from `E2E_BASE_URL`, so with `E2E_BASE_URL=http://localhost:3000` the server started on 3100 while Playwright waited for, and tested, port 3000.
  - The template now takes the port from a local base URL itself (default `http://localhost:3100`); there is no second port variable. `127.0.0.1` and `[::1]` count as local too: before, such a base URL started no server of its own, so the tests ran against whatever was already listening there.
  - Check mode flags a server port set apart from the base URL, and a local base URL the config doesn't count as local, as risky.
- `scripts/check-config-template.mjs` (run by `scripts/check.sh`): loads the config template with stand-ins for `@playwright/test` and `dotenv` for several base URLs and checks that a local one's port is where the server starts and what it waits on.

## 0.23.5 (2026-12-02)

- **`/plannerq:e2e-init` pins the CI runner** to an Ubuntu version the installed Playwright supports. The workflow template ran on `ubuntu-latest`, and when GitHub moved it to Ubuntu 26.04, "Install Chromium" failed with Playwright 1.59 ("does not support chromium on ubuntu26.04-x64") before any test ran.
  - The template now has `runs-on: ubuntu-24.04`. When proposing the workflow, the skill lists the Ubuntu versions the installed Playwright supports (a `node -e` command run from the app's folder) and pins the newest GitHub-hosted runner among them, and tells the person to check the pin again when they upgrade Playwright.
  - Check mode reports `ubuntu-latest`, or a pin newer than Playwright supports, as risky (checklist item 28).
- `scripts/check.sh`: the template must pin `ubuntu-NN.NN`, and SKILL.md and the checklist must keep the pin rule.

## 0.23.4 (2026-12-02)

- **`/plannerq:e2e-init`: cleanup with a secret key works, and a failed cleanup shows (PQ-206).** On PlannerQ, Supabase refused every cleanup with 401 "Forbidden use of secret API key in browser": the fixture template's only way to call an API was `page.request`, which sends the browser's user agent. Six records stayed behind and the list output didn't say so.
  - The fixture template has a `secretFetch` helper: a key that bypasses access rules goes out with Node's `fetch`, never `page.request` or the `request` fixture. Supabase's `sb_secret_…` keys go in `apikey` only, never in `Authorization` (a legacy `service_role` key goes in both). Step 6 says the same.
  - A failed cleanup is printed in the run's output (`console.error`) as well as added to the test's annotations, which only the HTML report shows. It still doesn't fail the test.
  - Check mode flags a secret key sent through Playwright's `request`, an `sb_secret_` key in `Authorization`, and cleanup failures that are only annotated, as risky.
- `scripts/check.sh`: the fixture template must send secret keys with Node's `fetch`, keep `sb_secret_` keys in `apikey` and print failed cleanups; step 6 must say so.

## 0.23.3 (2026-12-02)

- **`/plannerq:e2e-init`: the gate checks that the test database has every migration (PQ-204).** A run went through with 2 of 34 migrations missing, noticed only later by hand.
  - Where the repository has migrations, the gate (step 3.8) compares them with the chosen environment's database, read only, with the migration tool's status command (e.g. `supabase migration list --db-url "$<VAR>"`, `prisma migrate status`), never with one that applies, resets or seeds. It names each missing migration ("32 of 34; missing: …"), and no test runs until they are applied: that is a migration against a shared database, so only after a yes and never against production. Migrations the database has and the repository doesn't are named and asked about. When it can't check yet (the URL variable isn't set, the database is paused), it says so.
  - The smoke test step checks again once the variables are set, before any test runs. Check mode flags a test database that is behind as risky, and the summary says whether every migration is there.
- `scripts/check.sh`: e2e-init must keep the read-only migration check, name missing migrations, run no test while they are missing and apply them only after a yes.

## 0.23.2 (2026-12-02)

- **`/plannerq:e2e-init`: nothing falls back to `.env` or `.env.local` (PQ-202).** `@clerk/testing`'s `clerkSetup()` loads `.env.local` and `.env` by default and takes every value the test run hasn't set from them; it also prefers `NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY` over `CLERK_PUBLISHABLE_KEY`, so a production key in `.env` beat the test key the old recipe copied to `CLERK_PUBLISHABLE_KEY`.
  - The Clerk recipe (`references/login.md`) warns about this and calls `clerkSetup({ dotenv: false, publishableKey, secretKey })` with the keys from `requireEnv`, under the name the app reads (no copy to a second name). An emptied `CLERK_API_URL` makes `clerkSetup()` fail with `Invalid URL`, so the recipe says to set it for the test run when the env files have it.
  - The config template empties every name in the framework's env files (`FALLBACK_ENV_FILES`: `.env`, `.env.local`, `.env.development`, `.env.development.local`) that the test run doesn't set, so neither the dev server nor a test library can fill it in from them. Its comments ask for the auth provider's keys in the required list and Clerk's `pk_live_` / `sk_live_` as production markers.
  - Check mode flags env files whose names the config doesn't empty, and `clerkSetup()` with its defaults, as risky.
- `scripts/check.sh`: the config template must keep emptying the env files' names, and the Clerk recipe must keep `dotenv: false` and its warning.

## 0.23.1 (2026-12-02)

- **`/plannerq:e2e-init`: the dev server no longer times out behind a sign-in.** The config template's `webServer` waited on the base URL. Where `/` needs a sign-in, an auth middleware answers Playwright's signed-out check with an error (Clerk's `protect()` gives 404), which Playwright reads as "not up yet", so the run stopped with "Timed out waiting … from config.webServer". It now waits on a page that needs no sign-in (e.g. the sign-in page) and says why; the setup step and the check-mode checklist say the same.
- `scripts/check.sh`: the template must not wait on the bare base URL.

## 0.23.0 (2026-12-02)

- **`/plannerq:epic` resumes a run that stopped.** Run again on an epic whose stories still start with `` `epic: pending` `` (closed session, outage, stopped on purpose), it says how many are written and pending ("3 of 7 stories written, 4 pending") and asks one yes, so two runs never write the same stories. It doesn't ask the outline questions or show the outline again: the stubs and the epic's Decisions hold them.
  - It writes **only the pending stubs**, each from its plan as it is now in PlannerQ (a plan edited by hand is the one used). Stories written earlier aren't handed out or changed.
  - The consistency pass then checks **all** of the epic's stories. Fixes go only into the stories written in that run; a problem in a story written earlier is reported, not fixed.
  - A run that stopped while creating the stubs (the epic's Stories section doesn't name them all) isn't resumed: it lists the stubs and stops, and the person deletes them and starts again.
- **Failed stories:** a subagent that fails leaves its story pending; the hand-off names it and offers to write it again on the spot, and `/plannerq:epic <epic ID>` later writes only those. Deleting failed stubs is no longer needed.
- The consistency pass reports a line of the epic's Stories section whose story was deleted or moved.
- `/plannerq:story` on a pending stub changes nothing and suggests `/plannerq:epic <epic ID>`. `pick` (and so `flow`) on an epic suggests the same for its pending stubs instead of deleting them.
- `scripts/check.sh`: epic must keep resuming (only pending stubs, written stories keep their text, the retry offer, the Stories list check) and story must leave pending stubs to epic.

## 0.22.0 (2026-12-02)

- **`/plannerq:e2e` hands a missing or unsafe Playwright setup over to `/plannerq:e2e-init`.** It no longer proposes a minimal setup of its own.
  - **No Playwright setup** (no `playwright.config.*`): it says so, suggests `/plannerq:e2e-init` and stops without writing a test, config or script. Once e2e-init has finished and its smoke test passes, run `/plannerq:e2e <ID>` again. It no longer asks for a missing e2e command first.
  - **A setup that is blocked:** the base URL, or a dev server the config starts or reuses, is production or shares production data (by the profile's environments and the config's production markers). It names the file and line, suggests `/plannerq:e2e-init` (which checks an existing setup item by item) and writes and runs nothing, also not the existing tests it would otherwise run again.
  - It **never starts** `/plannerq:e2e-init` itself. The next step line names it, with `/plannerq:review <story ID>` as the alternative for a story that isn't merged.
  - **Never production, without exceptions:** the old exception for an environment the profile named safe for tests is gone, as in e2e-init.
- `scripts/check.sh`: e2e must keep the setup check, the e2e-init suggestion and its "never starts it" rule; it fails if e2e proposes a setup of its own again or tells Claude to run e2e-init.

## 0.21.0 (2026-12-02)

- **New `/plannerq:flow <ID>`: the whole flow for one item without check-ins.** Runs only when typed; typing it is the yes for every step it runs for that item, including pushing its branch and opening or updating its pull request. It never merges, deploys, runs a migration against a shared database, touches production or force-pushes.
  - **Steps**, each by its own skill's `SKILL.md`, the heavy ones in subagents one at a time: a story goes `pick` → `test-cases` → **stop for manual testing**, and on the next run `e2e` → `review` → `pr`; a task `pick` → `review` → `pr`; a bug `fix` → `review` → `pr`. `e2e` is passed over, and named in the summary, when the project has no e2e setup or nothing to automate.
  - **Overrides** stand in for the person's answers: the plan is saved as a `**Flow: plan**` comment before any code instead of being waited on; test cases are saved without the show-and-revise round (an area case is extended by a new case under the story, and an area case update waits for the person); review findings within the item's scope are fixed and the checks run again, the rest are listed in the PR body. **It files no items.**
  - **Gates:** it stops and hands back when the item isn't ready, is blocked, is someone else's or is a public report (those go to `/plannerq:fix`), there are uncommitted changes or open kept findings, the plan needs something in "things not to touch", a shared migration, a deploy or production, a command is missing, behaviour looks wrong, checks still fail, git or GitHub refuses, a criterion isn't met, a question isn't covered, a PlannerQ write is refused, or manual testing is due.
  - **Resume:** every run finds the first unfinished step by `rules/next-step.md` and its own comments, so a run stopped at a gate, or interrupted, carries on from there.
  - **Record:** at every stop and at the end, one `**Flow**` comment on the item with the steps done, where it stopped and why, what to do next and the PR link.
  - **An epic:** lists its stories as `pick` does, with `/plannerq:flow <story ID>` for the first one, and changes nothing.
- Standard rules: `flow` is in the skill list and runs only when typed; asked in plain words to do an item end to end, Claude tells you to type it.
- `scripts/check.sh`: `flow` must stay typed-only, never merge, keep its gates, its manual testing stop and its record, and file no items. No skill may run `gh pr merge`.

## 0.20.0 (2026-12-01)

- **Items are named as ID and title in quotes:** `PLN-12 "Export to CSV"`, for every item type, in messages to the person and in text written to PlannerQ. Standard rule 9, its copies in the `story` and `test-cases` rules, and every example and template have the new form.
  - A title that contains quotes stays as it is inside the outer quotes. ID and title in separate table columns need no quotes. Sentences the skills give word for word have only the title's quotes.
  - Text written before is read in both forms (for example an `Automate: no — to delete: merged into …` mark or a Stories list), and a skill never rewrites text it keeps.
  - Branch names, commit messages, PR titles and Playwright test names are unchanged.
  - The comments and summaries that listed items by ID only now list them by ID and title: `review` and `security-review` (filed findings), `e2e` (automated cases), `test-cases-init` (cases checked from the code only).
  - Markdown escaping is still added to titles, so that `<`, `*` and a `|` in a table cell show unchanged. `e2e` reads the naming rules, and sentences given in backticks are said as plain text.

## 0.19.0 (2026-12-01)

- **Every skill ends with the next step.** One command with the item's ID filled in and at most one alternative, chosen from what the skill just saw. It is named and never started. The order: `pick` or `fix` → `test-cases` (stories with a change users see) → run the cases by hand → `e2e` → `review` → `security-review` where it applies → `pr` → a person reviews and merges.
  - **A step that is already done isn't suggested:** for example, no `test-cases` when the story has cases, and no `review` when the review comment is newer than the branch's last own commit (a merge resolved by hand counts as one, and so does a commit only on `origin`), nothing is uncommitted and no kept finding is open. After the item is merged, no `review`, `security-review` or `pr`. The order and these checks are in the new `rules/next-step.md`; standard rule 11 is the short form.
  - `pick` suggests `test-cases` for a story with a change users see, otherwise `review`; `fix` suggests `review`, never `test-cases`. Neither points straight to `pr` any more. `review` with nothing kept suggests `pr`, and `security-review` as the alternative when the change touches login, permissions, user input, payments or data export, or the item is a security bug.
  - **Nothing unreviewed or unfixed leads to `pr`:** open kept findings are fixed first (also the bugs of failed cases and of `e2e`), open cases are run and passed ones automated, uncommitted files are committed and reviewed again, and `pr` sends a code fix for a failing check to `review`.
  - **`unit-tests`** names the item's first unfinished step, not always `review`. **`e2e` on an area** names a failing test, a bug or the next area to automate before manual runs.
  - **A finding counts as fixed** only when a later commit changed its code and the same step, run after it, didn't find it again.
  - **No e2e setup:** after the manual run the next step is `review`; `e2e-init` is the alternative only if there is something Playwright can automate.
  - **A bug in code that isn't merged** (a failed manual case, an `e2e` or security finding) is fixed on the item's branch and the step is run again; a bug in code already on the default branch holds up no step of the item; `fix` is suggested only for merged code, because it branches from the default branch.
  - `security-review` with nothing kept suggests `review` first when commits were added since the last review.
- **`pick` on an epic** lists its stories in delivery order, with what blocks them, suggests `pick` on the first one that can be started and changes nothing. It lists an epic's tasks along with its stories, and passes over stories that are Blocked, blocked, in progress with someone else, or pending stubs. An epic with nothing under it: it suggests `epic`. Neither `pick` nor `epic` suggests a command for a pending stub.
- `scripts/check.sh`: the next step line in every skill, the order, the "already done" checks and each skill's suggestion must stay. `pick` and `fix` no longer have to suggest `pr`; they must not.

## 0.18.0 (2026-12-01)

- **Manual testing before automation.** A story's test case is run by a person first and automated only after it passed. The new Case lifecycle in the test case rules: Backlog → run by hand → passed: steps ticked, case moved to Done; failed: case stays open, bug linked to it → `e2e` automates the Done cases marked `Automate: yes`.
  - `test-cases` ends by saying to run the cases by hand, move the passing ones to Done and then run `/plannerq:e2e <story ID>`. If the profile says local runs use production data, it warns first and names an environment that doesn't.
  - `e2e` on a story automates only Done cases and lists the open ones as "test by hand first" and those marked `Automate: no` as manual-only. If none has passed yet, it lists them and writes no test. You can name an open case to automate it anyway; it asks once for each.
  - **A story case keeps its status** when it is automated; only the `Automated in` comment is added. A test that fails on a case that passed by hand is reported as a disagreement: the assertion stays, the status stays, and the bug it offers is linked to the case.
  - **A Done case whose steps change needs a new run:** `test-cases` lists it apart and asks you to move it back to open.
  - `e2e` names the environment, with the production data warning, whenever it tells you to run cases by hand, and lists an area's open manual cases in its summary. Environments whose data the profile doesn't describe are asked about, not assumed. A case marked `Automate: no` is never automated, also when named.
  - **Area cases** (under a `Test area:` task) work as before: automated straight away, and moved to Done after one yes when their tests pass.
- **One app bug no longer switches off a whole case.** When a check fails because the app is wrong, `e2e` offers to split off that check into its own expected-fail test with the same case ID, so the case's other checks keep running. It names the criteria that lose their check before asking, marks nothing without a bug, and puts `test.fail()` right before the failing assertion, so a broken step before it still fails the run. Every mark is recorded on the case, and `pr` shows it in the PR body.
- `scripts/check.sh`: the lifecycle, the manual-run hand-off, the production data warning, which story cases are automated, the question for an open case, the unchanged status and the split-off check must stay.

## 0.17.0 (2026-12-01)

- **Fewer test cases, grouped by how they're run.** A case is now one run a tester does with one setup (role, starting state, test data, environment), and it checks every criterion that run shows. Before, cases came out at about one per acceptance criterion, all needing the same setup.
  - **When cases split:** a different role, a starting state the run can't reach by itself, a different environment (including the device or screen size), a different outcome (works or refused), or one part to automate and the rest not. A case stays at about 15 steps; a longer one is split by stage of the flow, and each part can be run without the others. For work with no screen (a plugin skill, a command line, an API), one case per test run setup.
  - **Many to one:** **Covers** lists every criterion a case checks, the title names the run (no two cases of a story or an area have the same title), and the story comment's table has a row for every criterion. What must be checked hasn't changed.
  - `test-cases` starts the proposed list with "<n> cases cover <m> criteria" and shows each case's setup.
  - `test-cases-init`: planned lines with the same setup and level share a case, and the area task lists every planned line under its case. Line format, wave size and gate stay the same. Because the counts are lines, the outline and the next wave now say "about <n>" cases: usually fewer, sometimes more, never a limit. The consistency pass merges cases that should have been one, keeps their records and the area task right, and marks the leftover `to delete`, so `e2e` and `test-cases` skip it. A case that only partly repeats another loses the repeated steps, never its other checks. Every hand-off lists the leftovers, and the gate says which open cases are waiting to be deleted.
  - Finishing a half-written area looks at what each existing case's steps check, so a line that needs a second role, outcome or environment gets its other case.
  - A step that looks wrong is left out with the steps that depend on it, never the rest of the run. A criterion or line left without a step is listed as not covered.
  - An area case changed for a story lists that story's criteria under **Also covers**, with the story's ID and title.
- Existing cases aren't merged or changed.
- `scripts/check.sh`: the definition of a case, the grouping and split rules, the 15 steps, the count, and the many-to-one mapping must stay; so must the rules for wrong-looking steps, finishing an area, merging, cases to delete, estimates and **Also covers**.

## 0.16.0 (2026-12-01)

- **Test cases have their own type.** `test-cases` and `test-cases-init` write cases as items of type **Test case**, titled with the behaviour only (no "Test:" in front), so they show up in type filters and in "Tests: 4/6 passed". "Test area:" tasks and "Test cases:" epics stay as they are.
  - **Found by type.** `test-cases` (existing and area cases), `test-cases-init` (the gate, the next wave, story cases), `e2e` (a story's or an area's cases, or one case) and `pr` find cases with `list_items` type `test_case`, never by title. Converted cases that still have "Test:" in their title count like any other.
  - **Type switched off:** `test-cases`, `test-cases-init` and `e2e` stop before writing anything and say that a workspace admin must switch on Test cases (project settings, Item types). They don't write tasks instead.
  - **Old "Test:" tasks** aren't cases. The skills don't count, reuse or automate them, mention them once and say how to convert them. Where some sit under area tasks, `test-cases-init` waits for your answer before it checks the gate, because it could otherwise open the next wave too early or write their cases again. `e2e` doesn't take one as input.
- **Update everyone's plugin:** an older version still writes "Test:" tasks. They are plain tasks until someone changes their Type to Test case.
- `scripts/check.sh`: the type rules, the stop when the type is off, finding by type and the old-task rules must stay, and no case may be named by a "Test:" title.

## 0.15.0 (2026-11-30)

- **Story points by default.** Where the project uses story points for the type, every story, task and bug Claude creates gets points with a one-line reason, with or without a skill running. Epics, parent tasks standing in for an epic, `Test:` cases and `Test area:` tasks get none. Existing tasks and bugs get points only when you ask; a project with the field off gets none.
  - **What they cover:** all the work up to the merged PR, including test cases and writing, running and fixing the e2e tests. The reason names the e2e work counted: cases to automate, roles, offline, realtime or several users, repeated runs, CI. First-time e2e setup, or the first real run of a new skill or tool, is at least 5; ordinary e2e work has no minimum and no multiplier. A reference size: first-time e2e setup with login for three roles, test data, CI and about 11 automated cases is a 5. "?" when the size can't be judged.
  - `story` shows the points in the draft and suggests a split at 13 or 21. A refined story's points stay unless its scope changed; then it shows old → new and saves only after a yes.
  - `epic`: each subagent estimates its story, and the hand-off lists the points, which you can change there. If an answer to an open question changes the size, "?" becomes the new number, and any other number is changed only after a yes.
  - `review`, `security-review` and `e2e` show points for the tasks and bugs they file.
- New Story points section in `skills/story/rules.md`; standard rule 10 for work without a skill.
- `scripts/check.sh`: the points section, its minimum of 5, its reference size and its coverage, rule 10, and the steps that set or show points must stay. The standard rules may be up to 5,000 characters (was 4,000).

## 0.14.0 (2026-11-30)

- New skill `epic` (`/plannerq:epic <idea or epic ID>`): plans a feature too big for one pull request. Claude can pick it by itself.
  - **One approval round.** It reads the code, then shows its questions, the epic summary, the stories (vertical slices in delivery order with dependencies and a rough size), the stories it keeps and what it leaves out in one message, with what approving creates. Above 10 stories it suggests two epics. Nothing is saved before you approve.
  - **Epic and stubs.** It creates the epic (or a parent task when epics are off) and one Backlog stub story per line, starting with the marker `` `epic: pending` ``, with the planned "blocks" links. On an existing epic it adds Decisions and Stories below the text (with the date if those headings exist), reads it back to check that no text was lost, and changes neither its status nor its stories.
  - **Writing.** One subagent per stub writes the full story and its acceptance criteria. Then it checks all of them together: coverage, overlap, terms, dependencies and the Definition of Ready. The hand-off lists each story as ready or not, and all open questions in one list you can answer on the spot.
  - A run that stopped can't be resumed yet: pending stubs are listed and the skill stops.
- `story` writes one story. Given an epic ID, or an idea that needs several stories, it says so and asks whether to continue with `epic`; `epic` does the same for an idea that fits one pull request. Neither starts the other without your yes.
- New shared rules `skills/story/rules.md`, read by both skills. The Definition of Ready now requires every "In scope" line to have an acceptance criterion, or a note why it needs none. New items stay in Backlog, refined ones keep their status, and items are named by ID and title.
- `pick` on an epic suggests `/plannerq:epic`.
- Standard rules: `epic` in the skill list.
- `scripts/check.sh`: `epic` must stay model-invocable and keep its approval rule, its existing-stories rule and its visible marker; `story` and `epic` must ask before handing over; the story rules stay in one file with the in-scope and Backlog rules.

## 0.13.0 (2026-11-29)

- `e2e-init`: test data, CI and the flaky test rule.
  - **Test data (new step 6, after login):** it finds how the project creates records (the app's API with the signed-in role's session first, then the test environment's database client, seed code only one record at a time, never a whole seed or reset script) and proposes `e2e/fixtures.ts` on its own, added only after a yes. Every name carries a per-run prefix (`e2e-<run id>-…`; the config sets `E2E_RUN_ID` once per run, CI from its run number), so parallel runs and reruns don't collide. After each test the fixture deletes only the IDs it recorded, never by name or prefix; a failed delete is noted on the test, and leftovers are listed, not swept. If people share the environment it says so, and tests touch only their own records and don't expect empty lists or exact counts. The helpers are checked after the smoke test with a temporary spec.
  - **CI (new step 10, asked separately):** on GitHub it proposes `.github/workflows/e2e.yml` (template `templates/e2e.yml`): runs on pull requests (forks skipped), caches dependencies and Chromium by Playwright version, takes every variable from repository secrets by name, runs `@smoke` (or `@regression` when quick) and uploads the HTML report and traces only on failure. For preview deployments the host reports to GitHub, it runs on `deployment_status` and uses the preview URL. It lists the secret names to add and never sets a secret or prints a value. With another CI it describes the same steps instead of writing a file.
  - **Flaky tests:** the conventions say retries happen only in CI, a test that passes only on a retry is flaky, and flaky tests are fixed or filed as bugs, never retried more.
  - `checklist.md` has new test data, flaky test and CI items, so check mode reports on them too.
- `scripts/check.sh`: `e2e-init` must keep its never-delete-what-it-didn't-create rule and test data step, the fixture template's delete-only-recorded-IDs rule, the never-set-secrets rule, the describe-only branch for other CIs, and the workflow template's pull request trigger, upload on failure and secrets-only variables.

## 0.12.0 (2026-11-29)

- New skill `e2e-init` (`/plannerq:e2e-init [item ID or notes]`): sets up Playwright end-to-end tests so `/plannerq:e2e` can automate test cases. Claude can pick it by itself. It asks before every file change, every package install and every write to PlannerQ.
  - **Environment gate first.** It lists the profile's environments and refuses production and anything that shares production data, including a local dev server on the production database and env files that fall back to production. With no safe environment it changes nothing and lists the options (local database, separate test project, preview deployments with a test database). The decision goes in a comment on the item you name, or in the summary. You agree production markers (the production host, the database's project ref), and the config refuses to run when it finds one.
  - **One proposal:** `playwright.config.*` (base URL from an environment variable, its own dev server on its own port that is never reused, retries in CI only, trace on first retry, HTML report), the test folder, `test:e2e` and `test:e2e:smoke` scripts, Chromium, and the `.gitignore` entries.
  - **Login:** a setup project signs in once per role and saves `playwright/.auth/<role>.json`, with recipes in `references/login.md` for Clerk (`@clerk/testing`), Supabase Auth, Auth.js / NextAuth and a plain form. Credentials come only from environment variables whose names you agree; a missing one is named and the run stops, never printing a value.
  - **Conventions** in `e2e/README.md` (or the docs/dev testing page), and **one `@smoke` test** it runs and fixes until it passes, reporting the result exactly.
  - **Profile and docs:** after showing the diff, the profile gets the e2e command, test folder, test environment and test account variable names (never values); the docs/dev testing page is added or updated if you agree.
  - **Check mode:** on a project that already has Playwright, it reports each item of `checklist.md` as present, missing or risky and fixes only the items you pick. Another e2e framework: it says so and stops.
- Standard rules: `e2e-init` in the skill list.
- `scripts/check.sh`: `e2e-init` must stay model-invocable and keep its environment gate, its stop-without-changes branch, its names-only rule, and the config template's production guard and never-reused dev server.

## 0.11.0 (2026-11-29)

- New skill `pr` (`/plannerq:pr [ID]`): opens the pull request as its own step, the last one of the delivery flow, so test cases, e2e tests and Claude's review land on the branch before anyone reviews the PR. Without an ID it takes the item from the branch name. It checks the branch first: uncommitted changes (it asks before anything else), no commits beyond the default branch (it stops), behind the default branch (it asks before updating), and an open PR already (it gives the link and offers to update its body instead). Then it runs the profile's unit test, typecheck and lint commands (one with no working command is skipped and named as skipped); a failure is shown exactly as it is and no PR opens unless you say so, and the body then names the failing check. It goes through each acceptance criterion (met, not met or can't tell, with the file or test), and writes the body: the closing line, what changed and why, the criteria table, checks, docs, the item's test cases with their status (Done = passed), the automated ones (`Automated in` comments) and the result of `/plannerq:review` if the item has its comment. It pushes and opens the PR with `gh pr create` only after your yes (the compare URL when `gh` is missing) and comments the PR link, checks and criteria table on the item. Runs only when you type it.
- `pick` and `fix` stop before the pull request: they commit and run the checks, comment what was done, and end by suggesting `/plannerq:pr <ID>`. `pick`'s acceptance criteria check moved to `pr`; `fix`'s comment no longer has a PR line.
- Standard rules: `pr` in the skill list; `pick`, `pr` and `manual-init` run only when typed, so asked in plain words to open a pull request, Claude tells you to type `/plannerq:pr <ID>`.
- `scripts/check.sh`: `pr` must stay typed-only, and `pick` and `fix` must not open pull requests (`gh pr create`) and must suggest `/plannerq:pr`.

## 0.10.0 (2026-11-28)

- Standard rules, new rule 9: Claude names every PlannerQ item by its ID and title together ("PLN-12 Export to CSV"), never by the ID alone, in replies, questions, plans, progress lines and summaries, and in descriptions and comments it writes to PlannerQ. If it only has the ID, it reads the item first. Many items go in a list or a table with an ID column and a title column. Branch names, commit messages and PR titles keep their formats (rule 2).

## 0.9.1 (2026-11-28)

- PR descriptions name their item with a closing word, which is how PlannerQ now links an item from a PR description. `fix` starts the PR body with `Fixes [PLN-31](…)` and `pick` with `Closes [PLN-12](…)`, so the item is linked and closes on merge even when the branch or title belongs to another item.
- Standard rules, rule 2: another item a PR also finishes goes in the description as `Fixes PLN-13`; other IDs in a description are only mentions; other items' IDs stay out of branch names and PR titles, where every ID links and moves its item.

## 0.9.0 (2026-11-20)

- `test-cases-init`: the next wave skips behaviour that story cases already test. When it refreshes the next wave's planned lines, it also reads the project's story `Test:` cases (any status: the gate still counts area cases only). In the next-wave message a line a story case tests is marked **covered by** that case and its story (ID and title) and gets no area case; a line a story case tests only in part is **narrowed** to what is missing, and the message says which case covers the rest. Other lines are planned as before. The marks are saved in the area task's plan when you approve; when the area is written, its **Covered elsewhere** section lists those lines with the story case, and each story case is linked `relates_to` the area task. Story cases are never moved or changed.

## 0.8.0 (2026-11-20)

- `test-cases` reuses area cases. In a project where `test-cases-init` wrote a `Test cases:` epic, it looks for area cases that already test the story's behaviour: in the areas whose screens the story touches, and by searching titles for each criterion's key words. In the list it shows, each criterion is marked **covered by** an area case (ID and title, no new case), **extends** an area case (the proposed extra steps, applied only if you agree; otherwise a new case covers the rest) or **new**. Several area cases that each cover part of a criterion are all listed, with a new case for what is missing. If the story changes behaviour an area case tests, it proposes updating that case, shown first, and says its automated test (`Automated in` comment) may need updating too. Changes to area cases keep their title and warn when someone has already ticked steps. Reused, extended and updated area cases are linked `relates_to` the story, and the story's mapping comment lists them next to the new cases. With no `Test cases:` epic it works as before. Area task descriptions are never changed.
- Test case rules: changing an existing case needs a yes with its steps before → after, keeps the title, warns about ticked steps and names its automated test.

## 0.7.0 (2026-11-20)

- `e2e` automates a test area. Besides a story or one `Test:` case, it takes a `Test area:` task from `test-cases-init` (its cases marked `Automate: yes`, with the area task read for context) or a `Test cases:` epic, where it lists the areas and asks which to automate. Each area gets one spec named after it (e.g. `e2e/board.spec.ts`); an existing spec gets the new tests added. Cases that already have an `Automated in` comment are skipped unless you ask to rewrite them. An area with no cases to automate, or still pending, is reported and nothing is written; any other kind of ID gets the list of inputs it accepts.
- `e2e` moves passing cases to Done. After the run it lists the cases whose tests passed and asks once; on yes, exactly those move to Done, for story and area cases alike. Cases whose tests failed, were flaky, or are marked `test.fail()`, `test.fixme()` or `test.skip()` stay open. This lets automated area cases count toward the `test-cases-init` wave gate; if you say no, the summary says the next wave stays blocked. Bugs it offers are linked `relates_to` the story or the area task.
- `test-cases-init`: the hand-off points to `/plannerq:e2e <area task or epic ID>`.

## 0.6.0 (2026-11-20)

- `test-cases-init` checks expected results in the local app. Before writing a wave (or finishing a half-written area) it asks once per run whether to check on screen at the profile's local dev URL or write from the code only. It never uses a staging or production URL and says why. It starts the dev server if it isn't running; if the server can't run, you choose to set it up now, continue from the code only, or stop. You sign in yourself in the browser; it never asks for a password or token. In the app it looks only: it opens screens, menus and dialogs and closes them with Cancel, Close or Escape, and never saves, creates, deletes, sends, drags or uploads. Where the browser shows network requests, it checks that none wrote data, and stops checking if one did. Labels on screen win over the code, and a behaviour difference becomes a question. Areas checked through one shared browser run one at a time. Each area case gets a **Checked:** line (`in the app` or `from the code`), and the hand-off lists per area which cases were checked where, the roles needed for screens it couldn't open, and the labels taken from the screen.
- Case template: a **Checked:** line for area cases (story cases leave it out).

## 0.5.0 (2026-11-20)

- `test-cases-init` writes the next wave. Run again on a project that already has a `Test cases:` epic, it first finishes any area a run left half-written (creating only the missing cases, none twice), then checks the gate: if any `Test:` case under the written areas isn't Done, it lists the open cases per area and writes nothing, unless you explicitly say "write it anyway" (the hand-off notes the override). Otherwise it shows the next wave's areas with their planned lines refreshed against the current code (new and dropped lines marked) and asks for a yes; you can move areas between waves or change the wave size first. Written areas and their cases are never changed. After the last wave it says coverage of the planned areas is complete; with nothing pending it says so and writes nothing. Two `Test cases:` epics: it asks which one to continue.

## 0.4.0 (2026-11-20)

- New skill `test-cases-init` (`/plannerq:test-cases-init [scope notes]`): complete test coverage for a project that has code but no stories, or for whole feature areas. It inventories what users can do from the code (and `docs/manual` when there is one), shows the questions and an outline in one message (areas in risk order, every planned case as one line with its level, the areas grouped into waves of about 30 manual cases), and after approval creates an epic `Test cases: <product>` (a parent task when epics are off) with one `Test area: <area>` task per area, all in Backlog. Subagents write the first wave's `Test:` cases; later areas keep their planned cases as lines, marked `test-cases-init: pending`, until the previous wave's cases are Done. Behaviour that looks wrong becomes a question, never an expected result. Claude can pick it by itself. Writing later waves comes in a later version; for now a second run lists the pending areas and stops.
- `test-cases`: the case rules moved to `skills/test-cases/rules.md`, which `test-cases-init` uses too. New cases are now saved in Backlog (they went to To do), and items are named by ID and title together. Without a story ID in a project with no stories, or given an area or the whole product, it hands over to `test-cases-init`.
- Case template: a **Covers** line for both a story's acceptance criterion and an area's planned line, and a **Source** line for area cases.

## 0.3.2 (2026-11-19)

- `fix`: new Docs step. When a fix changes what users see or do, it updates the affected `docs/manual` page (and `docs/dev` where relevant), or says no docs change was needed. The PR body, the bug comment and the summary now list docs changed.

## 0.3.1 (2026-11-19)

- `story`: new stories (and any epic it creates) are always saved in Backlog, ready or not; it used to save ready stories in To do. A refined story keeps its status.

## 0.3.0 (2026-11-18)

- New skill `manual-init` (`/plannerq:manual-init [scope notes]`): writes a complete user manual for a project that has none. It inventories the features from the code, proposes an outline for approval, writes the sections with subagents, checks pages in the local app when it runs (looking only, never saving), and offers an epic with a task per section for review and screenshots (a parent task with subtasks when epics are off). An interrupted run resumes from the pages still marked pending. Runs only when typed.
- `manual`: its page, wording and screenshot slot rules moved to `skills/manual/rules.md`, which `manual-init` uses too. Behaviour is unchanged; it now also uses the Key concepts page's terms, points to `manual-init` when there's no manual yet, and leaves pages that a `manual-init` run hasn't finished alone.

## 0.2.0 (2026-11-14)

- New skill `release-notes` (`/plannerq:release-notes <release>`): drafts notes from a release's items and merged pull requests, saves them to the release in PlannerQ and to `CHANGELOG.md`. Needs PlannerQ's releases (the `get_release` and `set_release_notes` tools).
- `fix`: a bug's "Fixed in" is now a release; set it only when the person names one.
- README: `get_release` added to the read-only tools that can run without asking.

## 0.1.2 (2026-11-13)

- README: install for a project with one command (it writes the committed settings); try it alone with one command (local scope).

## 0.1.1 (2026-11-13)

- README: explains why the server is listed as `plugin:plannerq:plannerq`.

## 0.1.0 (2026-11-13)

First version.

- Skills: `story`, `pick`, `fix`, `test-cases`, `e2e`, `unit-tests`, `dev-docs`, `manual`, `profile`, `review`, `security-review`.
- Standard rules added to every session by a SessionStart hook.
- PlannerQ MCP server at `https://app.plannerq.com/mcp` (OAuth login with your PlannerQ account).

---
name: feature-page
description: Drafts the website page for one feature of a PlannerQ project (headline and two alternatives, subheadline, 3 to 5 benefits, how it works in 3 steps, call to action, meta title and meta description) from its epic or story, or from a feature named in the project profile, in the project's voice and language, and saves it under docs/marketing after a yes. It never publishes anything. Use when asked for a feature page, a landing page or website copy for one feature in a PlannerQ project. For announcing a release or a shipped feature, use announce instead.
argument-hint: "[epic or story ID, or a feature name, e.g. PLN-4 or Global search]"
---

# PlannerQ: write the page for one feature

Feature: $ARGUMENTS

Writes the website page that explains one feature's value to users. It only drafts: putting the page on the site is the person's.

## Start

1. **Read `${CLAUDE_SKILL_DIR}/../../rules/marketing.md` and follow all of it**: its Start (project, connection, marketing profile), the language, voice and channels, what copy may say, the flow (show, revise, save after a yes, never publish) and where drafts are saved. This skill adds only what is special to feature pages. A feature page has no social posts, so the profile's **Channels** aren't used.
2. **Not tied to releases.** The page describes the feature as its items describe it, whatever release it is in. A story's or task's Release isn't checked; only `/plannerq:announce` has release rules.

## Which feature

Compare what was given with the project's item IDs:

- **Nothing given:** list the **Main features** of the project profile (`get_project_context`), each by its name in a few words, and **ask for an item ID or a feature name**. **Wait for the answer.** A profile with no Main features: ask for the ID of an epic or a story, or a feature's name.
- **An item ID or a link to an item:** go to **An item**.
- **Anything else is a feature name:** go to **A feature name**.

### An item

1. **Read it** (`get_item`). Not found: say so and **ask again** for an ID or a feature name. An item of another project than this repository's: say so and ask before going on, since the marketing profile and the folder are this project's.
2. **Only an epic or a story.** A bug or a test case has no feature page: say so and ask for the epic or story it belongs to (name its parent, if it has one). A task: the same, with two exceptions, as in `/plannerq:announce`:
   - **Stories off** (the item types in use that `get_project_context` lists have no story): **a task counts as a story**, since `/plannerq:story` and `/plannerq:epic` write tasks there.
   - **Epics off:** a task with a "Stories" section is the parent task `/plannerq:epic` makes there: treat it as the epic, and the stories and tasks under it as an epic's.
3. **An epic: read its stories and tasks** (`get_item` on each one directly under it; not its bugs and test cases). They say what the feature does; the epic's own text says it only where it has neither.
4. **Done or not.** See **Available or coming soon**.

### A feature name

1. **Look for it** in the profile's **Main features** and in the item titles (`list_items` with `text`, type `epic` and `story`, and `task` where stories or epics are off), compared without regard to case. Try the name's main words too (`search` for "Global search"), but never pick the closest one yourself.
2. **One epic or story matches** (alone, or together with the Main features line that describes the same feature): say which, by ID and title, and go on with it under **An item**.
3. **Several items match**, or items and a Main features line that may be different things: **list them** (ID, title, type and status; a Main features line by its name) **and ask which one**. **Wait for the answer.** A Main features line is an answer too: the page is then about that line.
4. **Only a Main features line matches:** the page is about the feature as that line describes it. It describes the product as it is, so the feature counts as available.
5. **Nothing matches:** say so, show the Main features, and **ask again** for another name or an item ID. Only if the person then describes the feature themselves, draft from what they say.

The **feature's name** for the file and for `source` (below) is the name as the profile's Main features line writes it, or as the person wrote it when they described the feature; never your rewording of it.

## Available or coming soon

- **A story or task that isn't Done:** say so, with its status, and **ask whether to write the page as available or as coming soon**. **Wait for the answer.**
- **An epic that isn't Done:** the same question, and list which of its stories and tasks are done and which are open (ID, title, status). The page covers the whole epic as planned; leave out the stories the person says won't ship.
- **A done epic with open stories or tasks:** name them, and leave them out of the page unless the person wants them in as coming soon. No done story or task under it: ask as for an epic that isn't Done.
- **Done** (or a Main features line): available, no question.

**Coming soon:** the headline or the subheadline says that it is coming soon, and nothing in the page says users can use it today. No date unless the item or the person gives one. The call to action fits a feature that isn't out yet (the profile's, where it still fits, such as signing up; otherwise ask, or write `[coming soon call to action: ask the team]`).

## What the page says

**Sources:** the item's user story, context and acceptance criteria, and those of the epic's stories and tasks; the profile's Main features line; the marketing profile; and what the person says. Comments and pull requests are left out: they hold how it was built, not what users gain. Items and the project profile are full of internals (tables, routes, components, environment names, item IDs): take facts from them, never wording.

**What the user gains.** Benefits come from what the sources say users gain: the "so that" of a user story, a context that says what problem it solves, a Main features line that says it. **Ask before drafting** when the sources don't say it: an item with only a title, criteria that list only what the screen does, or a Main features line that names only how it is built. Ask in one message what users gain with it and, if the sources don't say either, how they use it in a few steps. **Never guess the gains from the title.** Fewer than three gains in the sources and the answers: ask for more, never invent one to fill the list.

Then draft from `${CLAUDE_SKILL_DIR}/templates/feature-page.md`. Every `<…>` of the template and its comments are replaced or removed; the headings are in the draft's language.

- **Headline and two alternative headlines:** what the user gets, each from another angle (the gain, the problem it ends, who it is for). Short; no superlatives the profile doesn't use.
- **Subheadline:** one or two sentences on who it is for and what changes for them.
- **Benefits: 3 to 5**, each **what the user gains, not how it is built**: "Find any task in a second", not "A search index over all tables".
- **How it works: 3 short steps**, from the user's side (what they do and see), never the system's.
- **Call to action:** the profile's **Default call to action**, unless the person names another, with its link from the profile's **Links**. Neither in the profile: `[call to action: ask the team]`.
- **This feature only:** nothing about other features, also when the sources mention them.
- **A profile that names no voice** (the section is missing or still a placeholder): write plainly and friendly, without superlatives, and say so above the draft.

### Meta title and meta description

The **meta title is at most 60 characters** and the **meta description at most 155**, as search results show them. Both name the feature and what the user gains; the meta title may end with the product's name where it fits. No placeholder in either: a missing fact is reworded out.

**Measure them, never estimate.** Write each one's exact text to a temporary file outside the repository and count its characters (not bytes, in any locale):

```
perl -CSD -0777 -ne 's/\s+\z//; print length, "\n"' <file>
```

No `perl`: `LC_ALL=C.UTF-8 wc -m` on the text without its final newline (on macOS `LC_ALL=en_US.UTF-8`). Delete the files.

**Over the limit: rewrite it shorter** by dropping a word or a detail, then count again. Never cut it off mid-word, and never end it with "…" to make it fit. **Count again after every change**, also one the person asked for. Show both counts next to their headings in the chat; they aren't saved in the file.

## Show, revise and save

By the shared rules. In the message with the draft, in this order:

1. what the person should know first: written as coming soon (and that it mustn't go live before the feature is out), open stories or tasks left out, no voice in the profile;
2. the draft, under the template's headings, with the two counts;
3. the placeholders still open;
4. the path: `features/<slug>.md` in the marketing folder, the slug from the item's title or the feature's name. Front matter: `kind: feature`, with the item ID **as `get_item` returns it** as `source`, or the feature's name (see **A feature name**) when there is no item.

**Before showing, check the draft** against the sources: every statement comes from an item the page covers, the profile or the person; no item ID, file name or internal name in it; 3 to 5 benefits, each a gain and not a part of how it is built; 3 steps; the meta title and description were counted; a coming-soon page says so and promises nothing for today.

## Guardrails

- Never change an item, the project profile or the marketing profile.
- The skill adds no comment to the items.

## Finish

One short summary: the feature (the item's ID and title, or the feature's name), available or coming soon, the path or that nothing was saved, what was left out, and the open placeholders.

**Next step**, by `${CLAUDE_SKILL_DIR}/../../rules/next-step.md`, named and never started:

- **No marketing profile yet, or one that names no voice:** `/plannerq:marketing-profile`.
- **Otherwise** no command follows: the person fills in the placeholders and puts the page on the site.
- **Nothing drafted or nothing saved:** leave the line out, unless the first line applies.

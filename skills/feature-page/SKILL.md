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

   **One exception to its Start: a missing marketing profile.** Read the profile at the start, but **hold its question** (stop for `/plannerq:marketing-profile`, or continue for this run only) until the feature is settled: found, available or coming soon decided, and a security fix of **What the page says** answered. Ask it after every question that can end the run without a page (an unknown ID, a bug, a name nothing matches, a security fix) and **before drafting**; it may share one message with the question about what users gain. **For this run, ask only about audience and voice**, never where they post: the page doesn't use Channels. Nothing to write about: never ask it.
2. **One release question only.** The page describes the feature as its items describe it, whatever release it is in. The only check of a story's or task's Release is the one of **Available or coming soon**: a done one in a release that is still planned. Every other release rule is `/plannerq:announce`'s.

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

1. **An earlier page by this name first.** Before searching anything else, look in the `features/` subfolder of the marketing folder (see the shared rules) for a file with `kind: feature` whose `source`, read as **Updating a file** of the shared rules says, is the name, compared without regard to case: a page first written by this name, often from the person's own description. **One found:** say so and **offer to update it** from that file's text and what the person adds or changes; the file's `source` stays the feature's name, as it is written there. The file's body counts as what the person described before; a number, price, customer or quote in it that no item or profile backs is asked about, never carried over unchecked. The person says it is another feature: go on with step 2. **None:** go on with step 2.
2. **Look for the whole name** in the profile's **Main features** and in the item titles, compared without regard to case: `list_items` with `text` set to the whole name, type `epic` and `story`, and `task` where stories or epics are off, with `limit` 100, paging with `offset` until fewer than 100 items come back; only then decide whether one, several or nothing matches. **Which tasks count**, as **An item** says: with stories off, every task; with only epics off, only a parent task with a "Stories" section (read it with `get_item`). Drop the other tasks before deciding: they are no match. A match holds the whole name; **never search for its single words**, and never pick the closest one yourself.
3. **One item matches** (an epic, a story, or a task that counts by step 2; alone, or together with the Main features line that describes the same feature): say which, by ID and title, and go on with it under **An item**.
4. **Several items match**, or items and a Main features line that may be different things: **list them** (ID, title, type and status; a Main features line by its name) **and ask which one**. **Wait for the answer.** A Main features line is an answer too: the page is then about that line.
5. **Only a Main features line matches:** the page is about the feature as that line describes it. It describes the product as it is, so the feature counts as available.
6. **Nothing matches:** say so, show the Main features (if the profile has any), and **ask again** for another name or an item ID. Only if the person then describes the feature themselves, draft from what they say.

The **feature's name** for the file and for `source` (below) is the name as the profile's Main features line writes it, or as the person wrote it when they described the feature; never your rewording of it.

## Available or coming soon

- **A story or task that isn't Done:** say so, with its status, and **ask whether to write the page as available or as coming soon**. **Wait for the answer.**
- **An epic that isn't Done:** the same question, and list which of its stories and tasks are done and which are open (ID, title, status).
  - **Available:** the page covers **only its done stories and tasks**, as for a done epic below: name the open ones as left out, and put them in only if the person wants them as coming soon. None of them done: an available page would have nothing to cover; say so and offer coming soon instead.
  - **Coming soon:** the page covers the whole epic as planned; leave out the stories and tasks the person says won't ship.
- **A done epic with open stories or tasks:** name them, and leave them out of the page unless the person wants them in as coming soon. No done story or task under it: ask as for an epic that isn't Done.
- **A done story or task in a release that is still planned** (its Release, as `get_item` shows it; the release's state from the releases `get_project_context` lists, or `get_release` with its name when it isn't among them): Done doesn't mean users have it yet. Say so, with the release's name, and **ask whether to write it as available or as coming soon**; **wait for the answer**. For an epic, the same for each of the done stories and tasks under it that are in such a release: name them with their release and ask whether they go on the page as available, as coming soon, or not at all. An epic has no release of its own to check; **the parent task that stands for one where epics are off has**: check its own Release as a story's, and ask the same question when it is done in a release that is still planned. No other release rule applies.
- **Done**, in no release or in one that is out (or a Main features line): available, no question.

**Coming soon:** the headline or the subheadline says that it is coming soon, and nothing in the page says users can use it today. No date unless the item or the person gives one. The call to action fits a feature that isn't out yet (the profile's, where it still fits, such as signing up; otherwise ask, or write `[coming soon call to action: ask the team]`).

## What the page says

**Sources:** the item's user story, context and acceptance criteria, and those of the epic's stories and tasks; the profile's Main features line; the marketing profile; and what the person says. Comments and pull requests are left out: they hold how it was built, not what users gain. Items and the project profile are full of internals (tables, routes, components, environment names, item IDs): take facts from them, never wording.

**What the user gains.** Benefits come from what the sources say users gain: the "so that" of a user story, a context that says what problem it solves, a Main features line that says it. **Ask before drafting** when the sources don't say it: an item with only a title, criteria that list only what the screen does, or a Main features line that names only how it is built. Ask in one message what users gain with it and, if the sources don't say either, how they use it in a few steps. **Never guess the gains from the title.** Fewer than three gains in the sources and the answers: ask for more, never invent one to fill the list.

**A fix for a security problem** stays out of the page: name the story or task to the person and **ask whether and how to mention it**. What was vulnerable or how to exploit it never goes into copy, whatever the answer. A story or task counts as one when it stops people from seeing or doing what they never should have been able to, also when it is a story or is not labelled security. **When the page would be about nothing else** (the item is such a fix, or every story and task the page covers is one), ask this first and **wait for the answer before drafting anything**; on a no, stop without drafting.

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

1. what the person should know first: written as coming soon (and that it mustn't go live before the feature is out), open stories or tasks left out, done ones whose release isn't out yet, a security fix left out or asked about, no voice in the profile;
2. the draft, under the template's headings, with the two counts;
3. the placeholders still open;
4. the path: `features/<slug>.md` in the marketing folder, the slug from the item's title or the feature's name. Front matter: `kind: feature`, with the item ID **as `get_item` returns it** as `source`, or the feature's name (see **A feature name**) when there is no item.

**A page about an item that was first written by name.** When the page is about an item and no file in `features/` has its ID as `source`, also look there for a `kind: feature` file whose `source` is a name, not an item ID, and is the item's title or the name of the Main features line that describes the same feature (read as **Updating a file** says, compared without regard to case). **One found:** show its path and `source` and **ask whether it is the same feature**. Yes: that file is updated as **Updating a file** says, with the item ID as its new `source`, never a second file beside it. No: a new file, as above.

**Before showing, check the draft** against the sources: every statement comes from an item the page covers, the profile or the person; no item ID, file name or internal name in it; nothing tells what was vulnerable; an available page covers only done work in no release or one that is out, unless the person said otherwise; 3 to 5 benefits, each a gain and not a part of how it is built; 3 steps; the meta title and description were counted; a coming-soon page says so and promises nothing for today.

## Guardrails

- Never change an item, the project profile or the marketing profile.
- The skill adds no comment to the items.

## Finish

One short summary: the feature (the item's ID and title, or the feature's name), available or coming soon, the path or that nothing was saved, what was left out, and the open placeholders.

**Next step**, by `${CLAUDE_SKILL_DIR}/../../rules/next-step.md`, named and never started:

- **No marketing profile yet, or one that names no voice:** `/plannerq:marketing-profile`.
- **Otherwise** no command follows: the person fills in the placeholders and puts the page on the site.
- **Nothing drafted or nothing saved:** leave the line out, unless the first line applies.

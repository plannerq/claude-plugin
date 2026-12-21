---
name: campaign-page
description: Drafts the landing page of one marketing campaign of a PlannerQ project (headline and two alternatives, subheadline, the offer and its terms, 3 to 5 benefits for the campaign's audience, a social proof slot, a short FAQ on the offer, one call to action, meta title and meta description) and one social post per channel that leads to it, from a campaign the person describes and the project's marketing profile, and saves it under docs/marketing after a yes. It asks once for what the brief lacks, never invents offers, deadlines or quotes, and never publishes anything. Use when asked for a campaign page, a landing page for a campaign, a promotion, a sale, a webinar or an offer in a PlannerQ project. For the page of one feature, use feature-page; for the home page and other standing pages, use site-pages; for announcing a release or a shipped feature, use announce.
argument-hint: "[describe the campaign, or name one drafted before]"
---

# PlannerQ: write a campaign's landing page

Campaign: $ARGUMENTS

Writes the copy of a page that speaks to **one audience, with one offer and one call to action**, and the posts that lead to it. It only drafts text: layout, putting the page online and posting are the person's.

## Start

1. **Read `${CLAUDE_SKILL_DIR}/../../rules/marketing.md` and follow all of it**: its Start (project, connection, marketing profile), the language, voice and channels, what copy may say, the meta title and description, the flow (show, revise, save after a yes, never publish) and where drafts are saved. This skill adds only what is special to campaigns.

   **One exception to its Start: a missing marketing profile.** Read the profile at the start, but **hold its question** (stop for `/plannerq:marketing-profile`, or continue for this run only) until the person has described the campaign. It goes in the one message of **What the brief lacks**. **For this run, ask only about voice and channels**: the audience is the campaign's, and part of the brief.
2. **Not tied to releases.** No release is read and no release rule applies.

## The campaign

- **Nothing given: ask the person to describe the campaign** in their own words, and say what helps: the goal, the audience, the offer, the start and end dates, where visitors come from and the one thing they should do. Name the campaigns already in the `campaigns/` subfolder of the marketing folder, if any: one of them is an answer too. **Wait for the answer**, and draft nothing before it.
- **A campaign drafted before** has a file, and its front matter holds the brief. It is this case when what the person gives **is, starts with or clearly names** the `source` of a file with `kind: campaign`, compared without regard to case. **The rest is the change.** `Spring sale: we extend it to 15 April 2027` is the campaign `Spring sale` with a new end date, not a new description. Look for this before anything else, also in an answer to the question above.
  - **Several files fit, or one only nearly** (`Black Friday` given and `Black Friday 2026` saved, a name that goes on with another year or word, a full new description that begins with a saved name): show the `source` of each and **ask which one it is, or whether it is a new campaign**. A name given in full, as one file has it, is that file.
  - **Found:** show the saved brief, take from the person what changes, and go on with the two together; what the file answers isn't asked again, but a placeholder in it is still missing. Nothing said about what changes: ask. The file keeps its `source`. The checks of **Check the brief** run on the old parts too, since an end date or an event may have passed since.
- **A description:** take from it every part of the brief it gives, also when it is said in passing.

**The campaign's name** ties a rerun to its file. Use the name the person gives. They give none: make a short one from the description, with the year when it is something that comes back (`Black Friday 2026`), and show it with the draft as your suggestion. Never ask for the name alone.

## The brief

| Part | What it is | Front matter |
|---|---|---|
| Goal | what the campaign should bring: sign-ups, trials, webinar seats, upgrades | `goal` |
| Audience | whom this campaign is for | `audience` |
| Offer | the discount, free period, bonus or event, with its terms; "no offer" is an answer | `offer` |
| Dates | start and end; "no end date" is an answer | `starts`, `ends` |
| Traffic | where visitors come from: channels, ads, a newsletter | `channels` |
| Call to action | the **one** thing a visitor should do | `call_to_action` |

### Check the brief

Before drafting, with what is known so far:

- **The end date or a date in the offer is in the past**: the day of a webinar or another event (its last day when it runs for several), the last day to use a code; also in a campaign with no end date. Compare each with today's date, `date +%F`; today itself isn't past. **Warn and ask** what is right: another date, no end date, or not writing the page. Never correct the date yourself. A page for a campaign or an event that is over is drafted only when the person says they want it all the same. A start date in the past is fine: the campaign is running. So is a date that only says who the offer is for ("customers since 2024").
- **A date that isn't clear** (no year, "end of March"): take the next such day from today and name the full date above the draft. **When the date without a year has just passed this year**, it may be a mistake and not next year's: ask. This goes for a date in the offer too.
- **The dates don't fit together:** the start is after the end, or the event or the last day to use a code is before the start or before the end, so the page would go on inviting people to something that is over. Ask which is right. An event after the end is fine: sign-up often closes before it.
- **The offer contradicts the pricing** in the marketing profile: another price, currency, billing period, plan name, trial length, or a discount whose result doesn't add up. **Quote both and ask which is right.** Prices may stand anywhere in the profile (key messages, positioning, call to action). Compare with the saved Pricing page too, if there is one: the file in the marketing folder's `site/` with `kind: site` and `source` `pricing`, **whatever the file is called** (it can be `pricing-2.md`, beside an older `pricing.md` written by hand); only when there is none, `site/pricing.md`. A discount on a known price is no contradiction. The profile is the wrong one: use the person's answer and say that `/plannerq:marketing-profile` updates the profile; never change it here.
- **The offer or the wording breaks the profile's Words and claims to avoid:** say which line, and ask.
- **More than one call to action** ("sign up or book a demo"): ask which one. The page has one.

**These questions are answered before anything is drafted.**

**Check the answers too.** Run these checks again on every reply, also on the answers to **What the brief lacks** and on a change asked for after the draft was shown: a date or a price may be given there for the first time. When they turn something up, **ask about that in one follow-up message before drafting**, and only about that.

### What the brief lacks

**Ask once, in one message, only for the parts that are missing** (a second message is only for what **Check the answers too** turns up), together with the questions of **Check the brief** and the missing-profile question of **Start**. Don't ask again for what the person said, and don't ask to confirm it. Offer an answer where the profile has one: its **Default call to action**, its **Audience**. In the same message:

- **only when it is sent anyway:** the terms of the offer nobody gave, **at most three, the ones a visitor needs most** (who can use it, how to get it, what happens when it ends; for an event, the time and how to join), each in one short question. The rest become placeholders;
- **what this audience gains**, when the sources of **What the page says** give fewer than three benefits for it.

**A complete brief: ask nothing and draft.** Missing terms become placeholders. **Three exceptions**, all that apply asked in one message, with nothing else, and wait for the reply: **Check the brief turned something up** (a date in the past, a price that contradicts the profile, a second call to action: any of its questions), **fewer than three benefits** are known for this audience (ask what it gains), and there is **no marketing profile yet** (the question held in **Start**).

**Left unanswered:** don't ask again. Say above the draft what you took instead, and list the placeholders with the others:

- **Audience:** the profile's. The profile gives none (no profile, no such section, or only a placeholder in it): write to whoever the offer is for, as "you", and name no group. In the front matter `"[audience: ask the team]"`.
- **Call to action:** the profile's default. The profile gives none: `[call to action: ask the team]`, on the page and in the front matter. Never make one up from the goal.
- **Offer and end date:** taken as none.
- **Start date:** not on the page or in the posts, and never taken as today. In the front matter `"[start date: ask the team]"` under `starts`, and above the draft say that the page must not go online before that date is settled.
- **Goal and traffic source:** they change nothing in the copy. In the front matter `"[goal: ask the team]"`, `"[channels: ask the team]"`.
- **Benefits:** placeholders, see **What the page says**.

## What the page says

**Sources:** the campaign from the person; the product from the marketing profile and the project profile's **Summary** and **Main features** (nothing else of it). Take the facts of the Main features, never the wording: it is written for developers. Pages already saved in the marketing folder show how the product words things; a price, number, name or quote in them that no profile backs is asked about or left out. **On a rerun the text of the campaign's own file counts as what the person gave before**, not only its front matter: terms, codes, prices, names and quotes in it stay without asking. Confirm only what the change affects (a new discount: the price worked out from it), and what **Check the brief** finds. No items, pull requests, commits or design documents.

**`get_project_context` also returns the team's names and email addresses, and the environments with their addresses. Never take one of them from there into the page or a post**, not in a placeholder either, and don't offer them as suggestions. **The same value given by the person or the marketing profile is used**, also when it is a member's or an environment's: the host of a webinar, the profile's contact email, a sign-up link to the live app. A staging or test address stays out all the same.

**An audience the profile doesn't name:** write for the campaign's audience, in the profile's voice, and say so above the draft. Don't claim that such people already use the product.

Draft from `${CLAUDE_SKILL_DIR}/templates/campaign-page.md`. Every `<…>` of the template and its comments are replaced or removed; the headings are in the draft's language. Everything on the page serves the one offer and the one call to action: no list of all features, no second offer, no link to other pages beside it.

- **Headline, two alternative headlines and a subheadline.** The headline names what the audience gets, from the offer or the main gain. The alternatives take another angle, not the same words in another order.
- **The offer:** what the visitor gets, its terms, and the call to action. **Only terms the person or the profile gave**; one a visitor needs and nobody gave is a placeholder (`[who can use the offer: ask the team]`). **No offer:** the section says what the visitor gets by following the call to action, without a discount or a bonus, and what is always there isn't called an offer: give this heading and the one of the questions other words ("What you get", "Questions").
- **Benefits: 3 to 5**, each what **this campaign's audience** gains, not how it is built. Not the general benefits of the home page with another title. **Fewer than three are known and nobody said more:** fill up to three with `[benefit: ask the team]`, each a point of its own with nothing after it. Never invent one, and don't split one gain into two.
- **Social proof is an empty slot, `[testimonial: add a real one]`**, unless the marketing profile or the person gave a real quote and who said it. **Never write a sample quote, a customer's name, a logo row, a rating or a number of users**, not even marked as an example.
- **Questions about the offer: 3 to 5**, on its terms: who can use it, how, until when, what it costs after, what happens to what they have now. **Answers come from the brief or the profile.** Pick questions these answer; when they answer fewer than three, fill up to three, each answered by `[answer: ask the team]`. No offer: questions about what happens after the call to action.
- **Call to action: one**, the brief's, in the same words under the offer and at the end of the page, with its link from the profile's **Links** or the person; neither has it: `[sign-up link: ask the team]`, with the name of what is linked. **The posts don't repeat it**: they lead to this page, see **The posts**.
- **Meta title and meta description:** by the shared rules, counted with their command.

**Time and scarcity: only what is true.**

- **No end date: no urgency anywhere**, not on the page, in the meta texts or in the posts: no "only today", "ending soon", "limited time", "last chance", "hurry", "don't miss out" or "while it lasts", in any language, and no line saying that the offer may end.
- **An end date:** write the date itself (`until 31 March 2026`), where the terms are and at most once more on the page. No words that go stale or press ("ends this week", "last days", "hurry").
- **A limited number** (seats, codes) only when the person gave it. Never a countdown or "only a few left".

**Not legal terms.** The questions explain the offer in plain words. Binding terms and conditions, such as the rules of a prize draw, need a lawyer: say so, write none, and leave `[link to the terms: ask the team]` when the offer has them.

**Claims:** nothing about security, certificates or compliance, and nothing about other products' prices or faults, unless the marketing profile or the person states it.

**A profile that names no voice** (the section is missing or still a placeholder): write plainly and friendly, without superlatives, and say so above the draft.

### The posts

**One post per channel in the marketing profile** (or the default, by the shared rules), in the same file as the page. **Read `${CLAUDE_SKILL_DIR}/../../rules/social-posts.md` before the first post and follow all of it**: the form each network takes, and counting the X post.

**On a rerun, also one for every channel that has a post in the campaign's file**, unless the person drops it: a post asked for on an earlier run may be for a channel the profile doesn't list. It gets the change like the others. Name these channels above the draft.

- **Every post links to the campaign's page**: `[campaign page link: ask the team]`, or the address when the person gives it; never the product's home or sign-up page instead, and not beside it either. What a post asks for is to visit that page, in the form `rules/social-posts.md` gives the network: on Reddit a plain link and no sales line. No UTM or other tracking parameters.
- Each says what is on offer and for whom, by the rules for time and scarcity above.
- **The channels are the profile's, not the brief's traffic sources.** A traffic source that isn't in the profile, and has no post in the campaign's file, gets none: name it to the person, who can ask for one. **Text for paid ads isn't written here**: say so when the traffic comes from ads.
- A channel that is a newsletter or a blog gets a short paragraph with the link.

## Show, revise and save

By the shared rules. In the message with the draft, in this order:

1. what the person should know first: the name when you made it, dates you completed, parts you took as none or from the profile, an audience the profile doesn't name, no voice in the profile, traffic sources without a post, channels kept from the campaign's file that the profile doesn't list, a start date still to come or not known;
2. the page and the posts, under the template's headings, with the counts of the meta texts and of the X post;
3. the placeholders still open, every one;
4. the path: `campaigns/<slug>.md` in the marketing folder, the slug from the campaign's name. Front matter: `kind: campaign`, with the campaign's name as `source`, **and the brief** in the seven keys the shared rules list for campaigns.

**The brief in the front matter is the one the draft was written from**, in the person's words, shortened to one line each, with full dates (`2026-03-31`). It changes with every change the person asks for. It is a note for the team and not copy, but the file is in the repository: budgets, targets in numbers, names and addresses of people stay out of it.

**A file named `<slug>.md` without the front matter `kind` and `source`** was written by hand: say so, show the diff as for any existing file, and ask whether to replace it. No: save beside it with a suffix (`-2`).

**Before showing, check the draft:** every statement comes from the brief, a profile, the person or, on a rerun, the campaign's own file; no team member's name or email and no environment address that neither the person nor the marketing profile gave (now or, on a rerun, in the file); the offer, price and dates are the same on the page, in the questions, the meta texts, the posts and the front matter; no urgency without an end date; no invented quote, number or term; one call to action on the page; 3 to 5 benefits and 3 to 5 questions, placeholders counted; one post per channel, on a rerun also for those with a post in the file, each with the link to the campaign's page and none to the sign-up page; every part of the template is there; the meta texts and the X post were counted.

## Guardrails

- Never change the marketing profile, the project profile or an item, and never create items or a plan for the campaign in PlannerQ.
- Never put the copy into the site's code, also when the site is in this repository.

## Finish

One short summary: the campaign, the path or that nothing was saved, the channels with a post (and whether that was the default), the placeholders still open, "don't publish before <start date>" when it is still to come (not known: before it is settled), and with an end date or an event, that the page and the posts are out of date after it.

**Next step**, by `${CLAUDE_SKILL_DIR}/../../rules/next-step.md`, named and never started:

- **No marketing profile yet, one that names no voice, or one with a price the person called wrong:** `/plannerq:marketing-profile`.
- **Otherwise** no command follows: the person fills in the placeholders, puts the page online and publishes the posts.
- **Nothing drafted or nothing saved:** leave the line out, unless the first line applies.

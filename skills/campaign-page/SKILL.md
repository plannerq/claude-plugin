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
- **A campaign drafted before** (what the person gives is the `source` of a file with `kind: campaign`, compared without regard to case; the file keeps its `source`): its front matter holds the brief. Show that brief, take from the person what changes, and go on with the two together; what the front matter answers isn't asked again. Nothing said about what changes: ask. The checks of **Check the brief** run on the old parts too, since an end date may have passed since.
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

- **The end date is in the past** (compare it with today's date, `date +%F`; today itself isn't past): **warn and ask** what is right: another end date, no end date, or not writing the page. Never correct the date yourself. A page for a campaign that is over is drafted only when the person says they want it all the same.
- **A date that isn't clear** (no year, "end of March"): take the next such day from today and name the full date above the draft. **When the date without a year has just passed this year**, it may be a mistake and not next year's: ask. The start is after the end: ask which is right.
- **The offer contradicts the pricing** in the marketing profile: another price, currency, billing period, plan name, trial length, or a discount whose result doesn't add up. **Quote both and ask which is right.** Prices may stand anywhere in the profile (key messages, positioning, call to action). Compare with the saved Pricing page too, if there is one (`site/pricing.md` in the marketing folder). A discount on a known price is no contradiction. The profile is the wrong one: use the person's answer and say that `/plannerq:marketing-profile` updates the profile; never change it here.
- **The offer or the wording breaks the profile's Words and claims to avoid:** say which line, and ask.
- **More than one call to action** ("sign up or book a demo"): ask which one. The page has one.

**These questions are answered before anything is drafted.**

### What the brief lacks

**Ask once, in one message, only for the parts that are missing**, together with the questions of **Check the brief** and the missing-profile question of **Start**. Don't ask again for what the person said, and don't ask to confirm it. Offer an answer where the profile has one: its **Default call to action**, its **Audience**. In the same message, and only when it is sent anyway:

- the terms of the offer nobody gave, **at most three, the ones a visitor needs most** (who can use it, how to get it, what happens when it ends; for an event, the time and how to join), each in one short question. The rest become placeholders;
- what this audience gains, when the sources of **What the page says** give fewer than three benefits for it. **This one is asked also when the brief is complete.**

**A complete brief: ask nothing and draft.** Missing terms become placeholders.

**Left unanswered:** don't ask again. The audience is then the profile's, the call to action the profile's default; no offer and no end date are taken as none. Say above the draft what you took. An unanswered goal or traffic source changes nothing in the copy: in the front matter it is `"[goal: ask the team]"`, `"[channels: ask the team]"`, listed with the other placeholders.

## What the page says

**Sources:** the campaign from the person; the product from the marketing profile and the project profile's **Summary** and **Main features** (nothing else of it). Take the facts of the Main features, never the wording: it is written for developers. Pages already saved in the marketing folder show how the product words things; a price, number, name or quote in them that no profile backs is asked about or left out. No items, pull requests, commits or design documents.

**`get_project_context` also returns the team's names and email addresses, and the environments with their addresses. None of them ever goes into the page or a post.**

**An audience the profile doesn't name:** write for the campaign's audience, in the profile's voice, and say so above the draft. Don't claim that such people already use the product.

Draft from `${CLAUDE_SKILL_DIR}/templates/campaign-page.md`. Every `<…>` of the template and its comments are replaced or removed; the headings are in the draft's language. Everything on the page serves the one offer and the one call to action: no list of all features, no second offer, no link to other pages beside it.

- **Headline, two alternative headlines and a subheadline.** The headline names what the audience gets, from the offer or the main gain. The alternatives take another angle, not the same words in another order.
- **The offer:** what the visitor gets, its terms, and the call to action. **Only terms the person or the profile gave**; one a visitor needs and nobody gave is a placeholder (`[who can use the offer: ask the team]`). **No offer:** the section says what the visitor gets by following the call to action, without a discount or a bonus, and what is always there isn't called an offer: give this heading and the one of the questions other words ("What you get", "Questions").
- **Benefits: 3 to 5**, each what **this campaign's audience** gains, not how it is built. Not the general benefits of the home page with another title.
- **Social proof is an empty slot, `[testimonial: add a real one]`**, unless the marketing profile or the person gave a real quote and who said it. **Never write a sample quote, a customer's name, a logo row, a rating or a number of users**, not even marked as an example.
- **Questions about the offer: 3 to 5**, on its terms: who can use it, how, until when, what it costs after, what happens to what they have now. **Answers come from the brief or the profile.** Pick questions these answer; when they answer fewer than three, fill up to three, each answered by `[answer: ask the team]`. No offer: questions about what happens after the call to action.
- **Call to action: one**, the brief's, in the same words under the offer, at the end of the page and in the posts, with its link from the profile's **Links** or the person; neither has it: `[sign-up link: ask the team]`, with the name of what is linked.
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

- **Every post links to the campaign's page**: `[campaign page link: ask the team]`, or the address when the person gives it; never the product's home or sign-up page instead. No UTM or other tracking parameters.
- Each says what is on offer and for whom, by the rules for time and scarcity above.
- **The channels are the profile's, not the brief's traffic sources.** A traffic source that isn't in the profile gets no post: name it to the person, who can ask for one. **Text for paid ads isn't written here**: say so when the traffic comes from ads.
- A channel that is a newsletter or a blog gets a short paragraph with the link.

## Show, revise and save

By the shared rules. In the message with the draft, in this order:

1. what the person should know first: the name when you made it, dates you completed, parts you took as none or from the profile, an audience the profile doesn't name, no voice in the profile, traffic sources without a post, a start date still to come;
2. the page and the posts, under the template's headings, with the counts of the meta texts and of the X post;
3. the placeholders still open, every one;
4. the path: `campaigns/<slug>.md` in the marketing folder, the slug from the campaign's name. Front matter: `kind: campaign`, with the campaign's name as `source`, **and the brief** in the seven keys the shared rules list for campaigns.

**The brief in the front matter is the one the draft was written from**, in the person's words, shortened to one line each, with full dates (`2026-03-31`). It changes with every change the person asks for. It is a note for the team and not copy, but the file is in the repository: budgets, targets in numbers, names and addresses of people stay out of it.

**A file named `<slug>.md` without the front matter `kind` and `source`** was written by hand: say so, show the diff as for any existing file, and ask whether to replace it. No: save beside it with a suffix (`-2`).

**Before showing, check the draft:** every statement comes from the brief, a profile or the person; the offer, price and dates are the same on the page, in the questions, the meta texts, the posts and the front matter; no urgency without an end date; no invented quote, number or term; one call to action; 3 to 5 benefits and 3 to 5 questions; one post per channel, each with the link; every part of the template is there; the meta texts and the X post were counted.

## Guardrails

- Never change the marketing profile, the project profile or an item, and never create items or a plan for the campaign in PlannerQ.
- Never put the copy into the site's code, also when the site is in this repository.

## Finish

One short summary: the campaign, the path or that nothing was saved, the channels with a post (and whether that was the default), the placeholders still open, "don't publish before <start date>" when it is still to come, and with an end date, that the page and the posts are out of date after it.

**Next step**, by `${CLAUDE_SKILL_DIR}/../../rules/next-step.md`, named and never started:

- **No marketing profile yet, one that names no voice, or one with a price the person called wrong:** `/plannerq:marketing-profile`.
- **Otherwise** no command follows: the person fills in the placeholders, puts the page online and publishes the posts.
- **Nothing drafted or nothing saved:** leave the line out, unless the first line applies.

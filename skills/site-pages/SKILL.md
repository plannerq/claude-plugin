---
name: site-pages
description: Drafts the standard pages of a PlannerQ project's website (Home, Features, Pricing, About, Contact, FAQ, or another page asked for, such as Integrations) from the marketing profile and the project profile, each with its own structure, a call to action, a meta title and a meta description, in the project's voice and language, and saves them under docs/marketing after a yes. It never invents prices, contact details, people or quotes, and never publishes anything. Use when asked for website copy, a home page, a pricing, about, contact or FAQ page, or the pages of a site in a PlannerQ project. For the page of one feature, use feature-page; for announcing a release or a shipped feature, use announce. Not for legal pages (privacy policy, terms).
argument-hint: "[page …, e.g. home pricing faq, or another page such as Integrations]"
---

# PlannerQ: write the website's pages

Pages: $ARGUMENTS

Writes the copy of the standing pages of the product's website. It only drafts text: layout, design, HTML and putting the copy on the site are the person's.

## Start

1. **Read `${CLAUDE_SKILL_DIR}/../../rules/marketing.md` and follow all of it**: its Start (project, connection, marketing profile), the language, voice and channels, what copy may say, the meta title and description, the flow (show, revise, save after a yes, never publish) and where drafts are saved. This skill adds only what is special to website pages. They have no social posts, so the profile's **Channels** aren't used.

   **One exception to its Start: a missing marketing profile.** Read the profile at the start, but **hold its question** (stop for `/plannerq:marketing-profile`, or continue for this run only) until it is settled which pages to write. It goes in the one message of **Missing facts**. **For this run, ask only about audience and voice** in its place, never where they post; the other facts the pages need, such as the call to action and what makes the product different, are asked by the table there. No page to write (only legal pages asked for): never ask it.
2. **Not tied to releases.** No release is read and no release rule applies.

## Which pages

The six standard pages and their names in files: Home `home`, Features `features`, Pricing `pricing`, About `about`, Contact `contact`, FAQ `faq`.

- **Nothing given:** list the six, **mark which already exist** (with the path and the date in `updated`) and which may exist under another name (next point), name any other page in the `site/` subfolder of the marketing folder, and **ask which to write**. Say that another page, such as Integrations, can be asked for too. **Wait for the answer.**
- **A page exists** when `site/` has a file with `kind: site` and the page's name as `source`, whatever the file is called. **Only when there is none**, a file named `<page>.md` **without the front matter `kind` and `source`** counts, as written by hand. **One with another `source` is that other page, whatever its name**: a `team.md` with the source `about` is About, never Team; Team is then a new page, saved with a suffix (`team-2.md`), as **Updating a file** of the shared rules says. With both (a hand-written `home.md` and `home-2.md` with the source `home`), the page is the one with the front matter: list that one, and name the other as a page written by hand.
  - **The marketing folder is off:** `site/` is still looked for, in `docs/marketing/site/`, for the list and for every page asked for. Only saving there needs the extra yes of the shared rules.
  - **No such file for one of the six: compare the page with the other files in `site/` before calling it missing**, also the ones written by hand, by their names, headings and text: `about-us.md`, `kapcsolat.md` or `landing.md` may be About, Contact or Home. A file that is already another of the six by the rule above is no candidate. When one or more may be the page, show their paths and **ask whether one of them is that page**: for all pages asked for in one message, before **Missing facts**; with nothing given, in the message with the list. **Wait for the answer**; a page to write whose question stays open is asked about again.
    - **Yes:** the page exists. That file is the one updated: it keeps its name and **gets the standard page's name as its `source`** (`about`), also when it had another one, so that a rerun finds it. Written by hand, it is replaced only as **An existing page** below says.
    - **No:** a new page, `site/<page>.md` (with a suffix when another page has that name).
- **Page names given:** separated by spaces or commas, in any case and any language, also in other words ("landing" or "homepage" is `home`, "about us" is `about`, "Kapcsolat" is `contact`). "All" is the six. A name of several words is one page (`case studies`); when it isn't clear where one name ends and the next begins, ask.
- **Another page than the six:** written from the `generic` template. Its name in files is its slug (`integrations`, `case-studies`). No letters or digits left in the slug: ask for a short name in Latin letters.
  - **No page exists under that slug yet: compare the name with the other pages in `site/` before using it**, also the ones written by hand. When one may be the same page in other words or another language (`integrations.md` exists and `Integrációk` is asked for), show its path and **ask whether it is the same page**. Yes: that page is updated, and **its name in files and its `source` stay as they are**. No: the new slug.
- **The page of one feature** (the name is one of the project profile's **Main features**): say that `/plannerq:feature-page <name>` writes those, and ask whether to stop for it or write a general page here. An announcement or a blog post is `/plannerq:announce`'s: say so.

**Legal pages are refused.** A privacy policy, terms of service or use, a cookie policy, and every other text that binds the company or that the law requires (a data processing agreement, an imprint, a refund policy, a service level agreement): **decline, say that legal pages need a lawyer**, and write nothing of them: no draft, no outline, no placeholder version, and not under another page's name. **Asked for together with other pages:** decline the legal ones and go on with the rest. Only legal ones: stop there.

## Missing facts

**Sources:** the marketing profile; the project profile's **Summary** and **Main features** (nothing else of it); and what the person says. An existing page in `site/` shows how the site already words things, but **a number, price, name, address or quote in it that no profile backs is asked about**, with the old value in the question ("pricing.md says $29: still right?"). **Not confirmed, it becomes a placeholder**, never carried over, not even with a note. **An unconfirmed quote, customer, rating or number of users gets no placeholder of its own**: it is left out, the social proof slot stays as it is, and the message names it. No items, pull requests, commits or design documents: they hold plans and internals.

**`get_project_context` also returns the team's names and email addresses, and the environments with their addresses. Never take one of them from there into a page**: not on About, not on Contact, not in a placeholder, and don't offer them as suggestions. The same for names and addresses in git, the license or a package file, **and for the "Last updated" line above the marketing profile**: whoever saved it last isn't thereby the contact or the person behind the product. **The same value given by the person or the marketing profile is used**, also when it is a member's or an environment's: a founder who says "use my name", the profile's contact email, a sign-up link to the live app. A staging or test address stays out all the same.

**Main features** describe the product as it is, so they count as available. Take the facts, never the wording: the lines are written for developers. **An unfilled line is none** (**Project profile** in the shared rules): it doesn't count towards the three Home needs, and an unfilled Summary says nothing about the product. A line about how the product is built and not what users can do isn't a feature. **A line that names a feature but tells only how it is built** ("Realtime sync: Supabase channels per workspace") is one, but doesn't say what users get from it: that is asked, **never guessed from the feature's name**.

**Ask once, in one message, before drafting**, only for facts the chosen pages need and the sources don't give. Say that whatever is left unanswered becomes a placeholder:

| Page | Ask for |
|---|---|
| Every page | the call to action and the link it needs, when the marketing profile doesn't give them; what the product is and does, when neither profile says it |
| Home | the visitors' main problem, when the profile names no pains; what makes the product different, when the marketing profile doesn't say it (no profile, or the line is still a placeholder); the main features and what users get from each, when the project profile lists fewer than three; what users get from each feature the page will use whose line doesn't say it, by the feature's name; when the marketing profile gives none: real testimonials with who said them, and customers or a number of users the page may name |
| Features | the main features and what users get from each, when the project profile lists none; what users get from each listed feature whose line doesn't say it, by the feature's name |
| Pricing | the plans: name, price, currency, billing period, what each includes, who each suits |
| About | why the product exists, who is behind it, what they value |
| Contact | the contact email or other ways to reach the team, how soon they answer |
| FAQ | when the profiles answer fewer than six: the questions people really ask, **each with its answer**, and the answer to every question you plan to add yourself, such as the price (write these questions out) |
| Another page | what it should tell visitors, and the facts only the person knows (e.g. which integrations exist) |

The missing-profile question of **Start** goes in the same message. For several pages, say in it that they are shown and approved one by one, or all together if the person prefers. Nothing to ask: draft right away.

## The pages

Draft each from its template: `${CLAUDE_SKILL_DIR}/templates/home.md` for Home, `features.md`, `pricing.md`, `about.md`, `contact.md` and `faq.md` in the same folder for the other five, and `${CLAUDE_SKILL_DIR}/templates/generic.md` for any other page. Every `<…>` of the template and its comments are replaced or removed; the headings are in the draft's language. Placeholders are in square brackets and written as the shared rules say.

- **Home:** the hero (headline, subheadline, call to action), the problem, the solution, **3 to 6 feature highlights**, social proof and a final call to action. The highlights are the Main features that matter most to the profile's audience, each as what users get. Fewer than three Main features and the person names no more: write the ones there are and fill up to three with `[feature and what users get from it: ask the team]`, each as its whole line. **Never invent one or split one to fill the list.**
  - **The solution** says what makes the product different only as the marketing profile or the person does; otherwise `[what makes it different: ask the team]`.
  - **Social proof is an empty slot, `[testimonial: add a real one]`**, unless the marketing profile or the person gave a real quote and who said it. **Customers, a rating or a number of users that one of them gave are used too**: one plain sentence with the names and numbers exactly as given ("Acme and Globex use Shoplist."), above the quote, or above the slot, which stays while there is no quote. **Never write a sample quote, nor a customer's name, a logo row, a rating or a number of users that neither of them gave**, not even marked as an example.
- **Features:** all Main features, **grouped by theme**, each with a one-line benefit and **a link slot** to its feature page: `[link to the Global search page: ask the team]`, or the address when the person or the profile gives it. A theme is a user's job or goal, not a part of the system. No features known, from the project profile or the person: one theme, `[theme: ask the team]`, with the one line `[feature and what users get from it: ask the team]` and no link slot, and say that the page is open until the features are known. Never guess features from the summary, the README or the code.
- **Pricing:** each plan with its name, its price, who it suits, what it includes and a call to action. **Prices, plan names, currencies, limits, discounts and trials only from the marketing profile or the person**: a price is `[price: ask the team]` and a plan's name `[plan name: ask the team]` otherwise. Who a plan suits is asked too, never guessed from its price: `[who the plan is for: ask the team]`. No plans known: one plan block of placeholders, and say that the number of plans is open too. **Never write "free", "no credit card" or "cancel any time"** unless they say so.
- **About:** why the product exists, who is behind it and what they value. **Who is behind it is only what the person says for this page or the marketing profile states**; otherwise `[who is behind the product: ask the team]`. The same for the values and for any founding story, place or year.
- **Contact:** how to reach the team and what to expect. **Only contact channels from the marketing profile or the person**; no email there: `[contact email: ask the team]`, **never an address made up from the product's domain** (`info@…`, `support@…`). The profile's Channels are where the team posts: they are no contact channel unless the person says so. The reply time is a fact too: `[reply time: ask the team]`.
- **FAQ:** **6 to 10 questions**, from the features, the pricing and the audience's pains, in the words a visitor would use. **Answers come from the profiles or the person.** Pick questions these answer; only when they answer fewer than six, fill up to six with the ones the person named and ones visitors surely have (such as the price). An answer that is still missing after **Missing facts** is `[answer: ask the team]`. No legal answers (data protection, liability, contracts): leave the question out, or point to `[link to the privacy policy: ask the team]`.
- **Another page:** a headline, a short introduction, 2 to 5 sections that fit its subject, and a call to action.

**What the product is and does** comes from the project profile's **Summary**, the marketing profile or the person, never from its name, the README or the code. Nobody says it: `[what the product does: ask the team]` wherever a page needs it, such as Home's headline.

**What users get from a feature** that neither its line, the marketing profile nor the person says: `[what users get from it: ask the team]` after the feature's name, on Home and on Features.

**Claims:** nothing about security, certificates or compliance (GDPR, SOC 2) unless the marketing profile or the person states it.

**Call to action:** the profile's **Default call to action**, unless the person names another, with its link from the profile's **Links** or the person. Neither the profile nor the person gives one: `[call to action: ask the team]`. Only the link is missing: the text, then `[link for the call to action: ask the team]`.

**Meta title and meta description:** by the shared rules, on every page, counted with their command.

**A profile that names no voice** (the section is missing or still a placeholder): write plainly and friendly, without superlatives, and say so above the first draft.

### Several pages

**The pages read as one site.** Settle once, before the first draft, and use everywhere: the product's name and its one-line description, the wording of the call to action and its link, the names of the features and of the plans, how the reader is addressed, and the style of the headings (sentence case or title case, questions or statements). Pages already in `site/` that aren't being written now count too: where the new wording differs from theirs, say so. The same fact is never told two ways: a price or a plan on the FAQ is the one on Pricing, and a placeholder on one is a placeholder on the other.

**One after another:** draft, show, revise, save after the yes, then the next page. **All together, when the person prefers:** show every draft, and one yes that says so covers **the new pages only**. **Each page that already exists, also one written by hand, needs its own answer**: whether to replace the file, and which removed parts to keep. Ask these together in one message, under the drafts, each by its path; one answer may settle several when it says so ("replace about.md and pricing.md, keep nothing"). **A general yes ("all good, save them") saves the new pages and replaces no existing one**: ask again about those. A yes to one page is never a yes to the others. A no to a page: leave it out and go on. **A change that touches a page already saved in this run** (another call to action, a price now known): name those pages and offer to update them the same way.

## Show, revise and save

By the shared rules. In the message with a draft, in this order:

1. what the person should know first: no voice in the profile, **every old value from an existing page that became a placeholder** or was left out because nobody confirmed it ("pricing.md said $29; the draft has a placeholder"), wording that differs from other pages;
2. the draft, under the template's headings, with the two counts;
3. the placeholders still open, **every one**, prices and contact details included;
4. the path: `site/<page>.md` in the marketing folder. Front matter: `kind: site`, with the page's name in files as `source` (`home`, `integrations`), also when the page itself is in another language, and **never with the suffix of the file name**: `home-2.md` has the source `home`, or the next run wouldn't find it.

**An existing page** is updated as **Updating a file** of the shared rules says: the diff, then the question. **Look first for the file with the matching `kind` and `source`**, whatever its name, and update that one. **A hand-written `<page>.md` beside it stays as it is**: the person chose to keep it, so show no diff against it and don't offer to replace it again. **Only when there is none, a file named `<page>.md` without the front matter `kind` and `source`** was written by hand, and so was a file without them that the person said is the page (**A page exists**): say so, show the diff the same way, and ask whether to replace it. Yes: the front matter is added. No: nothing is overwritten; offer to save beside it, as `<page>.md` when that name is free (beside `about-us.md`), otherwise with a suffix (`home-2.md`).

**Before showing, check the draft:** every statement comes from a profile or the person; no invented price, address, person, quote or number; no fact from an existing page that nobody confirmed; no team member's name or email and no environment address that neither the person nor the marketing profile gave (its "Last updated" line gives none); no internal name; every part of the template is there; 3 to 6 highlights on Home, 6 to 10 questions on the FAQ; the meta title and description were counted.

## Guardrails

- Never change the project profile, the marketing profile or an item.
- Never put the copy into the site's code, also when the site is in this repository.

## Finish

One short summary: the pages saved with their paths, the pages not saved or refused, the placeholders still open (by page), and which of the six standard pages don't exist yet. **One that may exist under another name** (**A page exists**) and wasn't asked about is named with that file ("Contact: may be kapcsolat.md"), not as missing.

**Next step**, by `${CLAUDE_SKILL_DIR}/../../rules/next-step.md`, named and never started:

- **No marketing profile yet, or one that names no voice:** `/plannerq:marketing-profile`.
- **Otherwise** no command follows: the person fills in the placeholders and puts the pages on the site.
- **Nothing drafted or nothing saved:** leave the line out, unless the first line applies.

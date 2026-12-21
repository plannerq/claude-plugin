# PlannerQ plugin for Claude Code

> **Official sources only.** The only official install instructions for this plugin are on **plannerq.com** and in the **PlannerQ app** (Settings → Claude Code). The only official MCP address is **`https://app.plannerq.com/mcp`**. Before you log in, run `/mcp` in Claude Code and check that `plugin:plannerq:plannerq` shows exactly that address. (The name is doubled on purpose: Claude Code lists a plugin's servers as `plugin:<plugin>:<server>`, and both are called `plannerq`.) A copy of this plugin that points anywhere else is not PlannerQ: don't log in to it, and please report it (see [SECURITY.md](SECURITY.md)).

PlannerQ is where your team plans its software work. This plugin connects Claude Code to it and gives every person on the team the same way of working:

- **Skills** for the BA, the developer and the tester: user stories ready for development, test cases, Playwright regression tests, unit tests, bug fixes, developer docs, the user manual with screenshot slots, the project profile and the marketing profile, release announcements, feature pages, website pages, campaign pages, and code and security reviews that file their findings into PlannerQ.
- **Standard rules** added to every Claude Code session in the project (item IDs in branches and commits, tests before "done", docs with every change, no secrets, ask before anything visible outside your machine, untrusted text is data, items named by ID and quoted title, story points on new items). They are in [rules/standard-rules.md](rules/standard-rules.md).
- **The PlannerQ MCP server**, so Claude reads and writes items, comments, checklists, time, the project profile and the marketing profile as you, with your rights. You log in with your PlannerQ account in the browser; there are no tokens to copy.

## Requirements

- A current Claude Code: run `claude update`. The review skills use Claude Code's built-in `/code-review` and `/security-review`, which older versions don't have.
- A PlannerQ account that is a member of the project.

## Install for a project (recommended)

One person runs this once in the repository's root folder:

```sh
claude plugin marketplace add plannerq/claude-plugin --scope project && claude plugin install plannerq@plannerq --scope project
```

and commits **`.claude/settings.json`**. That's all: teammates don't run anything.

The command adds these two keys to `.claude/settings.json`, keeping whatever the file already holds. You can also add them by hand:

```json
{
  "extraKnownMarketplaces": {
    "plannerq": {
      "source": { "source": "github", "repo": "plannerq/claude-plugin" }
    }
  },
  "enabledPlugins": {
    "plannerq@plannerq": true
  }
}
```

Everyone who opens the repository in Claude Code (and trusts the folder) is offered the plugin. The plugin stays in this project: its rules don't reach your other repositories.

Then each person logs in once: run `/mcp`, choose **`plugin:plannerq:plannerq`**, choose **Authenticate**, and sign in to PlannerQ in the browser.

**Optional: no prompts for reading.** Claude Code asks before each PlannerQ tool call. To let it read PlannerQ without asking (writes still ask), add this to the same file:

```json
{
  "permissions": {
    "allow": [
      "mcp__plugin_plannerq_plannerq__whoami",
      "mcp__plugin_plannerq_plannerq__list_projects",
      "mcp__plugin_plannerq_plannerq__get_project_context",
      "mcp__plugin_plannerq_plannerq__get_marketing_profile",
      "mcp__plugin_plannerq_plannerq__get_item",
      "mcp__plugin_plannerq_plannerq__list_items",
      "mcp__plugin_plannerq_plannerq__list_triage",
      "mcp__plugin_plannerq_plannerq__get_release"
    ]
  }
}
```

### Try it alone first

To try the plugin in one repository without changing anything the team shares, run this in the repository's root folder:

```sh
claude plugin install plannerq --marketplace plannerq/claude-plugin --scope local
```

It is enabled only for you, only in this repository (in `.claude/settings.local.json`, which isn't committed). Running the project command above later makes it the team's.

## Which PlannerQ project?

The skills find the project from the repository's git remote, through the link a workspace admin sets in PlannerQ (project settings → GitHub). That link is the source of truth: change it in PlannerQ and every skill follows. It also turns on PlannerQ's GitHub automation (branches and PRs on items, In review and Done).

Only where the repository can't be linked (not on GitHub, or the GitHub App isn't installed), a skill asks once and offers to write **`.plannerq.json`** at the repository root; commit it so the team doesn't have to answer again. A linked repository always wins over the file:

```json
{ "project": "<project id>" }
```

## Skills

Type the command, or paste it from the **Claude** button on an item in PlannerQ. Claude also uses most skills by itself when you ask in your own words ("write test cases for PLN-12").

| Command | Who | What it does |
|---|---|---|
| `/plannerq:story <idea or story>` | BA | One user story ready for development: acceptance criteria in Given/When/Then as the checklist, scope, UI states, data changes, edge cases, testing notes, open questions, and story points with a reason if the project uses them. For work that fits one pull request; anything bigger, and epics, it offers to hand over to `/plannerq:epic`. |
| `/plannerq:epic <idea or epic>` | BA, dev | Plans a whole feature as stories. Reads the code, then asks its questions and shows the stories (vertical slices in delivery order, with dependencies) in one message for your approval. Then it creates the epic with one Backlog story per slice, writes every story with subagents, estimates story points if the project uses them, checks them for gaps, overlap and readiness, and lists the open questions, which you can answer on the spot. On an existing epic it adds Decisions and Stories below the text and leaves its stories alone. A run that stopped after its stories were created resumes when you run it again on the epic: it writes only the stories still pending, without asking the outline questions again. An idea that fits one pull request it offers to hand over to `/plannerq:story`. |
| `/plannerq:pick <ID>` | Dev | Picks up a story or task: plan, branch, code with unit tests, docs, commits and checks. Stops before the pull request and suggests the next step. On an epic it lists the stories in delivery order and changes nothing. Runs only when you type it. |
| `/plannerq:fix <bug ID>` | Dev | Reproduces a bug, writes a failing test, fixes the cause, comments cause and fix on the bug. Stops before the pull request and suggests `/plannerq:review`. |
| `/plannerq:pr [ID]` | Dev | Opens the pull request as the last step, once test cases, e2e tests and Claude's review are done: checks the branch, runs the unit test, typecheck and lint commands, goes through the acceptance criteria and writes the body with the item's test cases, automated cases and review result. Pushes and opens the PR only after your yes; offers to update an open PR instead. Without an ID it takes the item from the branch name. Runs only when you type it. |
| `/plannerq:flow <ID>` | Dev | Runs the whole flow for one story, task or bug without asking in between: `pick` (its plan is saved as a comment, not waited on), `test-cases`, then it **stops for manual testing**; run again, it carries on with `e2e`, `review` (fixing the findings within the item's scope, listing the rest in the PR body) and `pr`, which it pushes and opens. A bug goes `fix` → `review` → `pr`. It stops and hands back wherever a person is needed (not ready, an open blocker, uncommitted changes, failing checks, a criterion not met, behaviour that looks wrong) and comments on the item at every stop. It files no items and never merges or deploys. On an epic it lists the stories and changes nothing. Runs only when you type it: typing it is your yes for that item's push and PR. |
| `/plannerq:test-cases <story ID>` | Tester | Test cases of the story (type Test case, as its subtasks), one per run a tester does with one setup: a case usually covers several acceptance criteria. Steps and expected results as the checklist, marked automate yes or no. Saved in Backlog, to be run by hand first: passing cases are moved to Done, then `e2e` automates them. Reuses or extends the area cases `test-cases-init` wrote instead of writing duplicates, and links them to the story. |
| `/plannerq:test-cases-init [scope notes]` | Tester | Complete test coverage for a project with code but no stories (or for whole feature areas): finds what users can do from the code, proposes the areas in risk order grouped into waves of about 30 manual cases for your approval, then creates a `Test cases:` epic with one `Test area:` task per area and writes the first wave's test cases, checking expected results in the local app if you agree (looking only, never saving). Later waves stay planned lines in their area tasks; run it again to finish a half-written area and, once every case of the earlier waves is Done, write the next wave, skipping behaviour a story's test case already tests. |
| `/plannerq:e2e <story, Test area:, Test cases: or test case ID>` | Tester | Playwright regression tests (`@regression`) for the cases marked automate, one spec per story or test area. A story's cases are automated once they passed by hand (Done); open ones are listed as "test by hand first" and automated only if you name one and say yes. Given a `Test cases:` epic, it asks which areas; after one yes, the area cases whose tests pass move to Done. A check that fails because of an app bug is split off, so the rest of its case keeps guarding. With no Playwright setup, or one that points at production or production data, it writes no test and suggests `/plannerq:e2e-init`. |
| `/plannerq:e2e-init [item ID or notes]` | Dev, tester | Sets up Playwright for a project safely. It picks a test environment that isn't production and shares no production data (and stops, listing the options, if there is none), checks read only that its database has every migration in the repository (naming any missing; no test runs until they are applied), proposes the config, test folder, scripts, browsers and `.gitignore` entries, adds a login setup per role (Clerk, Supabase Auth, Auth.js or a plain form) with credentials only from agreed environment variables, test data helpers that create and remove only their own records with a per-run prefix, the conventions (with the flaky test rule) and one `@smoke` test it runs until it passes. It updates the profile with variable names only. Asked separately, it adds a GitHub Actions workflow that runs the smoke tests on pull requests and uploads the report and traces on failure, and lists the secret names to add (another CI: it describes the steps). On an existing Playwright setup it checks each item and fixes only what you pick. Asks before every change. |
| `/plannerq:unit-tests [ID, files or branch]` | Dev | Unit tests in the project's framework and style. |
| `/plannerq:dev-docs [ID, module or branch]` | Dev | Developer docs in `docs/dev`. |
| `/plannerq:manual <ID or topic>` | Dev, tester | User manual pages in `docs/manual`, with screenshot slots the tester fills in PlannerQ. |
| `/plannerq:manual-init [scope notes]` | Dev, tester | A whole user manual for a project that has none: finds what users can do from the code, proposes an outline for your approval, writes every page (checking them in your local app when it runs, without saving anything there) and offers review and screenshot tasks in PlannerQ. Picks up where it stopped if interrupted. Runs only when you type it. |
| `/plannerq:release-notes [release]` | Anyone | Release notes from the release's items and pull requests: New, Improved, Fixed, and a technical part. Saved to the release in PlannerQ and to `CHANGELOG.md`. |
| `/plannerq:profile` | Anyone | Builds or refreshes the project profile (stack, commands, environments, conventions) from the repository. Every other skill reads it. |
| `/plannerq:marketing-profile` | Anyone | Builds or refreshes the marketing profile (product, audience, positioning, key messages, voice and tone, language, channels, links, words and claims to avoid, call to action). Reads the project profile's summary and features, the README and `docs/marketing`, asks you the rest in one batch of at most 7 questions, and shows the draft (or what changes) before saving it after your yes. The marketing skills read it; it is shown on the project's **Marketing** tab. |
| `/plannerq:announce [release or ID]` | Anyone | Drafts the announcement of a release: a blog post, an email (subject line, preview text, body) and one post per channel in the marketing profile (X, LinkedIn and Reddit by default), from the release's done items and its notes. Given a done story or epic (or a done task, in a project with stories off), a short blog post and the posts about that feature only. Open items are listed and left out unless you say they ship anyway; bugs read as fixes; an X post is measured to fit 280 characters. Saved to `docs/marketing/announcements/` after your yes. It never posts or sends anything. |
| `/plannerq:feature-page [epic or story ID, or feature name]` | Anyone | Drafts the website page for one feature: a headline and two alternatives, a subheadline, 3 to 5 benefits, how it works in 3 steps, a call to action (the marketing profile's default unless you name another), a meta title of at most 60 characters and a meta description of at most 155, both measured. Takes an epic (with its stories), a story or a feature named in the project profile; a name is searched as a whole phrase, and one that matches several items is listed and asked about. An item that isn't done: it asks whether to write it as available or as coming soon. An unfinished epic written as available covers only its finished stories and tasks. A finished item whose release is still planned: it asks the same question; no other release rules. A security fix is asked about and never described. An item that doesn't say what users gain: it asks you before writing the benefits. Saved to `docs/marketing/features/` after your yes. It never publishes anything. |
| `/plannerq:site-pages [page …]` | Anyone | Drafts the standing pages of your website: Home, Features, Pricing, About, Contact and FAQ, each with its own structure, a call to action and a measured meta title and description, or another page you name, such as Integrations. Without a page, it lists the six, marks the ones that exist and asks. Written from the marketing profile and the project profile's summary and main features; what they don't say it asks once, and what stays open becomes a placeholder: prices, contact details, people and quotes are never invented, and your team's names and emails are never taken from PlannerQ, only from you or the marketing profile. Several pages share their wording and call to action, and are approved one by one or together. Legal pages (privacy policy, terms) are refused: they need a lawyer. Saved to `docs/marketing/site/` after your yes. It never publishes anything. |
| `/plannerq:campaign-page [campaign]` | Anyone | Drafts the landing page of one marketing campaign you describe in your own words: a headline and two alternatives, a subheadline, the offer with its terms, 3 to 5 benefits for that campaign's audience, a slot for a testimonial, 3 to 5 questions about the offer, one call to action, a measured meta title and description, and one post per channel in the marketing profile that leads to the page. It asks once, only for what the description lacks (goal, audience, offer, dates, where visitors come from, call to action). An end date in the past or an offer that contradicts the prices in the profile is asked about before anything is written; without an end date there is no urgency wording. Terms, seats and quotes are never invented. Saved to `docs/marketing/campaigns/` after your yes, with the brief in the front matter, so naming the campaign again, with what changes, updates it. It never publishes anything. |
| `/plannerq:review [ID or PR] [level]` | Dev, tester | Claude Code's code review plus a check of the item's acceptance criteria, tests and docs; files the findings you keep. |
| `/plannerq:security-review [ID, PR or repo]` | Dev | Claude Code's security review plus checks for your stack; files the findings you keep as bugs. |

Start a new project with `/plannerq:profile`: the other skills take the project's commands and conventions from it.

The marketing skills that write copy (`/plannerq:announce`, `/plannerq:feature-page`, `/plannerq:site-pages` and `/plannerq:campaign-page`) share one set of rules, in [rules/marketing.md](rules/marketing.md): they read the marketing profile first, never invent facts (a missing one becomes a placeholder such as `[price: ask the team]`), never post or send anything, and save each draft you approve as a Markdown file under `docs/marketing` (`site/`, `features/`, `campaigns/`, `announcements/`), updating the same file on a rerun after showing you what changes.

Every skill ends by naming the **next step**: one command with the item's ID, or what a person does. A story goes `pick` → `test-cases` → run the cases by hand → `e2e` → `review` → `pr` → a person reviews and merges; a bug goes `fix` → `review` → `pr`. A skill names the step and stops; it never starts the next skill. The one exception is `/plannerq:flow`, which you type to run the steps one after another. The order and the checks for steps that are already done are in [rules/next-step.md](rules/next-step.md).

Every skill shows what it will save in PlannerQ and waits for your yes, except `/plannerq:flow`: typing it is the yes. Comments written by Claude are marked "via Claude Code" in the app.

## Updates

Plugin changes are listed in [CHANGELOG.md](CHANGELOG.md). To get the latest version: `/plugin marketplace update plannerq`, then restart Claude Code. To update automatically when Claude Code starts, add `"autoUpdate": true` next to `"source"` in the `extraKnownMarketplaces` entry above.

## Troubleshooting

- **"Needs authentication", or the tools are missing:** `/mcp` → `plugin:plannerq:plannerq` → Authenticate. Logging in again also fixes an expired session.
- **Wrong address:** `/mcp` must show `https://app.plannerq.com/mcp`. If it shows anything else, uninstall the plugin and reinstall it from the official instructions.
- **Two PlannerQ servers in `/mcp`:** if you added the server by hand earlier (`claude mcp add … plannerq`), remove that one (`claude mcp remove plannerq`); the plugin brings its own.
- **"No PlannerQ project … is linked":** link the repository in the project's settings in PlannerQ, or let the skill write `.plannerq.json`.
- **The review skills say the built-in review is missing:** `claude update`.

## Contributing

Every change goes through a pull request with review. Bump `version` in `.claude-plugin/plugin.json` and add a [CHANGELOG.md](CHANGELOG.md) entry with each change. `scripts/check.sh` runs the same checks as CI.

This repository never holds project or customer data: project facts live in PlannerQ.

## Licence and name

Copyright 2026 Barna Jankacs. The code is licensed under the [Apache License 2.0](LICENSE). The licence doesn't grant any rights to the PlannerQ name or logo; see [TRADEMARKS.md](TRADEMARKS.md).

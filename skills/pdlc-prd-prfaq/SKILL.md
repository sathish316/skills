---
name: pdlc-prd-prfaq
description: >-
  Product step of the PDLC (product development lifecycle) skills, before pdlc-architecture. Use when the user wants a PRFAQ, a PRD, or both for a feature, e.g. "pdlc prd prfaq", "write a PRFAQ for X", "grill me and write the PRD". Interviews the user one question at a time (grill-me style) from the customer's side first, then writes an Amazon-style PRFAQ (press release plus FAQ) from references/prfaq-template.md and a PRD from references/prd-template.md, keeps each within the word and page limits set for the repo, and publishes them to the repo, Confluence, Google Docs, or another connected place. Reads per-repo settings from .agents/skills/pdlc-prd-prfaq/config.yaml if present and asks for anything unset. Its PRD can be the input to pdlc-architecture.
---

# PDLC PRD and PRFAQ

> The interview adapts the questioning approach of
> [Matt Pocock's `grill-me` skill](https://github.com/mattpocock/skills/blob/main/skills/productivity/grill-me/SKILL.md)
> (also in this repo as `grill-me`): one question at a time, a recommended
> answer with each, and the code or docs read instead of asking when they can
> answer. The PRFAQ follows Amazon's "working backwards" practice of writing
> the launch press release and its FAQ before building. Templates and
> workflow are our own.

Decide what to build, and why, before deciding how. The PRFAQ tells the
customer story as if the feature had shipped, and makes the hard questions
explicit. The PRD turns that story into requirements an architect and an
engineer can work from. Together they are the input to `pdlc-architecture`.

## Where this fits

```text
pdlc-prd-prfaq  ->  pdlc-architecture  ->  pdlc-implementation-specs  ->  pdlc-develop  ->  auto-pr-reviewer / auto-qa / auto-demo
(PRFAQ + PRD)       (architecture spec)    (tasks + implementation specs)  (branches, worktrees, PRs)   (review, prove, show each PR)
```

The user runs the skills in this order and passes each one's output (a path
or URL) to the next.

This step is optional: `pdlc-architecture` can also start from a plain
description.

## Settings (per-repo YAML)

Settings live in the repo the feature is built in, so each repo can have its
own preferences.

- **Sample:** [`config.sample.yaml`](config.sample.yaml) in this skill lists
  every setting and its options. It sets no values: nothing is assumed on the
  user's behalf.
- **Repo config:** `.agents/skills/pdlc-prd-prfaq/config.yaml` in the target repo. It
  applies only to that repo.

Rules:

1. At the start, read the repo config. If it does not exist, create it by
   copying the sample unchanged (every value unset), and tell the user in one
   line where it is.
2. For each setting this run needs: if the repo config has a value, use it and
   do not ask. If it is unset (`null`, empty, or missing), ask the user,
   listing the options from the sample. You may say which option you would
   pick and why, but never pick it silently.
3. Use the answer, and write it back into the repo config under the same key,
   keeping the file's comments and layout. Tell the user in one line which
   settings were saved.
4. If the user states a new preference mid-run ("keep PRDs under 3 pages from
   now on"), update the repo config the same way. An answer marked as a one-off
   is used but not saved.
5. Ask only for settings this run needs. If only a PRFAQ is being written, do
   not ask for PRD limits.
6. A value that is not one of the listed options (or not a valid path, page,
   or folder) is treated as unset: say what was wrong and ask.
7. Never write secrets into the YAML. Credentials come from connectors,
   signed-in CLIs, or environment variables.

## Length limits

Each document has its own limits in the YAML: `limits.<doc>.max_words` and
`limits.<doc>.max_pages`. `0` means no limit for that measure. Ask for them, like
any other setting, before drafting, because they decide how much detail fits.

- Count words in the document body: everything except the template's HTML
  comments and the metadata table. For pages, use the destination's own page
  count when it gives one (an exported Google Doc or Confluence PDF).
- If a draft is over a limit, tighten it before showing it: cut repetition,
  hedging, and background the reader does not need; merge overlapping FAQ
  questions; move detail that belongs in the architecture spec out of the PRD.
  Keep every required section.
- If it still does not fit, show the user which sections are longest and ask
  whether to raise the limit, cut scope, or move content to an appendix that
  the limit does not count (and say plainly that it is not counted).
- If the `technical-writing` or `unslop` skills are installed, use them to
  tighten and clean up each document.
- Report the final word count, and the page count where the destination gives
  one, against each limit.

## Inputs

- The feature idea: a sentence, notes, customer feedback, an issue, or a
  conversation. If there is nothing to start from, ask for a short brain dump
  first.
- Optional: the existing product or codebase, research, metrics, competitor
  notes.

## Process

### 1. Load settings and context

Load settings as above. Read what the user pointed to. If a product or
codebase exists, explore it enough to know what exists today, so you do not
ask what you can read.

### 2. Choose the documents and templates

- `documents`: `both`, `prfaq`, or `prd`. When both, the PRFAQ comes first and
  the PRD builds on it.
- `templates.prfaq`: `default` ([references/prfaq-template.md](references/prfaq-template.md))
  or `custom` (`templates.prfaq_custom_path`).
- `templates.prd`: `default` ([references/prd-template.md](references/prd-template.md))
  or `custom` (`templates.prd_custom_path`).
- Length limits for each document being written (see above).

### 3. Grill: interview until every section is answered

Interview one question at a time, each with a recommended answer and a
one-line reason. Walk from the customer inward, settling what other answers
depend on first:

1. **Customer:** who exactly is the customer, and which segment comes first?
2. **Problem:** what problem or opportunity do they have today, and how do they
   cope now?
3. **Benefit:** what is the single most important benefit, in their words?
4. **Evidence:** how do you know they need it (data, interviews, support
   tickets, lost deals)?
5. **Experience:** what does using it look like, step by step?
6. **Success:** which metrics show it worked, with targets and time frames?
7. **Scope:** what is in the first release, and what is deliberately out?
8. **Hard questions:** cost, pricing, risks, dependencies, legal and privacy,
   what could make this fail, why now, why us.
9. **Requirements** (for the PRD): user stories, functional and
   non-functional requirements, edge cases, rollout, open questions.

Rules: push back on vague answers ("users will love it") by asking for a
number, a quote, or an example; read docs or code instead of asking when they
can answer; every few questions, show which template sections are resolved
and which are open. Stop when every section is answered or recorded as an
open question the user agrees can stay open. If `interview.max_questions` is
set and reached, stop and list what is still open.

### 4. Draft the PRFAQ

Fill the PRFAQ template:

- The press release is written as if on launch day, in plain customer
  language, with no internal jargon: headline, subheading, summary, problem,
  solution, a leader quote, how to get started, a customer quote, and a call
  to action.
- The external FAQ answers what customers and press would ask. The internal
  FAQ answers what leadership and the team would ask: cost, risks,
  dependencies, metrics, what we are not doing, and why now.
- Only write claims the interview or evidence supports. Mark assumptions.
  Quotes are illustrative and labelled as such; never invent a real person's
  quote.

Apply the PRFAQ's length limits, then show the user a short summary and ask
for changes.

### 5. Draft the PRD

Fill the PRD template from the interview and the PRFAQ (link to it). Keep the
PRD about the what and why: users, problems, requirements, success metrics,
scope, rollout, risks. Leave the how (components, data model, APIs) to
`pdlc-architecture`, and list anything it must decide under "Questions for
architecture".

Apply the PRD's length limits, then show the user a short summary and ask for
changes.

### 6. Choose the destination and publish

Use `destination.type` (and `destination.prd_type` if the PRD should go
somewhere else than the PRFAQ). If unset, ask, offering `repo` and only the
external destinations with a connected connector in this session (Confluence,
Google Docs, Notion, or other). Ask for any unset settings of the chosen
destination.

- **repo**: write both documents in `destination.repo.dir`, named after the
  feature (for example `<feature-slug>-prfaq.md` and `<feature-slug>-prd.md`),
  so one folder can hold many.
- **Location outside the repo:** if the user gave a parent path (a Confluence
  parent page or folder, a Drive folder, a Notion parent), in the request or
  in the settings, create the documents there. Otherwise ask, and check it
  exists.
- **Privacy:** use `destination.private`. If it is unset, ask whether the
  documents should be private (visible only to the user) or shared like other
  docs in that location. If private, take the steps the destination needs (a
  Confluence page restriction, an unshared Google Doc, a private Notion page),
  and check it took effect after creating them.

Publishing outside the repo is a write others can see: show where each
document will go and who will be able to see it, and get the user's yes
first. Updating a page this skill already created for the same feature also
gets a yes. Read each document back after publishing.

### 7. Report


- Where each document is (path or URL), with its word count, and page count
  where available, against the limits.
- The headline, the main customer benefit, and the success metrics.
- Open questions, and questions for architecture.
- Settings saved to `.agents/skills/pdlc-prd-prfaq/config.yaml` this run.
- Next step: `pdlc-architecture`, passing the PRD's path or URL.

## Principles

- Start from the customer, not the solution.
- The FAQ is where the hard questions get answered; a FAQ with only easy
  questions has not done its job.
- Short is a feature. The limits are part of the brief, not an afterthought.
- Settings come from the repo's YAML or from the user, never from a guess.

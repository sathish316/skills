---
name: pdlc-architecture
description: >-
  Architecture step of the PDLC (product development lifecycle) chain, after the optional pdlc-prd-prfaq. Use when the user wants an architecture spec, tech design, or RFC for something they are about to build, e.g. "pdlc architecture", "write an architecture spec for X", "grill me and write the design". Interviews the user one question at a time (grill-me style) until every section of the chosen template is answered, writes the spec from references/architecture-spec-template.md or references/rfc-template.md, and publishes it to the repo, Confluence, Google Docs, or another connected place. Reads per-repo settings from .agents/pdlc-architecture/config.yaml and asks for anything unset. Hands off to pdlc-implementation-specs.
---

# PDLC Architecture

> The interview below adapts the questioning approach of
> [Matt Pocock's `grill-me` skill](https://github.com/mattpocock/skills/blob/main/skills/productivity/grill-me/SKILL.md)
> (also in this repo as `grill-me`, upstream copy in
> `resources/mattpocock-skills/`): walk the decision tree one branch at a
> time, offer a recommended answer for every question, and read the code
> instead of asking when the code can answer. The rest of the workflow is our
> own.

Turn an idea into an architecture spec that a fresh engineer, or a fresh
agent, could build from. The spec is the input to `pdlc-implementation-specs`,
so it must make every consequential decision explicit, and say plainly which
ones are still open.

## Where this fits

```text
pdlc-prd-prfaq  ->  pdlc-architecture  ->  pdlc-implementation-specs  ->  pdlc-develop  ->  auto-pr-reviewer / auto-qa / auto-demo  ->  pdlc-pr-classifier
(PRFAQ + PRD,       (architecture spec)    (tasks + implementation specs)  (branches, worktrees, PRs)   (review, prove, show each PR)              (low / medium / high risk)
 optional)
```

All PDLC skills record what they produced in a shared feature manifest
(see [Feature manifest](#feature-manifest)) so the next skill can find the
spec, wherever it was published.

## Settings (per-repo YAML)

Settings live in the repo the feature is built in, so each repo can have its
own preferences.

- **Sample:** [`config.sample.yaml`](config.sample.yaml) in this skill lists
  every setting and its options. It sets no values: nothing is assumed on the
  user's behalf.
- **Repo copy:** `.agents/pdlc-architecture/config.yaml` in the target repo.
  It applies only to that repo.

Rules:

1. At the start, read the repo copy. If it does not exist, create it by
   copying the sample unchanged (every value unset), and tell the user in one
   line where it is.
2. For each setting this run needs: if the repo copy has a value, use it and
   do not ask. If it is unset (`null`, empty, or missing), ask the user,
   listing the options from the sample. You may say which option you would
   pick and why, but never pick it silently.
3. Use the answer, and write it back into the repo copy under the same key,
   keeping the file's comments and layout. Tell the user in one line which
   settings were saved, so they know the next run will not ask again.
4. If the user states a new preference mid-run ("put specs in Confluence from
   now on"), update the repo copy the same way. An answer the user marks as a
   one-off ("just this time") is used but not saved.
5. Ask only for settings this run actually needs. If the destination is the
   repo, do not ask for Confluence settings.
6. A value that is not one of the listed options (or not a valid path, page,
   or folder) is treated as unset: say what was wrong and ask.
7. Never write secrets (tokens, passwords, API keys) into the YAML.
   Credentials come from connectors, CLIs that are already signed in, or
   environment variables.

If there is no repo yet (a greenfield idea), ask where the repo will be. If
there is none, keep the answers for this run only and say they were not saved.

## Length limits

The YAML sets `limits.max_words` and `limits.max_pages` for the architecture spec, plus
`limits.words_per_page` to turn words into an estimated page count. `0` means
no limit for that measure. Ask for them, like any other setting, before
drafting, because they decide how much detail fits.

- Count words in the body: everything except the template's HTML comments,
  the metadata table, and code blocks (diagrams are not counted). For pages, use the
  destination's own page count when it gives one; otherwise estimate as words
  divided by `words_per_page`, rounded up.
- If a draft is over a limit, tighten it before showing it: cut repetition,
  hedging, and background the reader does not need; prefer a table or a diagram to long prose. Keep every required
  section and every contract, acceptance criterion, and decision.
- If it still does not fit, show the user which sections are longest and ask
  whether to raise the limit, cut scope, or move detail to an appendix that
  the limit does not count (and say so in the document).
- Report the final word count and page estimate against each limit.

## Inputs

- What the user wants to build: the feature manifest or the PRD and PRFAQ
  from `pdlc-prd-prfaq`, another PRD, a feature file, an issue, a sentence, or
  a conversation. When a PRD exists, start from its requirements and its
  "Questions for architecture", and do not re-ask what it already answers. If there is nothing to start from, ask for a one-paragraph
  description before the interview.
- Optional: an existing codebase (the current repo), related docs or links,
  constraints the user already knows.

## Process

### 1. Load settings and context

Load settings as above. Read whatever the user pointed to. If a codebase
exists, explore it enough to know the current architecture, the stack, the
conventions, and the parts this work will touch. Do not ask the user what the
code already says.

### 2. Choose the template

Use the `template` setting. If it is unset, ask:

- `architecture`: [references/architecture-spec-template.md](references/architecture-spec-template.md).
  Full system design: components, data, interfaces, cross-cutting concerns,
  and a decision log. Best when the output feeds implementation directly.
- `rfc`: [references/rfc-template.md](references/rfc-template.md). A proposal
  written to be reviewed and debated: motivation, design, drawbacks,
  alternatives, prior art, sign-off. Best when others must agree first.
- `custom`: a template file the user supplies (`custom_template_path`). Read
  it and treat its headings as the sections to fill.

Choose before the interview, because the template decides what you must ask
about. Settle the length limits (see [Length limits](#length-limits)) at the
same time.

### 3. Grill: interview until every section is answered

Build a list of open decisions from the template's sections, the user's input,
and what the code makes necessary (a migration of saved data, a second client,
an auth boundary, a failure mode nobody mentioned). Then interview:

- **One question at a time.** Each question resolves one decision.
- **Give a recommended answer** with each question, and a one-line reason, so
  the user can just say yes.
- **Walk the tree in dependency order.** Settle decisions that other decisions
  hang on first (scope, users, data ownership, sync vs async) before the ones
  that depend on them.
- **Explore instead of asking** whenever the codebase, docs, or a quick search
  can answer. Say what you found in one line.
- **Push back** on vague answers ("it should be fast", "scalable"): ask for a
  number, a limit, or an example.
- **Track progress.** Every few questions, show which template sections are
  resolved, which are open, and roughly how many questions remain.
- **Stop** when every section is either answered or recorded as an explicit
  open question that the user agrees can stay open. If `interview.max_questions`
  is set and reached, stop and list what is still open.

Keep a decision log as you go: decision, options considered, choice,
reason. It goes into the spec.

### 4. Draft the spec

Fill the chosen template. Rules:

- Write only what the interview, the user's input, or the code supports. Mark
  inferences as assumptions.
- Use concrete names, numbers, and contracts. Diagrams as Mermaid where a
  diagram is clearer than prose.
- Keep the "Implementation hints" section (or the RFC's rollout section)
  concrete enough that `pdlc-implementation-specs` can split the work:
  natural boundaries, ordering constraints, risky parts worth isolating.
- Fill the spec's metadata block (feature slug, status `draft`, template,
  date).
- Apply the length limits.

Show the user a short summary of the draft (sections, key decisions, open
questions) and ask for changes before publishing.

### 5. Choose the destination and publish

Use `destination.type`. If unset, find out what is available:

- `repo`: always available. Path from `destination.repo.dir` and
  `destination.repo.filename`; ask for any that are unset.
- `confluence`, `google-docs`, `notion`, or `other`: offer only the ones
  with a connected MCP server or connector in this session (an Atlassian or
  Confluence connector, Google Drive, Notion, and so on). Name the ones that
  are not connected and say they can be connected later.

For an external destination:

- Read the target location settings (space and parent page, Drive folder,
  Notion parent). Ask for any that are unset, and check the location exists.
- Publishing is a write outside the repo, so show where it will go and get the
  user's yes before creating the page or doc. Updating a page this skill
  already created for the same feature also gets a yes.
- If `also_keep_repo_copy` is set to `true`, also write the Markdown to the
  repo path. If it is unset, ask.

After publishing, read the page or file back to confirm it exists and looks
right, and record its path or URL.

### 6. Record and hand off

Write or update the feature manifest (below) with the spec's location and
template. Then report:

- Where the spec is (path or URL), with its word count and pages against
  the limits.
- Key decisions in a few lines, and open questions.
- Settings saved to `.agents/pdlc-architecture/config.yaml` this run.
- Next step: `pdlc-implementation-specs` with this spec (or the manifest) as
  input.

## Feature manifest

One manifest per feature ties the PDLC chain together. Its folder comes from
the `manifest.dir` setting (for example `docs/pdlc/{feature}`, where
`{feature}` is the feature slug); ask if unset. File: `manifest.yaml`.

This skill writes:

```yaml
feature: <feature-slug>
title: <human title>
architecture_spec:
  template: architecture | rfc | custom
  location: repo | confluence | google-docs | notion | other
  ref: <repo path or URL>
  status: draft | approved
  words: <count>
  pages: <count or estimate>
  updated: <YYYY-MM-DD>
```

`pdlc-prd-prfaq` may already have written `prd_prfaq`;
`pdlc-implementation-specs` adds `implementation_specs`, and `pdlc-develop`
adds branches, worktrees, and PRs. Never delete another skill's section.

## Principles

- The interview is the work. A spec with unasked questions just moves the
  guessing to the implementer.
- Recommend, don't decide. Every choice that changes the product, a contract,
  or cost is the user's.
- The code outranks memory. Read it before asking about it.
- Settings come from the repo's YAML or from the user, never from a guess.

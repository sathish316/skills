# Overview

AI-SDLC skills and general-purpose skills that I use everyday.

# Install skill in a repo or globally

Install a specific skill from this repo

```sh
npx skills@latest add sathish316/skills --skill brainstorm-feature
```

Install all skills from this repo

```sh
npx skills@latest add sathish316/skills --skill '*'
```

# Usage

## For large features ([flowchart](docs/devskills-decision-tree-flowchart.md))

1. /write-prd
2. /prd-to-rfc (Optional if Tech design doc is needed)
3. /prd-to-issues
4. /issue-to-tasks (Optional if the issue is large enough to be broken down into tasks)
5. *code* each issue or task (Just prompt or use implement-* skills)
6. /code-simplify
7. /code-review
8. /final-review-and-create-pr

## For medium/small features ([flowchart](docs/devskills-workflow-flowchart.md))

1. /brainstorm-feature
2. /feature-to-rfc (Optional if Tech design doc is needed)
3. /feature-to-issues
4. /issue-to-tasks (Optional if the issue is large enough to be broken down into tasks)
5. *code* each issue or task (Just prompt or use implement-* skills)
6. /code-simplify
7. /code-review
8. /finish-work-*-and-create-pr (for each issue or task if needed) 
9. /apply-pr-comments (for each issue or task if needed)

(Steps marked in * are optional)

```mermaid
flowchart TD
    A[brainstorm-feature] --> B["feature-to-rfc*"]
    B --> C[feature-to-issues]
    C --> D["issue-to-tasks*"]
    D --> D1["markco-spec-feedback"]
    D1 --> E{implementation path}
    E --> F[implement-in-feature-branch]
    E --> G[implement-in-worktree]
    E --> H[implement-tasks-using-subagents]
    F --> I[code-simplify]
    G --> I
    H --> I
    I --> J[code-review]
    J --> L["finish-work-in-branch-and-create-pr*"]
    J --> M["finish-work-in-worktree-and-create-pr*"]
    L --> N["apply-pr-comments*"]
    M --> N
    N --> O([done])
```

## For medium/small features with OpenSpec and Plannotator flows ([flowchart](docs/devskills-workflow-flowchart.md))

1. /brainstorm-feature
2. /feature-to-rfc (Optional if Tech design doc is needed)
3. /feature-to-issues
4. For each issue, Spec and Implement:
    - /opsx:propose to create specs for a feature or issue
    - /plannotator-last to review specs created for feature or issue
    - /opsx:apply to implement a feature or issue
    - /opsx:sync and /opsx:archive to merge delta specs with overall specs and archive delta specs and todos
5. /code-simplify
6. /code-review
7. /finish-work-*-and-create-pr (for each issue or task if needed) 
8. /apply-pr-comments (for each issue or task if needed)

(Steps marked in * are optional)

If you prefe the simple 2-level hierarchy of feature -> changes, you can use the following flowchart:

```mermaid
flowchart TD
    A[brainstorm-feature or grill-me] --> AR["plannotator-*"]
    AR --> B["feature-to-rfc*"]
    B --> C[feature-to-changes]
    C --> D{for each change}
    D --> E["plannotator-*"]
    E --> G{"spec approved?"}
    G -- no --> E
    G -- yes --> H["opsx:apply"]
    H --> I["opsx:sync"]
    I --> J["opsx:archive"]
    J --> K[code-simplify]
    K --> L[code-review]
    L --> M["finish-work-*-and-create-pr*"]
    M --> N["apply-pr-comments*"]
    N --> O([done])
```

If you prefer the 3-level hierarchy of feature -> issues -> changes, you can use the following flowchart:

```mermaid
flowchart TD
    A[brainstorm-feature or grill-me] --> B["feature-to-rfc*"]
    B --> C[feature-to-issues]
    C --> D{for each issue}
    D --> E["opsx:propose"]
    E --> F["plannotator-last"]
    F --> G{"spec approved?"}
    G -- no --> E
    G -- yes --> H["opsx:apply"]
    H --> I["opsx:sync"]
    I --> J["opsx:archive"]
    J --> K[code-simplify]
    K --> L[code-review]
    L --> M["finish-work-*-and-create-pr*"]
    M --> N["apply-pr-comments*"]
    N --> O([done])
```


## For minor features

1. Just ask the agent to *code* the feature
2. /code-simplify
3. /code-review
4. /create-pr

## For features with the PDLC skills (spec to PR)

PDLC stands for product development lifecycle. Five skills take a feature from an idea to reviewed PRs rated by risk, working with the auto-* review skills below.

1. /pdlc-prd-prfaq (optional): interviews you grill-me style, starting from the customer, then writes an Amazon-style PRFAQ (press release plus FAQ, `references/prfaq-template.md`) and a PRD (`references/prd-template.md`), each kept within the word and page limits you set for the repo, and publishes them to the repo, Confluence, Google Docs, Notion, or another connected place.
1. /pdlc-architecture: interviews you one question at a time (in the style of [Matt Pocock's `grill-me`](https://github.com/mattpocock/skills/blob/main/skills/productivity/grill-me/SKILL.md)) until every section of the template is answered, then writes an architecture spec (`references/architecture-spec-template.md`) or an RFC (`references/rfc-template.md`, or your own template) and publishes it to the repo, Confluence, Google Docs, Notion, or another connected place.
1. /pdlc-implementation-specs: reads that spec (from the repo, Confluence, Google Docs and so on), proposes tasks with dependencies, confirms them with you, then writes one implementation spec per task (`references/implementation-spec-template.md`) to the repo, Confluence, Jira, GitHub Issues, or another connected place.
1. /pdlc-develop: run from Claude Code. Builds the task dependency graph, runs subagents wave by wave in dependency order, puts each task in a branch or a worktree, and pushes and opens draft, open, or stacked PRs on GitHub or Bitbucket.
1. /auto-pr-reviewer, /auto-qa, /auto-demo on each PR (pdlc-develop offers this hand-off).
1. /pdlc-pr-classifier: rates each PR low risk (ready to merge automatically), medium risk (ready to merge after a high-level review), or high risk (ready to merge after a detailed review), with the rules and evidence behind it, and says when a gate (CI, conflicts, QA, review) makes it not ready. Starts from a basic rule set (`references/base-rules.yaml`) that each repo extends in `.agents/pdlc-pr-classifier/rules.yaml`, and proposes rule changes when you disagree with a rating. It never merges; for low risk it labels and recommends, and turns on the host's auto-merge only if the repo's config opts in. Works on any PR, not only PDLC ones.

```mermaid
flowchart TD
    P["pdlc-prd-prfaq* (grill, then PRFAQ and PRD)"] --> A
    A["pdlc-architecture (grill, then architecture spec or RFC)"] --> B["pdlc-implementation-specs (tasks, dependencies, one spec per task)"]
    B --> C["pdlc-develop (subagents per wave, branch or worktree)"]
    C --> D["PRs: draft / open / stacked on GitHub or Bitbucket"]
    D --> E[auto-pr-reviewer]
    D --> F[auto-qa]
    D --> G[auto-demo]
    E --> H["pdlc-pr-classifier (low / medium / high risk)"]
    F --> H
    G --> H
```

The PDLC skills share a feature manifest (`manifest.yaml`, in a folder you choose) that records where the PRFAQ and PRD, the architecture spec, the task specs, the branches, the PRs and their risk ratings are, so each skill can pick up where the last one stopped and a rerun can resume.

### Per-repo settings

Each PDLC skill ships a `config.sample.yaml` that lists every setting with its options and sets no values, so nothing is assumed for you. On first use in a repo, the skill copies it to `.agents/<skill-name>/config.yaml` in that repo. After that:

- A setting with a value in the repo's file is used without asking.
- A setting that is unset is asked when a run needs it, and your answer is saved back into that repo's file, so the next run does not ask again.
- Tell the skill a new preference ("use worktrees from now on") and it updates the file; or edit the file yourself. Paths such as the spec folder or the Confluence parent page are yours to set per repo.
- The document-writing skills (pdlc-prd-prfaq, pdlc-architecture, pdlc-implementation-specs) also have length limits: `max_words` and `max_pages` per document, and `words_per_page` for estimating pages. A draft over a limit is tightened before you see it, and the final counts are reported.
- Credentials never go in these files.

## Standalone skills

1. pr-reviewer

Review remote github/bitbucket PR and post comment

2. project-scrum

Hierarchically rolls up project status from OpenSpec specs → tasks → issues → features → plans into a single color-coded scrum report. Run `/project-scrum` when you want an instant snapshot of where every layer stands — what shipped, what's in flight, and what's blocked — without opening a single planning file.

3. grill-me

Get relentlessly interviewed about a plan or design until every branch of the decision tree is resolved. Source: `resources/mattpocock-skills/grill-me/SKILL.md`, from [Matt Pocock's `grill-me` skill](https://github.com/mattpocock/skills/blob/main/skills/productivity/grill-me/SKILL.md).

4. auto-pr-reviewer

Fresh-eyes GitHub PR review that reads the diff plus connected code and tests, checks correctness → safety → load → tests → speed → leanness, and posts one COMMENT review with inline findings, each backed by a concrete failing case. Loads and evolves repo learnings in `.agents/auto-pr-reviewer/LEARNINGS.md`, carries rejected findings forward instead of re-reporting them, and never approves or merges unless explicitly asked. Inspired by DietrichGebert/ponytail's `ponytail-review` (MIT), rewritten and extended.

5. auto-qa

Derives a test plan from a PR's diff, linked issue, and acceptance criteria, actually runs the relevant tests and exercises the changed behaviour (CLI/API/browser), and records honest pass/fail/blocked/not-tested results in the PR description's QA section between `<!-- auto-qa:start -->` / `<!-- auto-qa:end -->` markers, preserving the rest of the body.

6. auto-demo

Captures the real running app for a PR — screenshots (before/after) for static UI changes, short video/GIF for flows, real terminal output for CLI/API changes, or a step-by-step text walkthrough when asked for or when media can't be captured — hosts the media so it renders in the PR body, and updates the Demo section between `<!-- auto-demo:start -->` / `<!-- auto-demo:end -->` markers, with alt text, captions, and honest labelling of fixture/simulated captures.

Together, auto-pr-reviewer (judge the code), auto-qa (prove it works), and auto-demo (show it working) cover the review side of a PR; each writes only its own marker-delimited section or review, so they compose without clobbering each other.

# Resources

Other similar skills resources:
* https://github.com/addyosmani/agent-skills
* https://github.com/mattpocock/skills
* https://github.com/maiobarbero/my-ai-workflow
* https://github.com/obra/superpowers
* https://github.com/garrytan/gstack

# Skill-specific docs

## Codewiki skill

Install codewiki skills in a repo:

```sh
npx skills@latest add sathish316/skills --skill codewiki
npx skills@latest add sathish316/skills --skill codewiki-viewer
```

Ask your Coding agent to generate and serve Codewiki

```
Use codewiki skill to generate comprehensive documentation for this repo.
```

```
Use codewiki-viewer skill to serve html documentation
```

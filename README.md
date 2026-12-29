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

PDLC stands for product development lifecycle. Three skills take a feature from an idea to PRs, and hand each PR to the pdlc-pr-reviewer, pdlc-qa and pdlc-demo review skills below. Run them in this order and pass each one's output (a path or URL) to the next.

1. /pdlc-architecture: interviews you one question at a time (in the style of [Matt Pocock's `grill-me`](https://github.com/mattpocock/skills/blob/main/skills/productivity/grill-me/SKILL.md)) until every section of the template is answered, then writes an architecture spec (`references/architecture-spec-template.md`) or an RFC (`references/rfc-template.md`, or your own template) and publishes it to the repo, Confluence, Google Docs, Notion, or another connected place, private to you if you ask.
1. /pdlc-implementation-specs: reads that spec (from the repo, Confluence, Google Docs and so on), proposes tasks with dependencies, confirms them with you, then writes one implementation spec per task (`references/implementation-spec-template.md`) to the repo, Confluence, Jira, GitHub Issues, or another connected place.
1. /pdlc-develop: run from Claude Code with the architecture spec and the implementation specs. Builds the task dependency graph, runs subagents wave by wave in dependency order, puts each task in a branch or a worktree, and pushes and opens draft, open, or stacked PRs on GitHub or Bitbucket.
1. /pdlc-pr-reviewer, /pdlc-qa, /pdlc-demo on each PR (pdlc-develop offers this hand-off).

```mermaid
flowchart TD
    A["pdlc-architecture (grill, then architecture spec or RFC)"] --> B["pdlc-implementation-specs (tasks, dependencies, one spec per task)"]
    B --> C["pdlc-develop (subagents per wave, branch or worktree)"]
    C --> D["PRs: draft / open / stacked on GitHub or Bitbucket"]
    D --> E[pdlc-pr-reviewer]
    D --> F[pdlc-qa]
    D --> G[pdlc-demo]
```

### Per-repo settings

Each PDLC skill ships a `config.sample.yaml` that lists every setting with its options and sets no values, so nothing is assumed for you. On first use in a repo, the skill adds those keys, unset, to that repo's `.agents/skills.yaml` under `config:` then `<skill-name>:` (the repo config), leaving the rest of the file, such as its list of agent skills, alone. Keeping settings out of the skill's own folder lets the skill be a symlink into a pinned submodule while the settings are committed with the repo. After that:

- A setting with a value in the repo config is used without asking.
- A setting that is unset is asked when a run needs it, and your answer is saved back into the repo config, so the next run does not ask again.
- Tell the skill a new preference ("use worktrees from now on") and it updates the repo config; or edit it yourself. Paths such as the spec folder or the Confluence parent page are yours to set per repo.
- pdlc-architecture and pdlc-implementation-specs also have length limits: `max_words` and `max_pages` per document. A draft over a limit is tightened before you see it (with the `technical-writing` and `unslop` skills if installed), and the final counts are reported.
- Credentials never go in this file.

## Standalone skills

1. pr-reviewer

Review remote github/bitbucket PR and post comment

2. project-scrum

Hierarchically rolls up project status from OpenSpec specs → tasks → issues → features → plans into a single color-coded scrum report. Run `/project-scrum` when you want an instant snapshot of where every layer stands — what shipped, what's in flight, and what's blocked — without opening a single planning file.

3. grill-me

Get relentlessly interviewed about a plan or design until every branch of the decision tree is resolved. Source: `resources/mattpocock-skills/grill-me/SKILL.md`, from [Matt Pocock's `grill-me` skill](https://github.com/mattpocock/skills/blob/main/skills/productivity/grill-me/SKILL.md).

4. pdlc-pr-reviewer

Fresh-eyes GitHub or Bitbucket PR review that reads the diff plus connected code and tests, checks correctness → safety → load → tests → speed → leanness, and posts one consolidated summary comment plus an inline comment for each finding, each backed by a concrete failing case. On Bitbucket it uses the Atlassian `twg` CLI or Atlassian connector. Loads and evolves repo learnings in `.agents/pdlc-pr-reviewer/LEARNINGS.md`, carries rejected findings forward instead of re-reporting them, and never approves or merges unless explicitly asked. Inspired by DietrichGebert/ponytail's `ponytail-review` (MIT), rewritten and extended.

5. pdlc-qa

Derives a test plan from a PR's diff, linked issue, and acceptance criteria, actually runs the relevant tests and exercises the changed behaviour (CLI/API/browser), and records honest pass/fail/blocked/not-tested results in the PR description's QA section between `<!-- pdlc-qa:start -->` / `<!-- pdlc-qa:end -->` markers, preserving the rest of the body.

6. pdlc-demo

Captures the real running app for a PR — screenshots (before/after) for static UI changes, short video/GIF for flows, real terminal output for CLI/API changes, a step-by-step text walkthrough when asked for or when media can't be captured, or a ~60-second narrated video with slides and a TTS voiceover (Kokoro if available) for Loom or YouTube when asked — hosts the media so it renders in the PR body (or on Loom, YouTube, Google Drive, Dropbox or Atlassian when asked), and appends a Demo section to the PR description while keeping the rest, with alt text, captions, and honest labelling of fixture/simulated captures.

Together, pdlc-pr-reviewer (judge the code), pdlc-qa (prove it works), and pdlc-demo (show it working) cover the review side of a PR; each writes only its own review or PR-description section and keeps the rest, so they compose without clobbering each other.

7. trunk-based-multirole-development

Runs a project with separate agent roles (product manager, engineer, QA, code reviewer, and an optional architect) that build straight on the trunk and pass each card on through an issue board, while you make the final call. The rules are the same for any project, and the specifics sit in `resources/`: one file per role, plus Trello and Jira, GitHub and Bitbucket, and the runtimes Claude Duet, Claude Projects, Grok Build Projects, ChatGPT Dots, Rex and the Herdr App. `memory/` is where roles keep what they learn, per role and per project. It ships empty, and updating the skill wipes it, so read its README first. Add a file to support another tool, such as Linear. Settings live in `.agents/skills.yaml` as described above.

8. branch-based-multirole-development

The same roles, board, tools and runtimes as trunk-based-multirole-development, but nothing goes straight to `main`, `develop` or trunk. Each card gets its own feature branch. The engineer opens its pull request, every handoff after that carries the link, the code reviewer comments inline on it, and you merge. When a second feature starts while one is in flight, the engineer asks you first and proposes a worktree, made with [Worktrunk](https://worktrunk.dev) (`wt`) by default.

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

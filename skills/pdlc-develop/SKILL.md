---
name: pdlc-develop
description: >-
  Third step of the PDLC (product development lifecycle) chain, run from Claude Code. Use when the user has an architecture spec and implementation specs (from pdlc-architecture and pdlc-implementation-specs, in the repo, Confluence, Jira, or elsewhere) and wants them turned into working code, e.g. "pdlc develop", "build these implementation specs". Builds the dependency graph, runs subagents wave by wave in dependency order, puts each task in a branch or a worktree as the user chooses, and pushes and opens draft, open, or stacked PRs on GitHub or Bitbucket as configured. Reads per-repo settings from .agents/pdlc-develop/config.yaml and asks for anything unset. Hands each PR to auto-pr-reviewer, auto-qa and auto-demo.
---

# PDLC Develop

Take one architecture spec and its implementation specs and turn them into
working, verified code: one branch or worktree per task, built by subagents in
dependency order, pushed and opened as PRs the way the user wants.

This skill assumes it runs in **Claude Code**, where it can start subagents
(the Agent / Task tool). If subagents are not available, it runs the same plan
one task at a time and says so.

## Where this fits

```text
pdlc-prd-prfaq  ->  pdlc-architecture  ->  pdlc-implementation-specs  ->  pdlc-develop  ->  auto-pr-reviewer / auto-qa / auto-demo  ->  pdlc-pr-classifier
(PRFAQ + PRD,       (architecture spec)    (tasks + implementation specs)  (branches, worktrees, PRs)   (review, prove, show each PR)              (low / medium / high risk)
 optional)
```

It builds on the scheduling approach of `implement-tasks-using-subagents` in
this repo, adding the PDLC manifest, per-repo settings, and PR creation.

## Settings (per-repo YAML)

Settings live in the repo being built, so each repo can have its own
preferences.

- **Sample:** [`config.sample.yaml`](config.sample.yaml) in this skill lists
  every setting and its options. It sets no values: nothing is assumed on the
  user's behalf.
- **Repo copy:** `.agents/pdlc-develop/config.yaml` in the target repo. It
  applies only to that repo.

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
   settings were saved.
4. If the user states a new preference mid-run ("use worktrees from now on"),
   update the repo copy the same way. An answer marked as a one-off ("just for
   this feature") is used but not saved.
5. Ask only for settings this run needs. If `pr.mode` is `none`, do not ask
   about PR provider details.
6. Ask all the unset settings the run needs **in one round, before any
   subagent starts**, so the build is not interrupted later.
7. A value that is not one of the listed options is treated as unset: say what
   was wrong and ask.
8. Never write secrets into the YAML. Git hosts are reached through signed-in
   CLIs (`gh`), connectors, or environment variables.

## Inputs

- The feature manifest (`<manifest dir>/manifest.yaml`) from the earlier PDLC
  skills. Preferred, because it lists every task, its dependencies, and where
  each spec lives.
- Or: an architecture spec plus a folder or list of implementation specs, a
  Confluence parent page, or a Jira epic. Read external specs through the
  matching connector; if it is not connected, say so and ask the user to
  connect it or paste the specs.

## Process

### 1. Load settings, specs, and the repo state

Load settings as above. Read the architecture spec and every implementation
spec. For each task record: ID, title, type (AFK/HITL), depends on, owned
files, acceptance criteria, verification commands, QA and demo notes.

Check the repo: current branch, uncommitted changes, the base branch
(`branch.base` setting, or ask; offer the repo's default branch as one
option), and that the git host remote exists. If the working tree is dirty,
stop and ask what to do with the changes. Never stash or discard them on your
own.

Skip tasks the manifest already marks `done`. For tasks marked `in-progress`
with an existing branch, ask whether to resume, restart, or skip.

### 2. Build the dependency graph and waves

- Build the graph from `depends_on`. Stop and report if there is a cycle or a
  dependency on a task that does not exist.
- Wave 1 is every task with no unfinished dependency. Each later wave is the
  tasks whose dependencies are all in earlier waves.
- Inside a wave, tasks that own the same files, share a migration, or change
  the same contract run one after another, not in parallel.
- Cap parallel subagents at `execution.max_parallel_subagents`.

### 3. Settle how to build and ship (one round of questions)

Collect every setting below that is unset, and ask them together:

- **Isolation** (`isolation`): `branch` (one branch per task, worked on in
  turn in this checkout) or `worktree` (one git worktree per task, so tasks in
  a wave really run in parallel). Worktrees are the safer choice for parallel
  waves; with `branch`, parallel tasks still each get their own branch but run
  one at a time.
- **Worktree location** (`worktree.dir`), if isolation is `worktree`.
- **Branch naming** (`branch.name_pattern`).
- **Git host** (`vcs.provider`): `github`, `bitbucket`, or `none` (local
  branches only, no push).
- **PR mode** (`pr.mode`): `none` (push only, or not even push if the provider
  is `none`), `draft`, or `open` (ready for review).
- **PR strategy** (`pr.strategy`):
  - `independent`: every task's branch starts from the base branch and its PR
    targets the base branch. A task that depends on another cannot start
    until that one is merged, unless the user allows stacking for that part.
  - `stacked`: a task's branch starts from its dependency's branch, and its PR
    targets that branch, so the chain can be reviewed in order before anything
    merges.
- **Stack tool** (`pr.stack_tool`), if stacked: plain `git` with the host's
  CLI, or a tool the user already uses (Graphite, git-town, spr).
- **Wave continuation** (`execution.auto_continue_waves`): start the next
  wave on its own when the current one passes, or ask each time.
- **Hand-off** (`handoff.*`): whether to run `auto-pr-reviewer`, `auto-qa`,
  and `auto-demo` on each PR.

Then show the plan and get the user's yes before starting:

- Waves, with the tasks in each, what runs in parallel, and why anything is
  serialized.
- For each task: branch name, worktree path (if any), base branch, and PR
  target.
- What will be pushed and which PRs will be created, as draft or open.

### 4. Run each wave with subagents

For each task in the wave:

1. Create its branch (and worktree, if used) from the right base:
   - `independent`: the base branch.
   - `stacked`, one dependency: the dependency's branch, at its latest
     verified commit.
   - `stacked`, several dependencies: the dependency branch that is last in
     dependency order, with the other dependency branches merged in. If that
     merge conflicts, stop and ask.
2. Start one subagent with the brief in
   [references/subagent-brief.md](references/subagent-brief.md), filled in:
   the implementation spec, the relevant architecture spec sections, the
   branch or worktree, owned files, files it must not touch, verification
   commands, and the report it must return.
3. HITL tasks: the subagent works up to the gate named in the spec, stops,
   and reports the question. Ask the user, then continue that task with their
   answer.

When a subagent finishes, check its work yourself before marking the task
done:

- The diff stays inside the files it owns (or the report explains why not).
- The spec's verification commands pass when you run them in that branch or
  worktree.
- Each acceptance criterion has a test or a stated manual check.
- Commits reference the task ID.

If a task fails or is blocked, stop every task that depends on it, keep the
others going, and ask the user whether to fix, retry, skip, or replan. Never
start dependent work on top of a failing task unless the user accepts the
risk for that task.

### 5. Push and open PRs

When a task passes and `pr.mode` is not `none`:

- Push its branch. If `confirm_before_push` is `true`, or unset and not yet
  answered, ask before the first push of the run.
- Create the PR with the body from
  [references/pr-body-template.md](references/pr-body-template.md): links to
  the architecture spec and implementation spec, what changed, verification
  results, and the dependency and stack position.
- **GitHub**: `gh pr create --base <target> --head <branch>`, with `--draft`
  when `pr.mode` is `draft`. Add reviewers and labels from settings.
- **Bitbucket**: use a connected Bitbucket MCP server or CLI if there is one;
  otherwise the REST API (`POST /2.0/repositories/{workspace}/{repo_slug}/pullrequests`
  for Bitbucket Cloud, or the Data Center/Server API at `vcs.bitbucket.server_url`),
  with credentials from the environment. For draft PRs, use the host's draft
  flag where the Bitbucket version supports it; if it is rejected, open it
  with a `Draft:` title prefix and tell the user.
- **Stacked PRs**: target the dependency's branch, list the whole stack in
  each PR body in order, and when a lower PR merges, retarget the next one to
  its new base (or let the stack tool do it).

Read each PR back after creating it and record its URL. Never merge or approve
a PR; that stays with the user and their reviewers.

### 6. Update the manifest

After each task, update the feature manifest so a rerun can resume:

```yaml
develop:
  isolation: branch | worktree
  pr_mode: none | draft | open
  pr_strategy: independent | stacked
  tasks:
    T01:
      status: done | in-progress | blocked | skipped
      branch: <branch>
      worktree: <path or null>
      base: <branch the work started from>
      pr: <URL or null>
      verified: <commands run and result>
```

Keep the other skills' sections as they are. If the specs live in Jira or
GitHub Issues and the user agrees, add the PR link to each issue.

### 7. Hand off to review, QA, and demo

For each PR, follow the `handoff` settings:

- `auto-pr-reviewer`: a fresh review of the PR. It is GitHub-first; for
  Bitbucket PRs use `pr-reviewer` instead.
- `auto-qa`: runs the tests and the spec's **QA notes** and writes results to
  the PR's QA section.
- `auto-demo`: captures what the spec's **Demo notes** describe and writes the
  PR's Demo section.

Then, if `handoff.pdlc_pr_classifier` says so, run `pdlc-pr-classifier` on
each PR to rate it low, medium, or high risk, using the review and QA results
as signals.

For stacked PRs, run them bottom of the stack first. These skills each own
their own section of the PR body, so they can run in any combination.

### 8. Report

- Tasks done, blocked, and skipped, by wave.
- Branches, worktrees, and PRs (with links and draft/open state).
- Verification results per task.
- What still needs the user: HITL answers, failed tasks, PRs to review and
  merge, and the merge order for a stack.
- Settings saved to `.agents/pdlc-develop/config.yaml` this run.

## Principles

- Dependency order beats speed. Never build on unverified work.
- Each subagent gets one task, clear ownership, and a definite report.
- How work is isolated and shipped is the user's choice, recorded per repo.
- Push and PR creation are visible to others; merging and approving never
  happen here.

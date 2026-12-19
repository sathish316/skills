---
name: github-identify-done-duplicate-lowvalue-highvalue-issues-from-repos
description: Triage open GitHub issues across a user's repositories into four categories - done (already implemented), duplicate (overlaps another issue), low value, and high value - and list picks per repo with links and a one-line reason. Use when the user asks to clean up, triage, or prune GitHub issues across their repos, find issues that are already done, duplicated, or not worth doing, or find the issues most worth doing next. "Cleanup" means done + duplicate + low value; high value runs only when asked.
labels:
  - github
  - issues
  - triage
  - cleanup
metadata:
  version: 0.1.0
---

# GitHub Issue Triage: Done, Duplicate, Low Value, High Value

Read-only review of open issues across a user's GitHub repos. Never close, label, comment on, or edit an issue. The user reads the list and decides what to do.

## Categories (run only what is asked)

| Ask | Categories run |
| --- | --- |
| "cleanup" / "clean up my issues" | done + duplicate + low value |
| "done" / "already implemented" | done |
| "duplicates" / "overlapping" | duplicate |
| "low value" / "least valuable" | low value |
| "high value" / "what should I work on next" | high value |

Never run high value as part of cleanup. If the ask is ambiguous, default to cleanup.

## 1. Find repos with open issues

- Search the user's open issues across all repos in one call, e.g. `gh api -X GET search/issues -f q='user:<owner> is:issue is:open' -f per_page=100` (page with `page=N`). This excludes PRs; repo `open_issues_count` does not.
- Group by repo. Skip repos with zero open issues without mentioning them.
- For each remaining repo, read every open issue: title, body, labels, comments, created/updated dates, linked issues.

## 2. Gather evidence

- Clone each repo shallow (private repos need read access) and look at the code, README, docs, and recent commits (`git log --oneline -200`, `git log -S '<keyword>'`).
- Also read in-repo planning notes (sprint notes, backlog files, CHANGELOG) - the owner often already flags issues as done or overlapping there.
- Every "done" claim must point to concrete code, a file, or a commit. If you can't confirm it, don't call it done.

## 3. Classify

**Done** - the issue's ask is already implemented. Cite the file, command, or commit (with date when useful). Partly done counts only when the remainder is trivial; say "partly done" and what's missing.

**Duplicate** - covered by another open issue, split into other issues, or repeats another issue's scope through a different channel. Name the issue(s) it overlaps (`overlaps #19`, `duplicates #22`, `split into #21/#22/#32`).

**Low value** - any of:
- no description, vague, or no clear end point ("make X better", "continuously enrich ...")
- superseded or made unnecessary by a later change
- a question or discussion from another user, not a task
- on a repo dormant for years (say so once per repo)
- the existing behaviour already covers most of the need

Keep real bugs and concrete feature requests out of low value, even if old. Don't pick issues the owner explicitly deferred on purpose.

**High value** - open issues most worth doing next. Rank by:
- impact: unblocks other issues (count references and `blocked by` links), fixes a real bug users hit, or completes a half-built feature
- alignment: matches the repo's README goals, roadmap, or the user's stated priorities
- effort: clear scope and acceptance criteria; small-to-medium size; code entry points identifiable
- freshness: recently created or discussed, repo still active
- signal: owner labels (`priority`, `next`), reactions, comments, mentions in code TODOs or planning notes

Skip anything that is done, duplicate, or low value. For each pick give the reason plus a first step (file or module to touch).

## 4. Report

- Up to 5 picks per repo per category, grouped by repo, then category when more than one runs.
- One line each: `**#N short title:** reason. <issue URL>`
- Note repo-wide context once in the repo heading (e.g. "no changes since 2012", "planning notes already flag both").
- If a repo has nothing that fits, say so in one line. Never force-fit picks to reach 5.
- End with a short list of repos with open issues where nothing was picked, and why.

## Follow-up rounds

When asked for "N more", exclude every issue already listed, keep the same criteria, and say plainly that later picks are weaker (overlaps, partly done, vague) rather than fully done.

## Afterwards

Only act on issues the user names. Closing, commenting, or relabeling is a separate step that needs their explicit go-ahead per issue.

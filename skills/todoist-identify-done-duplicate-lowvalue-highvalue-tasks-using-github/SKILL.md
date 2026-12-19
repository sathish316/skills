---
name: todoist-identify-done-duplicate-lowvalue-highvalue-tasks-using-github
description: Review Todoist projects (e.g. everything under a parent like Sideprojects) against their GitHub repos and classify open tasks as done (already implemented), duplicate, low value, or high value. Use when the user asks to clean up, triage, prune, or prioritise Todoist tasks for side projects or code projects, or to map Todoist projects to GitHub repos.
---

# Todoist tasks vs GitHub: done, duplicate, low value, high value

Read-only review. Never complete, delete, move or edit Todoist tasks, and never change a repo. Report picks with links; the user decides.

## Categories (run only what is asked)

| Category | Meaning | Evidence needed |
|---|---|---|
| **done** | Already implemented | Commit, merged PR, file or feature on the default branch (or an open PR with green CI, marked as such) |
| **duplicate** | Same intent as another open task, or already captured in a GitHub issue/PR | Both task links (or task + issue link); say which one to keep |
| **lowvalue** | Superseded, obsolete, vague, tied to a dropped approach/repo, or tiny payoff for the effort | One-line reason grounded in repo state or the task text |
| **highvalue** | Not built yet and worth doing next | Unblocks other tasks, fits the repo's current direction (recent commits/open PRs), small-to-medium effort for big payoff, or user-facing gap |

- "cleanup" = **done + duplicate + lowvalue**. It never includes highvalue.
- "highvalue" only when asked explicitly. Rank picks; for each give why now, rough effort, and what it unblocks.

## Workflow

1. **List projects.** Find the parent project in Todoist and all child projects. Fetch all open tasks (e.g. filter `##<Parent>`), including descriptions and subtasks. Note empty lists.
2. **Map projects to repos.** Match by name, task text, and the user's GitHub repos (`gh repo list <user>`). A project may map to several repos (renames, split apps, harnesses, frameworks). If there is no clear match, say "no clear repo" and skip it. Never guess.
3. **Gather repo evidence.** Clone (shallow is fine) each mapped repo. Check default-branch history, README/docs, directory layout, open and merged PRs, CI status, and recent activity. Grep for the feature names used in tasks.
4. **Classify.** For the requested categories, pick N tasks per project (default 5; the user may ask for more). Don't pad with weak picks: if a list has fewer good candidates, say so. In later rounds, tasks the user left open from earlier picks were kept on purpose. Don't re-suggest them.
5. **Report** per project:
   - Project → repo(s), or "no clear repo"
   - Each pick: task title, category, one-line evidence (commit SHA / PR # / file path), and the Todoist link `https://app.todoist.com/app/task/<task_id>`
   - Totals at the top: lists mapped, lists with no clear repo, empty lists, picks per category
6. **Stop and wait.** The user processes the list in Todoist and comes back with what next (another round, a different category, or add tasks).

## Notes

- Keep short working notes (projects, repo mapping, evidence, rounds) so a later round doesn't redo the mapping.
- Adding tasks the user dictates goes into the inbox project they name, with details in the description.

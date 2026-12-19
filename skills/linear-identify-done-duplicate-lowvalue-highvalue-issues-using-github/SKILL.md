---
name: linear-identify-done-duplicate-lowvalue-highvalue-issues-using-github
description: Map Linear projects to GitHub repos, then find Linear issues that are already done in code, duplicates, low value, or (only when asked) high value. Use when the user wants to clean up, triage, or prioritise a Linear workspace, asks which issues are done/duplicate/stale, or asks for the highest-value issues per project.
---

# Linear: identify done, duplicate, low-value and high-value issues using GitHub

Read-only review of a Linear workspace, grounded in GitHub. Produces numbered lists the user acts on. Never change, close, archive or comment on Linear issues unless the user names the issues and the action.

## Categories (run only what is asked)

| Category | Meaning |
|---|---|
| **done** | Implemented in code but still open in Linear |
| **duplicate** | Repeats another issue, or is covered by a newer/broader issue |
| **lowvalue** | Vague placeholder, superseded plan, abandoned direction, or a catch-all with no detail |
| **highvalue** | Open work that moves the project's goal most (see below) |

- **cleanup** = done + duplicate + lowvalue. It never includes highvalue.
- **highvalue** runs only when the user asks for it by name.
- If the user names one category, run only that one.

## Step 1: Map Linear projects to GitHub repos

1. List all Linear projects and their issues.
2. Collect evidence per project: PR/commit attachments on issues, GitHub URLs in descriptions or comments, issue titles naming a repo, and repo names that match project or app names.
3. Classify each project:
   - **Clear**: linked PRs/URLs point to the repo(s).
   - **Best guess**: names match but nothing links. Ask the user to confirm.
   - **None**: no evidence. Ask the user.
4. Present one numbered list of projects needing help (best guesses first, then no-repo projects, then empty projects) so the user can reply like `1 yes, 4 repo-x, 7 none, skip 9-12`.
5. Don't guess. Accept the user's mapping as given, including app aliases (e.g. "Joules = app-donelist") and per-issue routing (specific issues to app repos, broad ones to umbrella repos). If a line of their reply looks copy-pasted or inconsistent, state your reading in the report instead of stopping.
6. Skip projects the user says to skip and projects already reviewed.

## Step 2: Find candidates per mapped project

Use GitHub when available (`gh` CLI or GitHub connector). Without it, say so up front and mark code-based picks as "likely" guesses from Linear alone.

**done** signals:
- Linked PR merged, or a commit/PR in the mapped repo references the issue key or matches its title.
- The feature, command, file or module the issue describes exists in the repo.
- Sibling issues for the same feature are Done (e.g. the variant for another agent/provider is Done).
- The repo the issue asks to create already exists.
- The issue was copied from a GitHub issue that is now closed.

**duplicate** signals:
- Same or near-same title/intent as another issue (across projects too).
- Covered by a Done issue or by a broader In Progress issue.
- Same template task repeated across projects (e.g. "X using megaprompt" in three projects).
- Several tickets for the same deployment/hosting goal.

**lowvalue** signals:
- Title with an unfilled placeholder (`{agent}`), a bare name, or two-word idea with no description.
- Empty catch-all ("misc apps").
- Plans under an old product name or an abandoned direction that later issues never mention.
- Tools or backends later work no longer uses.
- Versions superseded by a newer repo (v1.x when a v2 repo exists).
- Self-described optional ("because why not").
- Issues that don't belong to the project (flag as possibly misfiled instead of low value).

## Step 3 (only when asked): highvalue

Pick up to 5 open issues per mapped project that would move the project forward most. Rank by:
1. Unblocks other work: has dependents, sub-issues, or is a prerequisite for a milestone.
2. On the critical path to a usable release of the repo (core feature, install, auth, hosting the user has committed to).
3. Recent activity or user comments showing intent; In Progress items close to done (open PR, partial commits).
4. Fills a gap the code shows (TODOs, missing tests, broken flows) that an issue already tracks.
5. Small effort relative to impact.

Exclude anything already in done/duplicate/lowvalue. Give one sentence on why it matters and what it unblocks.

## Output

- Group by project, using the user's project numbers; number items `project.item` (e.g. `3.2`).
- Up to 5 per project per category. If fewer qualify, list fewer and say so; don't pad.
- Each line: `[KEY](linear url)`: one plain sentence on why, naming the related issue(s). Group near-identical siblings on one line ("with TES-173 and TES-174").
- Label each item's category when running more than one.
- End with how to reply: e.g. `close 1.3, 3.1` or `merge 6.1 into PSP-305`.
- State that nothing was changed and whether GitHub was checked.

## Acting on the user's reply

Only after the user names items and an action: update those issues exactly (close as done, mark duplicate of X, cancel, move project). Confirm per batch what changed, with links.

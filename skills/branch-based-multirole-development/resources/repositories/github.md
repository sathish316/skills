# Repository: GitHub

Commit link: `https://github.com/<owner>/<repo>/commit/<sha>`

## Work on a feature branch

Plain `git`, the same on any host. `SHOP-8` stands for the card's key.

```bash
BASE=develop   # the base branch from the settings

# Engineer: start
git fetch origin && git switch -c SHOP-8-saved-carts --no-track origin/$BASE

# Engineer: for each step, after running the project's checks
git commit -m "SHOP-8: Add saved carts" -m "<card link>"
git push -u origin HEAD

# Engineer: bring the branch up to date
git fetch origin && git merge origin/$BASE

# QA and reviewer: look at one exact commit, without a local branch
git fetch origin && git checkout --detach <sha>
```

`--no-track` matters. Without it, the new branch follows the base branch, and a plain `git push` may aim there. Never add `--force` once QA has the branch.

For a second feature in flight, create the branch with [Worktrunk](worktrees.md) instead of `git switch`.

## Read what a card changes

```bash
git branch -r --list 'origin/SHOP-8-*'                          # find the branch by key
git log --oneline --reverse origin/$BASE..origin/<branch>       # its commits
git diff origin/$BASE...origin/<branch>                         # its whole change, three dots
git log <branch point>..origin/$BASE -- <paths>                 # what the base changed meanwhile
```

`git merge-base origin/$BASE origin/<branch>` gives the branch point. Keep the dash in the branch search, or `SHOP-8` also finds `SHOP-80`. In a shallow clone, run `git fetch --unshallow` first.

## CLI: `gh`

```bash
gh pr create --base $BASE --head <branch> --title "SHOP-8: Saved carts" --body "<card link>"
gh pr checks <number>                                   # every check on the pull request
gh run list --branch <branch> --commit <sha>            # Actions runs for a commit
gh run view <run id> --log-failed                       # why one failed
gh api repos/<owner>/<repo>/commits/<sha>/check-runs    # every check, not only Actions
```

Sign in with `gh auth login`. Some cloud sandboxes allow only `gh api`, so fall back to that form when another command is refused.

## MCP connector: GitHub MCP server

For a session with no clone or no `gh`:

| Need | Tool |
| --- | --- |
| Find the branch by key | `list_branches` |
| Open the pull request | `create_pull_request`, with the base branch set |
| Read its changes and checks | `pull_request_read` |
| Read a commit and its diff | `list_commits` on the branch, then `get_commit` |
| Read a file at a commit | `get_file_contents` |
| Why a check failed | `actions_list`, `actions_get`, `get_job_logs` (needs the `actions` toolset) |

The connector can also write with `push_files`, but the engineer should use a clone, because the checks have to run before the push.

## Good to know

- Suggest a branch rule on the base branch that requires a pull request. It holds every role to this flow, whatever its brief says.
- `gh pr create` targets the repo's default branch when `--base` is missing. Always set it.
- Merging in the pull request can delete the remote branch, if the repo has that setting on.
- Roles other than the engineer need read access only, unless memory files are committed. Then they need to push those.

Source, read December 29, 2026: [github/github-mcp-server](https://github.com/github/github-mcp-server).

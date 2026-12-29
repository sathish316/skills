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
gh pr list --head <branch> --json number,url,baseRefName     # the link, if it is open already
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
| Find the pull request of a branch | `list_pull_requests`, with `head` |
| Read its changes, checks and comments | `pull_request_read` |
| Read a commit and its diff | `list_commits` on the branch, then `get_commit` |
| Read a file at a commit | `get_file_contents` |
| Why a check failed | `actions_list`, `actions_get`, `get_job_logs` (needs the `actions` toolset) |

The connector can also write with `push_files`, but the engineer should use a clone, because the checks have to run before the push.

## Post an inline review

One review holds the summary and all inline comments. With `gh`, write it to a file, then post it once:

```json
{
  "commit_id": "<the commit you reviewed, in full>",
  "event": "COMMENT",
  "body": "<the summary>",
  "comments": [
    {"path": "src/cart.ts", "line": 42, "side": "RIGHT", "body": "**1. Must fix: ...**"},
    {"path": "src/api.ts", "start_line": 10, "start_side": "RIGHT", "line": 14, "side": "RIGHT", "body": "**2. Should fix: ...**"}
  ]
}
```

```bash
gh api repos/<owner>/<repo>/pulls/<number>/reviews --method POST --input review.json --jq .html_url
```

- `line` is the line number in the file, not a position in the diff. `RIGHT` is the new version. Use `LEFT` for a line that was removed.
- Always send `event`. Without it, the review stays a draft that nobody else sees.
- If one line isn't part of the diff, GitHub refuses the whole review and nothing is posted. Move that finding to the summary and send it again.
- GitHub doesn't let an account approve its own pull request. Roles often share one account, which is one more reason to post as `COMMENT`.

With the MCP connector:

1. `pull_request_review_write` with method `create` and no `event`, which starts a pending review.
2. `add_comment_to_pending_review` for each finding, with `path`, `line`, `side` and `subjectType` `LINE`.
3. `pull_request_review_write` with method `submit_pending`, `event` `COMMENT` and the summary as `body`. Until then, nobody else sees the comments.

In a fix round:

| Need | `gh` | MCP |
| --- | --- | --- |
| Read the inline comments | `gh api repos/<owner>/<repo>/pulls/<number>/comments --paginate` | `pull_request_read` with method `get_review_comments` |
| Reply to one | `gh api repos/<owner>/<repo>/pulls/<number>/comments/<id>/replies -f body="Fixed in <sha>"` | `add_reply_to_pull_request_comment` |
| Resolve one | `gh api graphql` with the `resolveReviewThread` mutation and the thread's id | `pull_request_review_write` with method `resolve_thread` and the `threadId` |

## Good to know

- Suggest a branch rule on the base branch that requires a pull request. It holds every role to this flow, whatever its brief says.
- `gh pr create` targets the repo's default branch when `--base` is missing. Always set it.
- Merging in the pull request can delete the remote branch, if the repo has that setting on.
- The code reviewer needs to write on pull requests. The other roles need read access only, unless memory files are committed. Then they need to push those.

Sources, read December 29, 2026: [github/github-mcp-server](https://github.com/github/github-mcp-server), [reviews](https://docs.github.com/en/rest/pulls/reviews) and [review comments](https://docs.github.com/en/rest/pulls/comments) in GitHub's API.

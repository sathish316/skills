# Repository: GitHub

Commit link: `https://github.com/<owner>/<repo>/commit/<sha>`

## Work on the trunk

Plain `git`, the same on any host. `SHOP-8` stands for the card's key.

```bash
TRUNK=develop   # the trunk from the settings

# Engineer, for each step
git fetch origin && git rebase origin/$TRUNK
# run the project's checks here
git commit -m "SHOP-8: Add saved carts" -m "<card link>"
git push origin HEAD:$TRUNK

# QA and reviewer: look at one exact commit, without a local branch
git fetch origin && git checkout --detach <sha>
```

If the push is rejected because someone else pushed, fetch and rebase again, rerun the checks, then push. Never add `--force`.

## Find a card's commits

```bash
git log origin/$TRUNK --oneline --reverse --fixed-strings --grep='SHOP-8:'
git show <sha>                                  # one commit
git log <last sha>..origin/$TRUNK -- <paths>    # later commits on the same files
```

Keep the colon in the search, or `SHOP-8` also finds `SHOP-80`. Cards overlap on the trunk, so read each commit instead of one diff from first to last. A shallow clone hides older commits: run `git fetch --unshallow` first.

## CLI: `gh`

```bash
gh run list --branch $TRUNK --commit <sha>              # Actions runs for a commit
gh run view <run id> --log-failed                       # why one failed
gh api repos/<owner>/<repo>/commits/<sha>/check-runs    # every check, not only Actions
```

Sign in with `gh auth login`. Some cloud sandboxes allow only `gh api`, so fall back to that form when another command is refused.

## MCP connector: GitHub MCP server

For a session with no clone or no `gh`:

| Need | Tool |
| --- | --- |
| Find commits by key | `list_commits` on the trunk, then match the subject. `search_commits` covers only the default branch, so it misses a trunk like `develop` when `main` is the default |
| Read a commit and its diff | `get_commit` |
| Read a file at a commit | `get_file_contents` |
| Checks | `actions_list`, `actions_get`, `get_job_logs` (needs the `actions` toolset) |

The connector can also write with `push_files`, but the engineer should use a clone, because the checks have to run before the push.

## Good to know

- A branch rule that requires pull requests blocks direct pushes to the trunk. Stop and ask the human, as SKILL.md says.
- Turn on a rule against force pushes and deletion for the trunk. It fits this flow and costs nothing.
- Roles other than the engineer need read access only, unless memory files are committed. Then they need to push those.

Source, read December 29, 2026: [github/github-mcp-server](https://github.com/github/github-mcp-server).

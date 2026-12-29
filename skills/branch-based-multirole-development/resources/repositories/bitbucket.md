# Repository: Bitbucket

Commit link: `https://bitbucket.org/<workspace>/<repo>/commits/<sha>`

This covers Bitbucket Cloud. For Data Center, use plain `git` and its REST API, because the CLI and connector below are for Cloud.

## Work on a feature branch, and read what it changes

The `git` commands are the same as in [github.md](github.md#work-on-a-feature-branch), including the search by key. Use them first. They need only a clone and an SSH key or token. For a second feature in flight, use [Worktrunk](worktrees.md).

## First choice, MCP connector: Atlassian's MCP server

`https://mcp.atlassian.com/v2/mcp`, with OAuth or an API token. In Claude Code: `claude mcp add --transport http atlassian-mcp-v2 https://mcp.atlassian.com/v2/mcp`, then `/mcp` to sign in.

| Need | Tool |
| --- | --- |
| Find the branch | `getBitbucketRepoBranch`, by its full name |
| Open the pull request | `createBitbucketRepoPullRequest` |
| Read its change | `getBitbucketRepoPullRequestDiff` |
| List commits | `listBitbucketRepoCommits` |
| Read a commit | `getBitbucketRepoCommit` |
| Read a file at a commit | `getBitbucketRepoFileContent` |
| Pipelines | `listBitbucketRepoPipelines`, `getBitbucketRepoPipeline`, `listBitbucketRepoPipelineSteps`, `getBitbucketRepoPipelineStepLog` |
| Reports on a commit | `listBitbucketRepoCommitReports` |

Its tool list has a diff for pull requests but none for a branch or a commit. Without a pull request, the reviewer needs a clone.

## When MCP isn't available, CLI: `twg` (Atlassian's Teamwork Graph CLI)

Use it if `twg --version` works. If neither is there, ask the human to connect one, and keep to plain `git` until then.

Bitbucket needs its own token on top of the Atlassian sign-in. `twg setup bitbucket` asks for it in the terminal, and `twg doctor` checks the result. Never paste the token into a chat.

| Need | Command |
| --- | --- |
| Find the branch | `twg bitbucket branch query` |
| Open the pull request | `twg bitbucket pull-requests create` |
| Read its change | `twg bitbucket pull-requests diff` |
| List commits | `twg bitbucket commit query` |
| Read a file | `twg bitbucket repo file` |
| Pipelines for the branch | `twg bitbucket pipeline query`, `twg bitbucket pipeline get` |
| Why one failed | `twg bitbucket pipeline latest-failure`, `twg bitbucket pipeline grep` |

Run each with `--help` for its flags in your version. The pull request commands take `--workspace` and `--repo`.

## Good to know

- The workspace must be linked to an Atlassian organization, or it doesn't show up when you sign in to the connector.
- Suggest a branch restriction on the base branch that allows changes only through pull requests. `twg bitbucket repo branch-restriction query` lists the ones that are set.
- **Runtimes:** Claude Projects works only with repositories on github.com, and Claude's cloud sessions can't push back to Bitbucket. Use Grok Build Projects, Rex or the Herdr App when the code is on Bitbucket.

Sources, read December 29, 2026: [connect AI coding tools to Bitbucket Cloud](https://support.atlassian.com/bitbucket-cloud/docs/connect-your-ai-coding-tools-to-bitbucket-cloud/), [`twg` commands](https://developer.atlassian.com/cloud/twg-cli/commands/commands-catalog/), [Atlassian MCP tools](https://support.atlassian.com/atlassian-rovo-mcp-server/docs/supported-tools/), [Claude cloud session limits](https://code.claude.com/docs/en/claude-code-on-the-web).

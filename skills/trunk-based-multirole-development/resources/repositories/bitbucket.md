# Repository: Bitbucket

Commit link: `https://bitbucket.org/<workspace>/<repo>/commits/<sha>`

This covers Bitbucket Cloud. For Data Center, use plain `git` and its REST API, because the CLI and connector below are for Cloud.

## Work on the trunk, and find a card's commits

The `git` commands are the same as in [github.md](github.md#work-on-the-trunk), including the search by key. Use them first. They need only a clone and an SSH key or token.

## First choice, MCP connector: Atlassian's MCP server

`https://mcp.atlassian.com/v2/mcp`, with OAuth or an API token. In Claude Code: `claude mcp add --transport http atlassian-mcp-v2 https://mcp.atlassian.com/v2/mcp`, then `/mcp` to sign in.

| Need | Tool |
| --- | --- |
| List commits and match the subject | `listBitbucketRepoCommits` |
| Read a commit | `getBitbucketRepoCommit` |
| Read a file at a commit | `getBitbucketRepoFileContent` |
| Pipelines | `listBitbucketRepoPipelines`, `getBitbucketRepoPipeline`, `listBitbucketRepoPipelineSteps`, `getBitbucketRepoPipelineStepLog` |
| Reports on a commit | `listBitbucketRepoCommitReports` |

Its tool list has a diff for pull requests but none for a single commit. The reviewer therefore needs a clone, or `twg bitbucket repo diff`.

## When MCP isn't available, CLI: `twg` (Atlassian's Teamwork Graph CLI)

Use it if `twg --version` works. If neither is there, ask the human to connect one, and keep to plain `git` until then.

Bitbucket needs its own token on top of the Atlassian sign-in. `twg setup bitbucket` asks for it in the terminal, and `twg doctor` checks the result. Never paste the token into a chat.

| Need | Command |
| --- | --- |
| List commits | `twg bitbucket commit query` |
| Compare commits | `twg bitbucket repo diff` |
| Read a file | `twg bitbucket repo file` |
| Pipelines for the trunk | `twg bitbucket pipeline query`, `twg bitbucket pipeline get` |
| Why one failed | `twg bitbucket pipeline latest-failure`, `twg bitbucket pipeline grep` |

Run each with `--help` for its flags in your version. The pull request commands take `--workspace` and `--repo`.

## Good to know

- The workspace must be linked to an Atlassian organization, or it doesn't show up when you sign in to the connector.
- Branch restrictions can block direct pushes to the trunk. `twg bitbucket repo branch-restriction query` lists them. Stop and ask the human if one is in the way.
- **Runtimes:** Claude Projects works only with repositories on github.com, and Claude's cloud sessions can't push back to Bitbucket. Use Grok Build Projects, Rex or the Herdr App when the code is on Bitbucket.

Sources, read December 29, 2026: [connect AI coding tools to Bitbucket Cloud](https://support.atlassian.com/bitbucket-cloud/docs/connect-your-ai-coding-tools-to-bitbucket-cloud/), [`twg` commands](https://developer.atlassian.com/cloud/twg-cli/commands/commands-catalog/), [Atlassian MCP tools](https://support.atlassian.com/atlassian-rovo-mcp-server/docs/supported-tools/), [Claude cloud session limits](https://code.claude.com/docs/en/claude-code-on-the-web).

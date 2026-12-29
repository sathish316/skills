# Issue manager: Jira

One Jira project per product (newer Jira screens say space). One card is one work item. This covers Jira Cloud.

## Stages

The stages are statuses in the project's workflow. Create these, or map the project's own names in the settings. Adding a status needs a project admin, so that is usually the human's step.

| Stage | Status name used here |
| --- | --- |
| To Do | To Do |
| Doing | In Progress |
| Agent Testing | Agent Testing |
| Human Review | Human Review |
| Done | Done |

The workflow must allow every move in the flow, including Human Review back to In Progress for a fix round.

**Feature and Bug** are work types here, not labels: use Story or Task for a feature, and Bug for a bug. For a card that needs an architect, add the label `needs-architect`. Jira labels can't hold spaces.

## Card key

Jira gives each card a key, like `SHOP-8`. Use it as it is and leave `key_prefix` unset.

- With the repo connected to Jira, a branch, commit or pull request title that holds the key shows up on the card by itself. Write the key in capitals, as this skill's names already do: `SHOP-8-saved-carts`, `SHOP-8: Add saved carts`.
- If a card moves to another project, its key changes. The old key still opens it. Keep the old key in its branch and commits, and note it on the card.
- Link: `https://<site>.atlassian.net/browse/SHOP-8`

## Connect

**First choice: Atlassian's MCP server, `https://mcp.atlassian.com/v2/mcp`, or the Atlassian connector in your app.** It signs in with OAuth. For Claude Code in a terminal:

```bash
claude mcp add --transport http atlassian-mcp-v2 https://mcp.atlassian.com/v2/mcp
```

Then run `/mcp` to sign in. It is the same server that [Bitbucket](../repositories/bitbucket.md) uses.

**When the MCP server isn't available, use the `twg` CLI** (Atlassian's Teamwork Graph CLI). Check with `twg --version`. If it is missing, ask the human to [install it](https://developer.atlassian.com/cloud/twg-cli/getting-started/installation/) and sign in with `twg login`. `twg doctor` checks the result.

## The six operations

With the MCP server. Each call takes the site as `cloudId`, for example `acme.atlassian.net`:

| Operation | Tool |
| --- | --- |
| Set up stages and labels | The human adds the statuses in Jira's workflow settings. `getJiraBoardConfig` shows the board's columns and their statuses. A label exists once a card uses it |
| Create a card | `createJiraIssue` with `projectKey`, `issueType`, `summary` and `description` |
| Move a card | `transitionJiraIssue` with `targetStatus`, the name of the status |
| Read a card with its comments | `getJiraIssue`, then `listJiraIssueComments`. The first one gives only the number of comments |
| Add a comment | `addOrEditJiraIssueComment` without a `commentId`. With one, it replaces that comment |
| List a stage | `searchJiraIssuesUsingJql` with `project = SHOP AND status = "Agent Testing"` |

To add a label later, use `editJiraIssue` and send the whole list of labels, because it replaces the old one.

With the `twg` CLI, when the MCP server isn't available:

| Operation | Command |
| --- | --- |
| Create a card | `twg jira workitem create --space SHOP --type Story --summary "Saved carts"` |
| Move a card | `twg jira workitem transition --id SHOP-8` lists the moves it allows. Then add `--transition-id <id>` |
| Read a card with its comments | `twg jira workitem get SHOP-8 --comments` |
| Add a comment | `twg jira workitem comment create --workitem-id SHOP-8 --body "..."` |
| List a stage | `twg jira workitem query --jql 'project = SHOP AND status = "Agent Testing"'` |

Each command shows its other flags with `--help`, such as the ones for a description, labels and Markdown.

## Good to know

- **Automation can move cards by itself.** Jira workflows can have triggers for a new branch, a commit, or a pull request that is opened or merged. Turn off any that move a card to a stage a role should set, above all to Done. One that moves a card to Done when its pull request merges is fine, because only the human merges.
- **Smart Commits:** a commit message like `SHOP-8 #done` moves the card. Never put `#` and a status name in a commit message.
- **A move can ask for a field,** most often a resolution. Don't choose one for the human. Ask.
- A comment holds at most 32,767 characters.
- Write in Markdown and let the tool convert it. Jira's old `h2.` and `*bold*` markup shows up as plain text.
- All roles usually sign in as the same person, so Jira shows one author for every comment. Start each comment with the role, like "QA for SHOP-8". It also means that Jira may not notify that person about them.
- If the board uses sprints, a new card lands in the backlog. Ask once whether cards should go into the active sprint.
- In Jira Service Management, a comment can be visible to customers. Use an internal note there.

Sources, read December 29, 2026: [Atlassian MCP tools](https://support.atlassian.com/atlassian-rovo-mcp-server/docs/supported-tools/) and the connector's own tool list, [`twg` commands](https://developer.atlassian.com/platform/teamwork-graph/twg-cli/commands/cli-reference/) and its [Jira skill](https://github.com/atlassian/twg-cli/tree/main/skills/twg-jira), [keys in branches and commits](https://support.atlassian.com/jira-software-cloud/docs/reference-issues-in-your-development-work/), [Smart Commits](https://support.atlassian.com/jira-software-cloud/docs/process-issues-with-smart-commits/), [workflow triggers](https://support.atlassian.com/jira-cloud-administration/docs/understand-workflow-triggers/). The commands haven't been run in this flow.

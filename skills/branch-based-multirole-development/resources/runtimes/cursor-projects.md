# Runtime: Cursor Projects (project orchestrator)

**Name:** Cursor became Grok Build on November 30, 2026. Its docs moved to docs.grok.com, and Projects are now called Grok Build Projects. This file keeps the older name so that it stays easy to find.

You chat with one coordinator agent. It plans and starts other agents, and doesn't write code itself. That makes it a good product manager and router, with the other roles as its agents.

| This skill says | In Cursor Projects |
| --- | --- |
| Product manager, and who hands work on | The coordinator |
| Architect, engineer, QA, reviewer | An agent the coordinator starts, one per role and card |
| Role brief | Files in the Project's shared Context |
| Handoff | The coordinator starts the next agent with the handoff message |

## Set up

1. In the Agents Window, select **New Project**, pick the repo and the coordinator's model.
2. Commit this skill to the repo in `.agents/skills/` or `.cursor/skills/`.
3. Tell the coordinator to save the rules in the Project's Context, which every agent in the Project can read:
   - `preferences.md`: one rule per line, such as "Never let one agent build and test the same card", and the branch line below.
   - `workflows/`: the role briefs.
   - `notes.md`: which card is with which role.
4. Set the branch rule and check it. By default a cloud agent pushes to a new branch named `cursor/...`, which would give each role its own. Put "every role on a card works on that card's branch, named like SHOP-8-saved-carts, from {base branch}" in `preferences.md`, and look at where the first card's commits land. In the Cloud Agents API, `workOnCurrentBranch: true` keeps an agent on the branch it started from.
5. Add the issue manager as an MCP server for your cloud agents, and any secrets in the Cloud Agents dashboard.

## Features in parallel

Each cloud agent has its own machine and clone, so parallel features don't need a worktree there. Agents that share one machine or run locally do. For those, propose a worktree as [worktrees.md](../repositories/worktrees.md) says.

## Hand off

The coordinator passes work on, so an agent's last message to it must be the full handoff message.

It can also act without a prompt on a schedule, a Slack channel, PR activity or CI runs, once you ask it to. The docs name no trigger for a Trello card. To catch a missed handoff, ask it to check the board on a schedule.

## What persists

- Context files sync to every cloud and local machine that the Project's agents use, and outlive any one agent. If the repo is public, keep the skill's [memory files](../../memory/README.md) in Context instead of committing them.
- Cloud agents keep running with your computer closed.
- Subscriptions stay until you remove them.

## What needs you

- Access to another repo or environment. The coordinator asks for it.
- Anything on your own machine. The coordinator can start a local agent there for a test.
- Usage. Every agent is a cloud run, so watch the first few cards.

## Working with others

This runtime can be shared, on a team account. Each member has their own coordinator and agents, and they share the task board and Context. Coordinators can message each other, and the receiving side treats those messages as untrusted input. Agree on who merges, and note on both cards when two people's branches change the same files.

## What doesn't work here

- Free, Plus and legacy Hobby plans, and Privacy Mode (Legacy).
- The Project's own task board isn't your issue manager. Keep the card as the record, or the two will differ.

Cloud agents work with GitHub, GitLab, Azure DevOps and Bitbucket Cloud, so this is the orchestrator to use when the code is on Bitbucket.

Sources, read December 29, 2026: [Projects](https://docs.grok.com/build/agents-window/agent/projects), [Projects help](https://docs.grok.com/build/agents-window/help/ai-features/projects), [Cloud Agents](https://docs.grok.com/build/agents-window/cloud-agent), [Cloud Agents API](https://docs.grok.com/build/agents-window/cloud-agent/api/endpoints), [skills](https://docs.grok.com/build/agents-window/skills), [the rename](https://thenextweb.com/news/grok-build-cursor-rename-spacexsi-agents-window).

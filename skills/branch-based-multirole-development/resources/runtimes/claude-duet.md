# Runtime: Claude Duet (project orchestrator, the default)

Each role is a channel. You talk to the product manager in its channel, and the others work on their own and message each other.

| This skill says | In Claude Duet |
| --- | --- |
| Role session | A channel, such as `pm-shop`, `sde-shop`, `qa-shop`, `cr-shop` |
| Role brief | The channel's instructions |
| Work on one card | A task in that channel, on the Tasks tab |
| Handoff | A message from one channel to the next |

## Set up

1. Start a channel for each role. Add `arch-shop` when a card first needs an architect.
2. Send each one its brief and ask Claude to save it as the channel's instructions. You can edit them later from the channel's menu.
3. Ask each channel that reads code to add the repo and its submodules.
4. Connect the issue manager once. Connectors belong to your Claude account, so every channel has them.
5. Tell the engineer, QA and reviewer that they may install the project's own packages on Claude's cloud computer. Each channel asks for itself, and its card waits until you answer.

## Features in parallel

Each channel is still one role. If the engineer's channel has more than one feature in flight, its brief tells it to propose a worktree first, as [worktrees.md](../repositories/worktrees.md) says. Tasks may already work in separate copies of the repo. In that case branches keep them apart and no worktree is needed, so let the engineer check before asking. `git worktree list` and the folder it is in show that.

## Hand off

Put the next channel in the role's brief by name and link, with the instruction to message it. The sending role then does it at the end of each card. Ask for the pull request link in the same line, like "message #qa-shop with the card link and the pull request link".

Claude Duet is designed to ask before it messages one of your sessions, tasks or projects, unless you choose to always allow it. If a card stops at a handoff, look for that question in the sending channel. Rules are in **Settings > Rules**.

## What persists

- Channels, their instructions and tasks stay. Claude keeps working after you close the app.
- **All channels share one memory.** Keep what defines a role in that channel's instructions, and what it learns in [its own memory file](../../memory/README.md), or the roles start to blend. Channels work in the cloud, so memory files last only if they are committed. The same goes for decisions about a card: they belong on the card.

## What needs you

- Answers to the product manager's questions, and which findings to fix.
- The first "always allow" for messages, package installs, and access to more repos.
- Tests on real devices, on your own computer, or with your own accounts.
- Moving cards to Done.

Tell each channel to post once per card and to put the detail on the card. Otherwise four roles each report their steps.

## What doesn't work here

- It can't see the files on your computer, except ones you attach or open with the Mac app. Code reaches it through the repo.
- Repos on Bitbucket. No help page says that a channel can use one, and Claude's cloud sessions clone only from GitHub.
- All roles share your plan's usage limits. When you reach one, a card stops where it is unless usage credits are on.
- It needs a Pro, Max, Ultra or Team plan in a supported country. On Team, an owner can turn it off.

## Where this comes from

The help page [Get started with Claude Duet](https://support.claude.com/en/articles/17631495-get-started-with-claude-duet), read December 29, 2026, covers channels, shared memory, tasks, rules, plans and limits. It doesn't describe channel instructions, repos in a channel, or messages between channels. Those are written from a working setup with these roles.

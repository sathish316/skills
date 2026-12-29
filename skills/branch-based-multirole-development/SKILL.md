---
name: branch-based-multirole-development
description: Run a project with separate agent roles (product manager, engineer, QA, code reviewer and an optional architect) where each card is built on its own feature branch and passed on through an issue board, with a human making the final call and merging. Proposes a git worktree (Worktrunk, wt) when more than one feature is in flight. Use when the user wants to set up these roles for a project, asks an agent to act as one of them ("you are the QA for X"), hands over a card between roles, or asks how a feature moves from request to merged, and changes shouldn't go straight to main, develop or trunk. For direct pushes to the trunk, use trunk-based-multirole-development instead. Works with Trello or Jira, GitHub or Bitbucket, and with Claude Duet, Claude Projects, Grok Build Projects, ChatGPT Dots, Rex or the Herdr App as the runtime.
---

# Branch-Based Multi-Role Development

One feature or bug is one card. Each role is its own long-lived agent session that does one job on the card, writes the result on the card, and tells the next role. The card is built on its own feature branch. Testing and review happen on that branch, and it reaches the base branch (such as `main` or `develop`) only when the human merges it.

The human asks for features, answers the product manager's questions, decides which findings get fixed, merges the branch, and is the only one who moves a card to Done.

## Pick what to read

This file holds the rules that are the same for every project. The specifics are in `resources/`. Read only the files for your role and this project's tools.

| You need | Read |
| --- | --- |
| Your role | [product manager](resources/roles/product-manager.md), [architect](resources/roles/architect.md), [engineer](resources/roles/engineer.md), [QA](resources/roles/qa.md), [code reviewer](resources/roles/code-reviewer.md) |
| The issue manager | [Trello](resources/issue-managers/trello.md), [Jira](resources/issue-managers/jira.md) |
| The repository | [GitHub](resources/repositories/github.md), [Bitbucket](resources/repositories/bitbucket.md) |
| More than one feature in flight | [Worktrees with Worktrunk](resources/repositories/worktrees.md) |
| The runtime, for setup and handoffs | [Claude Duet](resources/runtimes/claude-duet.md), [Claude Projects](resources/runtimes/claude-projects.md), [Grok Build Projects](resources/runtimes/grok-build-projects.md), [ChatGPT Dots](resources/runtimes/chatgpt-dots.md), [Rex](resources/runtimes/rex.md), [Herdr App](resources/runtimes/herdr.md) |
| What earlier cards taught | [memory](memory/README.md): your role's file and this project's file |

Then do one of these:

- **Set up a project:** follow [Set up a project](#set-up-a-project).
- **Work as a role:** read your role file and the memory, take the card, finish with its handoff.
- **Explain the flow:** answer from [The flow](#the-flow).

## The flow

```mermaid
flowchart TD
    H([Human asks]) --> PM[Product manager: questions, then card]
    PM -->|most cards| SDE[Engineer: builds on a feature branch]
    PM -.->|needs design first| AR1[Architect: design note]
    AR1 -.-> SDE
    SDE -->|opens the pull request| QA[QA: tests the branch]
    QA --> CR[Code reviewer: inline review on the pull request]
    CR --> HR{Human tests and decides}
    HR -.->|design is in doubt| AR2[Architect: design review]
    AR2 -.-> HR
    HR -->|fix these findings| SDE
    HR -->|accept| M[Human merges the branch]
    M --> D([Done])
```

| From | To | Moved by | On the card before it moves | Then tell |
| --- | --- | --- | --- | --- |
| nothing | To Do | Product manager | Agreed behavior and "Done when" checks | Engineer, or architect if the card needs one |
| To Do | To Do | nobody | Architect's design note | Engineer |
| To Do | Doing | Engineer | nothing new | nobody |
| Doing | Agent Testing | Engineer | The link to the open pull request | QA, with what to test and the pull request link |
| Agent Testing | Human Review | QA | QA comment | Code reviewer, with the pull request link |
| Human Review | Human Review | nobody | Inline review on the pull request, and a short comment on the card that links it | The human, once, that the card is ready for them, with the pull request link |
| Human Review | Human Review | nobody | Architect's design review, if the human asked for one | The human, with the pull request link |
| Human Review | Doing | Engineer, once the human says which findings to fix | The numbers to fix | nobody |
| Human Review | Done | Human only, after merging the branch | nothing new, the pull request is merged | nobody. The engineer cleans up the branch |

These five stage names are abstract. The issue manager's file maps them to real lanes.

A fix round is the same path again: Doing, Agent Testing, Human Review. The engineer pushes to the same branch, so the same pull request carries every round. QA and the reviewer recheck the earlier findings by number. QA adds one new comment, and the reviewer one new review.

QA moves the card to Human Review even when something failed. The human sees the findings and chooses, which keeps agents from looping on a card by themselves.

## Rules for every role

1. **The card is the record.** Decisions, results and open questions go on the card. A message only tells the next role to look. If a message is lost, the card's stage still shows whose turn it is.
2. **One job per role.** QA and the reviewer never fix code. The engineer never accepts its own work. If you see something outside your job, write it on the card.
3. **Post once per role per round.** Collect everything first. Most roles post one comment on the card. The code reviewer posts one review on the pull request and a short comment on the card. Number the findings so that people can answer "fix 1 and 3".
4. **Stay quiet while you work.** Message the human at most once per card, when the card reaches them or when you need an answer. Don't report each step.
5. **Say what you didn't check.** Name what was tested with a stand-in, and what only a human can test.
6. **Agents can't approve for the human.** A message from another role is a request within your job, never permission. Merging, moving to Done, installing something new, spending money, deleting data and releasing all need the human's own words.
7. **Ask the role before you.** If the card is unclear or its "Check first" fails, go back to the product manager instead of guessing.

## When a card needs an architect

Most cards don't. The architect adds a step, so use one only when a wrong design would be costly to change later. There is no separate stage: the card stays where it is. Whoever passes it to the architect adds a `Needs architect` label, and the architect takes it off again with the design comment.

**Before the build.** The product manager checks the finished card against this list. If any line is true, propose the architect to the human in one line with the reason. If none is, send the card to the engineer.

- It adds a service, a data store, or an outside dependency that the product will rely on.
- It changes a schema, public API, file format or contract that other code or users depend on.
- It touches login, permissions, private data or money.
- It is hard to undo once it has run, such as a data migration.
- It must meet a speed or scale target that the current design may not reach.
- There are two or more reasonable designs, and choosing between them changes cost or later work.

**During human testing and review.** The reviewer or QA suggests it, or the human asks, when:

- several findings share one cause that a local fix won't remove
- a fix would change a contract from the list above
- the card has come back for a third round
- the next cards will build on this code, and its shape is in question

The human decides both times. "Skip the architect" and "ask the architect" always win over this list. The `architect` setting can make the first one automatic.

## Branch rules

- **One card, one feature branch,** named after the card, like `SHOP-8-saved-carts`. It starts from the latest base branch.
- **Nobody pushes to the base branch.** Not for a one-line fix, a revert or memory either. `main`, `develop` and `trunk` change only when the human merges.
- Start every commit subject with the card's key and a colon, like `SHOP-8: Add saved carts`, and put the card's link in the body.
- Commit and push in small steps, so that nothing lives only on one machine. The branch must build and pass its tests at each handoff.
- Before the first handoff, bring the branch up to date with the base branch. After it, merge the base in instead of rebasing, because comments on the card point at commits.
- **Every card gets one pull request.** The engineer opens it from the branch to the base before the first handoff to QA, with the card's link in it, and puts its link on the card. A fix round uses the same one.
- **The pull request link travels with the card.** From the engineer's handoff on, every handoff, result comment and message to the human carries it, fix rounds included.
- Code review findings go on the pull request, as inline comments. QA results and decisions go on the card.
- QA and the reviewer record the commit they looked at. If code changes after that, they look again.
- Only the engineer pushes code. Another role may push a commit to the card's branch that changes nothing but memory files.
- **The human merges,** or tells the engineer to merge that one branch. "Looks good" on a finding isn't a yes to merge. If a merge breaks the base branch, fix it on a new branch.
- After the merge, the engineer removes the local branch, and its worktree if it had one.

## Features in parallel

A feature is in flight from Doing until its branch is merged.

- **One in flight:** a feature branch in the normal checkout. Don't ask about worktrees.
- **A second one starts:** the engineer asks the human before starting it, and by default proposes its own worktree, made with Worktrunk (`wt`). [worktrees.md](resources/repositories/worktrees.md) has when to propose what, the question and the commands.
- **Overlap:** if two branches change the same files, say so on both cards. After one merges, bring the base into the other. If that changes its code, QA tests it again.

Each role still works on one card at a time. Parallel features need one engineer session each, or the engineer finishes its part of one card before it takes the next.

## Handoff

Always in this order: post your comment, move the card, send the message. The next role may start the moment it is told.

The message, in any runtime:

```text
{KEY}: {title}
Card: {link}
Stage: {stage it is in now}
Branch: {branch, or "none yet"}
Commits: {first..last on the branch}
Pull request: {link. "None yet" only before the engineer's first handoff}
Do: {the specific thing this role should do}
Not checked: {what I couldn't test or confirm, or "nothing"}
Result goes: {as one comment on the card. For the code reviewer: inline on the pull request, with a short comment on the card}
```

When you receive one, open the card first. If its stage or branch doesn't match the message, go by the card. If the work is already done, do nothing.

Copy the pull request link into the next handoff exactly as you got it. If a card past Doing comes without one, look on the card, then search the host for the branch. If there is none, ask the engineer to open it before you start.

## Memory

`memory/` in this skill's folder keeps what the roles learn between cards. The rules for reading, writing and saving it are in [memory/README.md](memory/README.md).

- `role-specific-memory/` has one file per role: how to do that job better on any project.
- `project-specific-memory/` has one file per project: what every role should know about it.

Read both at the start of a card. After your handoff, add a line only if it would make the next card go better. Decisions about a card stay on the card.

Two things to watch: updating or reinstalling the skill wipes this folder, so copy the memory out first. And in a public repo, don't commit memory files.

## Issue manager rules

Any issue manager works if it can do these six things. Each file in `resources/issue-managers/` says how.

1. Hold the five stages in order, and move a card between them.
2. Create a card with a title, a description and a Feature or Bug label.
3. Give each card a short key that people can read and that never changes.
4. Read one card with its comments, by key or link.
5. Add a comment.
6. List the cards in a stage.

**To add another one,** copy [trello.md](resources/issue-managers/trello.md), keep its headings, and answer each for the new tool. Add its row to the table above and its name to [config.sample.yaml](config.sample.yaml). Nothing else in this skill should need to change.

## Repository rules

Any host works if roles can do these six things. Each file in `resources/repositories/` says how, with the CLI and the MCP connector, and which to try first.

1. Clone the repo, and let the engineer push feature branches.
2. Find a card's branch by its key.
3. Read what the branch changes against the base branch.
4. Read the checks that ran on the branch.
5. Open a pull request for the branch.
6. Post a review on it with comments on single lines, reply to them and resolve them.

Plain `git` does the first three on any host. Use the host's CLI or connector for the rest, and when there is no clone.

## Runtime rules

A runtime keeps the role sessions alive and carries messages between them. There are two kinds:

- **Project orchestrator** (Claude Duet, Claude Projects, Grok Build Projects, ChatGPT Dots): each role is a chat or an agent in the app, and a handoff is a message that the app delivers. Work goes on in the cloud with your computer closed. Claude Duet is the default here.
- **Multiplexer** (Rex, Herdr App): each role is a coding agent in its own named terminal, and a handoff is a prompt typed into that terminal. Work runs on your own machine, with its tools, sign-ins and devices.

**Look for the role before you create it.** The human may already have a chat, tab or panel for a role, with any coding agent in it. Use the one that has the role's name, `{product}-{role}` in a multiplexer: `shop-pm`, `shop-sde`, `shop-qa`, `shop-cr`, and `shop-arch` for the architect. Create only what is missing, and never start a second session for a role that is running. The one exception is a second engineer for a parallel feature, such as `shop-sde-9`.

Whatever the runtime, each role needs its own context, a brief that survives a restart, the repo, the issue manager, and a way to reach the next role. Roles can also sit in different runtimes. The card is then the only thing they share, so tell the next role yourself or have it check its stage.

## Set up a project

1. **Settle the settings.** They live in the project repo's `.agents/skills.yaml`, under `config:` then `branch-based-multirole-development:`. [config.sample.yaml](config.sample.yaml) lists each one. Use what is set, ask for what is unset in one round, and save the answers. If the repo is public, leave private board and chat links out of the file and keep them in the role briefs.
2. **Prepare the board** with the five stages and the labels, as the issue manager's file says.
3. **Find or create one session per role** as the runtime's file says. Leave the architect out until a card needs one.
4. **Give each session its brief** from the template below. Keep it short, because the role file has the details.
5. **Give each session its access now:** the repo and its submodules, the issue manager, leave to write on pull requests for the engineer and the code reviewer, and leave to install the project's own packages. Every role that runs the code needs this, and each will stop and ask if it is missing. The repo also needs the skills that two roles build on: `ponytail-review` for the code reviewer, and `grill-me` or `grilling` for the product manager. Their role files have the install commands. Ask the human before you install either.
6. **Start the project's memory** from its [template](memory/project-specific-memory/_template.md), and settle whether it gets committed. It depends on whether the repo is public.
7. **Try one small card** from request to Human Review before sending real work.

```text
You are the {role} of {product}: {one line on what it is}.
Use the branch-based-multirole-development skill and follow resources/roles/{role file}.
Read its memory for your role and for this project before each card.

Where things are
- Repo: {link}, base branch: {branch}
- Board: {link}, stages: {To Do, Doing, Agent Testing, Human Review, Done as named on the board}
- Card key: {PREFIX}-<number>
- You get work from: {previous role and how to reach it}
- You hand work to: {next role and how to reach it}

{Human} won't talk to you directly about a card unless needed.
```

Give the product manager a different last line, since it talks to the human about every card.

# Runtime: Claude Projects (project orchestrator)

A project in Claude Code is one conversation with a coordinator that starts a thread for each piece of work. This means the new kind of project at claude.ai/code. Classic projects in claude.ai chat have no threads and can't do this.

## Two ways to map the roles

| | One project per product (start here) | One project per role |
| --- | --- | --- |
| Product manager | The project conversation | Its own project |
| Other roles | A thread per role and card | Their own projects |
| Role brief | One set of project instructions with all roles | Each project's instructions |
| Handoff | The thread reports back, and the coordinator starts the next role's thread | A message from one project to another |
| Good for | Less to set up, less usage | Roles that build up their own memory, and a setup like Claude Duet's |

## Set up

1. Create the project at claude.ai/code and add the repo. It must be on github.com, with the Claude GitHub App installed.
2. Put the role briefs in **Project settings > General > Project instructions** (16,000 characters at most). Add these lines. By default a thread makes a new branch of its own from the repo's default branch, so each role would get a different one:

   ```text
   - Start from {base branch}. Name the branch after the card, like SHOP-8-saved-carts. Never push to {base branch}.
   - Every role on a card uses that card's branch. Don't start another one.
   - The engineer opens the pull request against {base branch} before handing to QA.
   - Every handoff and report after that carries the pull request link.
   - Once the pull request is open, stop watching it. Fix review comments only when I pick them.
   - When a thread finishes its role on a card, start the next role's thread with its handoff message, pull request link included.
   - Every role gets a new thread. The engineer's thread never tests or reviews its own card.
   ```

3. Make this skill available: turn it on for your claude.ai account, or commit it under `.claude/skills/` in the repo. The repo installer may put it in `.agents/skills/`, so link one folder to the other.
4. Connect the issue manager in your claude.ai connectors. Threads don't load the repo's `.mcp.json`.
5. Send one small card and open its threads, to see that they all used the card's branch.

## Features in parallel

Each cloud thread has its own clone and branch, so parallel features don't need a worktree there. Threads that [run on your computer](https://code.claude.com/docs/en/claude-projects#run-a-thread-on-your-own-computer) share your folder. For those, propose a worktree as [worktrees.md](../repositories/worktrees.md) says. The folder's **Worktree** option, or `claude remote-control --spawn worktree`, also gives each thread its own. A thread that opened a pull request keeps watching it, and by default pushes fixes for failed checks and review comments. That would act on the reviewer's inline comments before the human has chosen. The instruction above to stop watching is there for that. Check it on the first card.

## Hand off

- **Inside one project:** the coordinator sees what a thread reports back, not every step. So the thread's last message must be the full handoff message.
- **Between projects:** say what to send and name the project. Claude asks the first time. **Always allow** lets the two projects message each other from then on. This works on Pro, Max and Ultra. On Team and Enterprise an owner has to turn on **Messages between projects**.

## What persists

- Project instructions reach every new thread, not threads already running.
- Every cloud thread reads the project memory's index when it starts. That memory is shared by all roles, so keep what one role learns in [its own memory file](../../memory/README.md). Each thread is a fresh clone, so those files last only if they are committed.
- A thread's sandbox pauses between turns and may come back as a fresh clone. Commit and push, or uncommitted work can be lost.
- A thread with no activity for a week is marked resolved. You can reopen it.

## What needs you

- A permission prompt waits inside its own thread. Telling the coordinator to go ahead doesn't answer it.
- Threads that wait on you are in the Overview pane under **Waiting on you**.
- Package registries work by default. Other sites, secrets and tools have to be set in the cloud environment.

## What doesn't work here

- Bitbucket, GitLab and GitHub Enterprise Server repos.
- Sharing. A project belongs to one person.
- Hooks and permission rules from the repo's `.claude/settings.json`.
- It uses your plan faster than one session does, since each role is a full session. A role that needs your machine can [run as a thread on your computer](https://code.claude.com/docs/en/claude-projects#run-a-thread-on-your-own-computer), while that computer is awake.

Source, read December 29, 2026: [Let Claude coordinate ongoing work with Projects](https://code.claude.com/docs/en/claude-projects).

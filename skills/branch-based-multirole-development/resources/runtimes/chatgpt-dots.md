# Runtime: ChatGPT Dots (project orchestrator)

A [dot](https://learn.chatgpt.com/docs/dots) is an always-on agent in ChatGPT with its own cloud computer. It keeps track of work between conversations and hands coding to Codex tasks. The docs describe one personal dot per person, and no way for dots to message each other. So one dot is the product manager and passes work on, and the other roles are its Codex tasks.

| This skill says | In ChatGPT |
| --- | --- |
| Product manager, and who hands work on | Your dot |
| Architect, Engineer, QA, Reviewer | A separate Codex task that the dot starts, one per role and card |
| Role brief | The first message of that task |
| Handoff | The task reports back, and the dot starts the next role's task with the handoff message |

Don't use the dot's background agents for the roles. They work inside the dot and report only to it, while a Codex task has its own conversation that you can open and steer.

## Set up

1. Create your dot in the ChatGPT app or a desktop browser. It comes with Plus, Pro and Business plans, and with Enterprise and Edu if the workspace allows it. Plus is still rolling out.
2. Choose where the Codex tasks run:
   - **In the cloud:** create a [Codex cloud environment](https://learn.chatgpt.com/docs/environments/cloud-environments) with the repo and its setup first. It works with your computer off.
   - **On your computer:** allow the dot local access in the desktop app. The computer must stay online with the app open.
3. Commit this skill to the repo in `.agents/skills/`. Cloud tasks can use the skills in the repo, but not the ones that are only on your computer.
4. Connect the plugins for the issue manager and the repository host, and allow reading and writing cards. Codex tasks need the issue manager too, because each role posts its own comment.
5. Give the dot its brief: the product manager's, plus these lines. Ask it to save them as its instructions, and to repeat them back:

   ```text
   - Start a new Codex task for each role on a card. Never let one task build and test the same card.
   - Begin each task with that role's brief and the handoff message, card link and pull request link included.
   - Every task on a card works on that card's branch, named like SHOP-8-saved-carts, from {base branch}. Never push to {base branch}.
   - The engineer opens the pull request against {base branch} before the handoff to QA. The code reviewer comments inline on it.
   - When a task finishes, read the card before you start the next role. A finished run doesn't mean that the work is done.
   - Never move a card to Done, and never merge. Those are mine.
   ```

6. Send one small card through, and look at where its commits land. The docs don't say which branch a cloud task pushes to, so check this before real work.

## Features in parallel

Each cloud task runs in its own environment, so parallel features don't need a worktree there. Tasks on your computer share your folder. For those, the dot asks you and proposes a worktree, as [worktrees.md](../repositories/worktrees.md) says.

## Hand off

- A new task gets only the instructions that the dot writes for it, not your conversation. So the handoff message must be complete.
- For a fix round, the dot can send a follow-up to the engineer's earlier task, which still knows the card.
- The dot decides by itself when to look again. To catch a missed handoff, ask it for a schedule that checks the board, with a time zone and an end date, and ask it to confirm what it saved.
- It can also react to events in a connected app, if that app supports them. Tell it which ones to watch. Connecting the app alone doesn't start that.

## What persists

- The dot keeps notes on decisions and preferences between conversations. You can't view or correct single notes, so keep the rules in its instructions and in the role briefs.
- Codex tasks don't share the dot's notes. What a role learns goes into the skill's [memory files](../../memory/README.md), which reach the next task only when they are committed.
- Pausing the dot doesn't stop Codex tasks or schedules. Stop those where they run.

## What needs you

- Approvals. An automatic check looks at actions that share information or change an account, and may ask you first. Look in the dot's **Activity**.
- Leave to write. Asking for a draft doesn't let the dot post it, so say plainly that roles may post on the card and move it.
- Usage. Talking to the dot doesn't count toward the chat limits on Pro, but the Codex tasks it starts count toward Codex usage.

## What doesn't work here

- One dot per role. Until you can have several that message each other, separate Codex tasks keep the roles apart.
- Free and Go plans.
- **Bitbucket:** the docs for cloud environments name GitHub.com and GitLab.com only. With Bitbucket, run the tasks on your own computer, or use another runtime.

This setup comes from the docs and hasn't been tried in this flow yet.

Sources, read December 29, 2026: [meet dots](https://learn.chatgpt.com/docs/dots), [getting started](https://help.openai.com/en/articles/20001530-getting-started-with-your-dot), [tasks and memory](https://learn.chatgpt.com/docs/dots/tasks-and-memory), [computers and apps](https://learn.chatgpt.com/docs/dots/computers-and-apps), [controls](https://learn.chatgpt.com/docs/dots/controls), [cloud environments](https://learn.chatgpt.com/docs/environments/cloud-environments), [A deep dive into OpenAI dots](https://flaviocopes.com/openai-dots/).

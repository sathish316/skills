# Runtime: Rex (multiplexer)

[Rex](https://www.superlogical.com/rex) is Superlogical's terminal with a built-in multiplexer. A Rex server runs the terminals and keeps them alive, and apps or the `rex` command connect to it. Each role is a coding agent in its own labeled terminal.

| This skill says | In Rex |
| --- | --- |
| Project | A session, such as `shop` |
| Role session | A terminal (Rex says block) in its own tab, labeled with the role |
| Role brief | The agent's first prompt |
| Handoff | `rex send --submit` into the next role's terminal |

The commands below come from Rex's docs and haven't been tried in this flow yet. `rex <command> --help` shows the syntax for your version.

## Set up

1. Install Rex on the machine that has the code. On Linux you get the server and the `rex` command. The docs list no Linux desktop app.
2. Run `rex skill setup` once. It teaches Claude Code, Codex, OpenCode, Pi and Antigravity CLI the `rex` commands, and for some of them adds a hook that tells the agent which terminal it is in.
3. Give each role its own checkout, since QA and the reviewer look at one commit while the engineer moves on:

   ```bash
   BASE=develop
   cd ~/src/shop
   git fetch origin
   git worktree add --detach ../shop-qa origin/$BASE
   git worktree add --detach ../shop-cr origin/$BASE
   ```

4. Start the session, then one labeled terminal per role:

   ```bash
   rex new shop --cwd ~/src/shop
   rex run -s shop --label pm  --focus=false --cwd ~/src/shop    -- claude
   rex run -s shop --label sde --focus=false --cwd ~/src/shop    -- claude
   rex run -s shop --label qa  --focus=false --cwd ~/src/shop-qa -- claude
   rex run -s shop --label cr  --focus=false --cwd ~/src/shop-cr -- claude
   ```

5. Send each its brief: `rex send --submit -s shop -b qa "$(cat briefs/qa.md)"`.

   QA and the reviewer then move to a card's commit with `git fetch origin && git checkout --detach <sha>`.

## Features in parallel

All engineers on one machine share the checkout, so this is where a worktree matters most. Once the human agrees, as [worktrees.md](../repositories/worktrees.md) says, start a second engineer in it:

```bash
rex run -s shop --label sde-9 --focus=false --cwd ~/src/shop -- \
  wt switch --create SHOP-9-gift-cards --base origin/$BASE -x claude
```

`-x` starts the agent inside the new worktree. Send it the engineer's brief and the card. When the card is merged, close that terminal, then run `wt remove SHOP-9-gift-cards`.

## Hand off

```bash
rex capture -s shop -b qa --trim                       # is it free, or at a question?
rex send --submit -s shop -b qa "$(cat handoff.md)"    # paste and press Enter
```

- **Look before you send.** Typed text goes to whatever is on screen. If the next role is at a permission question, your message could answer it. Leave the card in its stage and tell the human.
- **Always use `-s` and `-b`.** Without them a command acts on your own terminal. If two things match a label, Rex changes nothing and exits with status 3.
- **Don't use `rex wait` for a handoff.** It waits for the program to exit, and an agent stays open after a turn.
- Agents can report working, blocked, done or error to Rex, shown on the tab. From the command line, `rex events -s shop --json` prints each change as it happens. The docs list no command that asks for the current state.

## What persists

- Closing the app or losing the connection changes nothing. The agents keep running.
- After a server restart, tabs and labels come back. Claude Code resumes its conversation if the hook from `rex skill setup` is installed. Pi does too. Codex, OpenCode and others start again as a plain shell, so send their brief again.
- Each checkout has its own copy of a skill that is installed in the repo. Commit and fetch its [memory files](../../memory/README.md) to share them, or install the skill in your home folder so that all roles use one copy.
- Nothing runs while the machine is off or asleep. Use an always-on server for long cards.

## What needs you

- Permission questions wait in that terminal. The tab shows it as blocked.
- Codex asks you to approve the hook with `/hooks`. Claude Code runs hooks only in a folder you trust.
- Rex's iPhone and iPad app can connect to the same server when you are away.

## What doesn't work here

- No message history between roles. Only the card keeps it.
- `rex capture` shows only the current screen of a full-screen program, so read results on the card.

Sources, read December 29, 2026: [CLI commands](https://www.superlogical.com/rex/docs/reference/cli), [targets and exit codes](https://www.superlogical.com/rex/docs/automate/cli), [shell scripting](https://www.superlogical.com/rex/docs/automate/shell-scripting), [agents](https://www.superlogical.com/rex/docs/automate/agent-skill), [session restore](https://www.superlogical.com/rex/docs/features/session-restore), [program status](https://www.superlogical.com/rex/docs/build/program-status), [events](https://www.superlogical.com/rex/docs/reference/events), [Linux](https://www.superlogical.com/rex/docs/linux/installation).

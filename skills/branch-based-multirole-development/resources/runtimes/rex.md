# Runtime: Rex (multiplexer)

[Rex](https://www.superlogical.com/rex) is Superlogical's terminal with a built-in multiplexer. A Rex server runs the terminals and keeps them alive, and apps or the `rex` command connect to it. Each role is a coding agent in its own named tab or panel.

| This skill says | In Rex |
| --- | --- |
| Project | A session, such as `shop` |
| Role session | A tab or a panel named `shop-pm`, `shop-sde`, `shop-qa` or `shop-cr`, with any coding agent in it |
| Role brief | The agent's first prompt |
| Handoff | `rex send --submit` into the next role's terminal |

The commands below come from Rex's docs and haven't been tried in this flow yet. `rex <command> --help` shows the syntax for your version.

## Set up

1. Install Rex on the machine that has the code. On Linux you get the server and the `rex` command. The docs list no Linux desktop app.
2. Run `rex skill setup` once. It teaches Claude Code, Codex, OpenCode, Pi and Antigravity CLI the `rex` commands, and for some of them adds a hook that tells the agent which terminal it is in.
3. **See what is already there.** The session may already have tabs or panels for the roles, with any coding agent in them. Use those, and create only what is missing:

   ```bash
   rex ls                     # is there a session named shop?
   rex window ls -s shop      # its tabs (Rex says window)
   rex block ls -s shop       # its panels (Rex says block)
   ```

   The names are `shop-pm`, `shop-sde`, `shop-qa` and `shop-cr`, on the tab or on the panel. If a role runs under another name, rename it: `rex window rename -s shop <old> shop-qa` for a tab, `rex block rename -s shop <old> shop-qa` for a panel.

4. Create the missing ones. `claude` stands for any coding agent, and it can differ per role:

   ```bash
   cd ~/src/shop
   rex new shop --window shop-pm --cwd "$PWD" -- claude          # only if there is no session
   rex window new -s shop --focus=false --cwd "$PWD" shop-sde -- claude
   rex window new -s shop --focus=false --cwd "$PWD" shop-qa  -- claude
   rex window new -s shop --focus=false --cwd "$PWD" shop-cr  -- claude
   ```

5. Send each its brief, as in [Hand off](#hand-off). QA and the reviewer run in their own terminals, so each sets up its own worktree first, as [qa.md](../roles/qa.md#your-own-checkout) and [code-reviewer.md](../roles/code-reviewer.md#your-own-checkout) say.

## Features in parallel

All engineers on one machine share the checkout, so this is where a worktree matters most. Once the human agrees, as [worktrees.md](../repositories/worktrees.md) says, start a second engineer in it:

```bash
rex window new -s shop --focus=false --cwd ~/src/shop shop-sde-9 -- \
  wt switch --create SHOP-9-gift-cards --base origin/develop -x claude
```

`-x` starts the agent inside the new worktree. Send it the engineer's brief and the card. When the card is merged, close that terminal, then run `wt remove SHOP-9-gift-cards`.

## Hand off

```bash
# shop-qa is a tab
rex capture -s shop -w shop-qa --trim                       # is it free, or at a question?
rex send --submit -s shop -w shop-qa "$(cat handoff.md)"    # paste and press Enter

# shop-qa is a panel inside a tab
rex capture -s shop -b shop-qa --trim
rex send --submit -s shop -b shop-qa "$(cat handoff.md)"
```

`handoff.md` is the message from [SKILL.md](../../SKILL.md#handoff), pull request link included. The command types it into whatever agent runs there, so it doesn't matter which one it is.

- **Which one is it?** `rex window ls -s shop` and `rex block ls -s shop` show it. If a tab holds several panels, name the role's panel and use `-b`, or the text may land in the wrong one.
- **Look before you send.** Typed text goes to whatever is on screen. If the next role is at a permission question, your message could answer it. Leave the card in its stage and tell the human.
- **Always use `-s`, with `-w` or `-b`.** Without them a command acts on your own terminal. If nothing or two things match a name, Rex changes nothing and exits with status 3.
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

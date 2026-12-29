# Runtime: Herdr (multiplexer)

[Herdr](https://herdr.dev) is an open-source terminal multiplexer made for coding agents. It runs in the terminal you already use, and knows whether each agent is working, blocked, done or idle. That makes its handoffs safer than typing into a terminal blindly.

| This skill says | In Herdr |
| --- | --- |
| Project | A workspace, such as `shop` |
| Role session | A named agent in its own tab, such as `shop-qa` |
| Role brief | The agent's first prompt |
| Handoff | `herdr agent prompt` to the next role |

The commands below follow the docs for version 0.9.5 and haven't been tried in this flow yet. `herdr agent` prints the syntax for your version.

## Set up

1. Install Herdr on the machine that has the code, and start `herdr` in the project folder.
2. Install the skill and the hook for your agent, so roles can use Herdr and come back after a restart:

   ```bash
   npx skills add herdrdev/herdr --skill herdr -g
   herdr integration install claude
   ```

3. Give QA and the reviewer their own checkouts, since the engineer moves on while they look at one commit:

   ```bash
   BASE=develop
   cd ~/src/shop
   git fetch origin
   git worktree add --detach ../shop-qa origin/$BASE
   git worktree add --detach ../shop-cr origin/$BASE
   ```

4. Create the workspace, then a tab and an agent per role:

   ```bash
   ws=$(herdr workspace create --cwd ~/src/shop --label shop --no-focus \
     | jq -r '.result.workspace.workspace_id')

   start_role() {  # start_role <role> <folder>
     pane=$(herdr tab create --workspace "$ws" --cwd "$2" --label "$1" --no-focus \
       | jq -r '.result.root_pane.pane_id')
     herdr agent start "shop-$1" --kind claude --pane "$pane"
     herdr agent prompt "shop-$1" "$(cat "briefs/$1.md")"
   }

   start_role pm  ~/src/shop
   start_role sde ~/src/shop
   start_role qa  ~/src/shop-qa
   start_role cr  ~/src/shop-cr
   ```

`--kind` can differ per role, for example `codex` for the reviewer, so that the code is reviewed by another model than the one that wrote it.

QA and the reviewer move to a card's commit with `git fetch origin && git checkout --detach <sha>`.

## Features in parallel

All engineers on one machine share the checkout, so this is where a worktree matters most. Once the human agrees, as [worktrees.md](../repositories/worktrees.md) says, start a second engineer in it:

```bash
cd ~/src/shop
wt switch --create SHOP-9-gift-cards --base origin/$BASE
path=$(wt list --format=json | jq -r '.items[] | select(.branch == "SHOP-9-gift-cards") | .worktree.path')
cp briefs/sde.md briefs/sde-9.md
start_role sde-9 "$path"
```

`start_role` is the function from the setup above. Agent names must be unique, hence `sde-9`. When the card is merged, close that tab, then run `wt remove SHOP-9-gift-cards`. Herdr has its own `herdr worktree` commands too. Use one tool for this, and here that is Worktrunk.

## Hand off

```bash
herdr agent get shop-qa                              # state and pane
herdr agent prompt shop-qa "$(cat handoff.md)"
```

- **Don't add `--wait`.** Your part ends with the message. The next role reports on the card.
- **`agent_blocked`** means that the next role is at a question, and nothing was sent. Don't answer it for the human. Leave the card in its stage and tell them.
- **A timeout or `agent_prompt_stalled`** doesn't prove that nothing arrived. Read the agent with `herdr agent read shop-qa --source visible` before sending again.
- An agent that is already working can still be prompted. Send one card at a time anyway, so its context stays on one job.
- To call the human: `herdr notification show "SHOP-8 is ready for you"`.

## What persists

- Detach with `ctrl+b q` and everything keeps running. `herdr` attaches again.
- After a server restart the layout comes back, but the processes don't. Agents with a current integration, such as Claude Code and Codex, resume their conversation. Others start as a plain shell, so start the agent and send its brief again.
- An agent's name is cleared when it exits. Check `herdr agent list` after a restart, and use `herdr agent rename` if a name is missing.
- Each checkout has its own copy of a skill that is installed in the repo. Commit and fetch its [memory files](../../memory/README.md) to share them, or install the skill in your home folder so that all roles use one copy.
- Nothing runs while the machine is off or asleep.

## What needs you

- Approvals in a role's terminal. Herdr marks it blocked in the sidebar.
- Several machines: save each with `herdr machine add`, then put `--machine <label>` in front of a command to reach a role there. Names are only unique on one machine.
- From a phone, connect over SSH and run `herdr`.

## What doesn't work here

- Commands from an agent that isn't inside a Herdr pane. The skill checks for `HERDR_ENV=1` and stops without it.
- `idle` and `done` mean ready for input, not that the card is finished. The card's stage tells you that.

Sources, read December 29, 2026: [herdrdev/herdr](https://github.com/herdrdev/herdr), its [agent skill](https://github.com/herdrdev/herdr/blob/master/skills/herdr/SKILL.md), [agent automation](https://herdr.dev/docs/agent-automation/), [CLI reference](https://herdr.dev/docs/cli-reference/), and [session state](https://herdr.dev/docs/session-state/).

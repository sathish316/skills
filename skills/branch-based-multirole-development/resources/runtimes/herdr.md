# Runtime: Herdr App (multiplexer)

This file is for the [Herdr App](https://herdr.dev), the desktop app with spaces, tabs and panes. It isn't for Herdr TUI, the older terminal version, whose command is `herdr`. The two have separate servers, so agents in one don't show up in the other.

The app comes with two commands:

- **`hc`** runs the terminals, and reads, waits for and messages the agents in them. The agents keep running when the window closes.
- **`herdr-app`** changes what the window shows: spaces, tabs and panes.

| This skill says | In the Herdr App |
| --- | --- |
| Project | A space, such as `shop` |
| Role session | A tab or a pane named `shop-pm`, `shop-sde`, `shop-qa` or `shop-cr`, with any coding agent in it |
| Role brief | The agent's first message |
| Handoff | `hc send` to the next role's terminal |

The commands below follow the docs and source of Herdr App 0.1.21 and herdr-core 0.1.23, and haven't been tried in this flow yet. `hc --skill` and `herdr-app --skill` print the manual for your version.

## Set up

1. [Download the app](https://herdr.dev/download/) on the machine that has the code. It runs on macOS, Linux and Windows, and also installs herdr-core, which has `hc`. The phone apps connect to that machine.
2. **See what is already there.** The space may already have tabs or panes for the roles, with any coding agent in them. Use those, and create only what is missing:

   ```bash
   herdr-app ls    # spaces, their tabs, and the terminals in each
   hc ls           # every terminal: its agent, its status, and "space / tab"
   ```

   If a role runs in a tab with another name, rename the tab: `herdr-app do tab.rename --id <tab id> --name shop-qa`.

3. Create the missing ones. `claude` stands for any coding agent, and it can differ per role. For example, use another one for the reviewer than for the engineer:

   ```bash
   cd ~/src/shop

   # only if there is no space yet
   herdr-app do space.new --name shop --folder "$PWD" --tab shop-pm \
     --argv '["claude"]' --task "$(cat briefs/pm.md)"

   space=$(herdr-app ls | jq -r '.spaces[] | select(.name == "shop") | .id')

   start_role() {  # start_role <name> <brief> <folder>
     herdr-app do tab.new --space "$space" --name "$1" --folder "$3" \
       --argv '["claude"]' --task "$(cat "$2")" --focus false
   }

   start_role shop-sde briefs/sde.md "$PWD"
   start_role shop-qa  briefs/qa.md  "$PWD"
   start_role shop-cr  briefs/cr.md  "$PWD"
   ```

4. **Each role tags its own terminal,** once, as the first thing in its brief:

   ```bash
   hc label "$HC_TERMINAL_ID" role=shop-qa
   ```

   The next role finds it by this tag, in a tab or a pane, whichever agent runs there. The names of panes don't show in `hc ls` or `herdr-app ls`, so a role in a pane needs the tag. For a role that was already running, send it this line, or run it yourself with the address from `hc ls`.

5. QA and the reviewer run in their own terminals, so each sets up its own worktree first, as [qa.md](../roles/qa.md#your-own-checkout) and [code-reviewer.md](../roles/code-reviewer.md#your-own-checkout) say.

Start roles with `herdr-app do`, not with `hc run` from inside another role. An agent started with `hc run` is a helper of the one that started it, and ends when that one ends.

## Features in parallel

All engineers on one machine share the checkout, so this is where a worktree matters most. Once the human agrees, as [worktrees.md](../repositories/worktrees.md) says, start a second engineer in it:

```bash
cd ~/src/shop
wt switch --create SHOP-9-gift-cards --base origin/develop
path=$(wt list --format=json | jq -r '.items[] | select(.branch == "SHOP-9-gift-cards") | .worktree.path')
start_role shop-sde-9 briefs/sde.md "$path"
```

`start_role` is the function from the setup above. Its tag is `role=shop-sde-9`, so that a handoff for `shop-sde` doesn't reach it. When the card is merged, close that tab, then run `wt remove SHOP-9-gift-cards`. The app has a **New worktree** action too. Use one tool for this, and here that is Worktrunk.

## Hand off

```bash
# by tag, in a tab or a pane
to=$(hc ls --label role=shop-qa | jq -r '.terminals[].address')

# no tag yet: by the name of the tab
[ -n "$to" ] || to=$(hc ls | jq -r '.terminals[] | select(.where == "shop / shop-qa") | .address')

echo "$to"                             # must be exactly one address, such as t7
hc get "$to"                           # its status
hc send "$to" "$(cat handoff.md)"
```

- `handoff.md` is the message from [SKILL.md](../../SKILL.md#handoff), pull request link included.
- **No address, or more than one:** don't send. Several panes share the name of their tab, so tag the right one first.
- **`hc send` refuses when the agent is blocked,** which means that it is at a question for the human. Don't use `--force`, because your text could answer that question. Leave the card in its stage and tell the human.
- **Don't wait for the answer.** Your part ends with the message. The next role reports on the card.
- **The message arrives marked as from another agent,** like `<hc from="t5 shop-sde">`. Herdr tells agents to treat such messages as reports, not as the user's orders. So say in each brief which roles hand it work, and that a handoff for a card in its stage is work to start.
- An agent that is already working can still get a message. Send one card at a time anyway, so its context stays on one job.

## What persists

- Closing the window changes nothing. Closing a tab or a pane ends the agent in it.
- After a reboot, the spaces, tabs and panes come back in their folders. Most come back with a plain shell instead of the agent, so start the agent and send its brief again, tag included.
- Each checkout has its own copy of a skill that is installed in the repo. Commit and fetch its [memory files](../../memory/README.md) to share them, or install the skill in your home folder so that all roles use one copy.
- Nothing runs while the machine is off or asleep.

## What needs you

- Approvals in a role's terminal. The app shows that agent as blocked.
- Several machines: add each in **Settings > Machines** or with `hc machine add`. A terminal there has an address like `vps/t7`, and `hc ls --on vps` lists them.
- From a phone, use the app for iPhone, iPad or Android.

## What doesn't work here

- An agent outside the app has no `$HC_TERMINAL_ID`, so it can't tag itself.
- `idle` and `done` mean ready for input, not that the card is finished. The card's stage tells you that.

Sources, read December 29, 2026: [Herdr App](https://github.com/herdrdev/herdr-app) and its [command list](https://github.com/herdrdev/herdr-app/blob/master/docs/commands.md), [herdr-core](https://github.com/herdrdev/herdr-core) and its [command list](https://github.com/herdrdev/herdr-core/blob/master/docs/commands.md), [herdr.dev/core](https://herdr.dev/core/).

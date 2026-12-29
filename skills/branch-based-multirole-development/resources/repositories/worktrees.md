# Features in parallel: worktrees with Worktrunk

A checkout holds one branch at a time. A git worktree is a second folder of the same repo with its own branch, so two features can be built at once without touching each other. [Worktrunk](https://worktrunk.dev) (`wt`) makes them as easy as branches, and is the default here.

## When to propose one

Before starting a card, the engineer checks what is in flight: cards in Doing, Agent Testing or Human Review whose branch isn't merged. `wt list` shows the local side.

| Situation | Do |
| --- | --- |
| Nothing else is in flight | Use a feature branch in the normal checkout. Don't ask |
| Another feature is in flight and shares this checkout | Ask the human, and propose a worktree |
| The new card needs code from the one in flight | Ask, and propose a worktree whose branch starts from that card's branch, or waiting for it to merge |
| Both cards change much of the same code | Ask, and propose waiting. A worktree keeps folders apart, but the merge conflict still comes |
| This card already has its own clone, as in a fresh cloud session | Use a feature branch. The clone already keeps it apart |

Ask once per card, in one message that a "yes" can answer:

```text
SHOP-8 (saved carts) is still in flight, in Human Review.
Should I build SHOP-9 (gift cards) in its own worktree? They touch different files, so both can go on.
If not, I'll wait until SHOP-8 is merged.
```

- **Yes:** create the worktree.
- **No:** leave the new card in To Do until the first is merged, unless the human says otherwise.
- **"Always" or "never":** follow it from then on, and save it as `worktree.when_parallel` in the settings.

## Install

Ask before installing. `wt --version` shows whether it is there.

```bash
brew install worktrunk && wt config shell install      # macOS and Linux
cargo install worktrunk && wt config shell install     # anywhere with Rust
```

On Windows, Winget installs it as `git-wt`, because `wt` is Windows Terminal there.

## Use

```bash
BASE=develop   # the base branch from the settings

git fetch origin
wt switch --create SHOP-9-gift-cards --base origin/$BASE   # new branch and folder
wt switch --create SHOP-9-gift-cards --base SHOP-8-saved-carts   # or: build on a card in flight
wt list                                                    # every worktree and its state
wt switch SHOP-8-saved-carts                               # go to another one
wt remove SHOP-9-gift-cards                                # after it is merged
```

- **Name the base every time.** Without `--base`, the branch starts from the repo's default branch, which may not be your base branch.
- **A branch built on another card's branch** merges after it. Open its pull request against that branch, and tell the human to merge the other one first.
- **The folder** is `../<repo>.<branch>` unless the human's Worktrunk settings say otherwise.
- **An agent's shell usually isn't moved.** Without shell integration, `wt switch` creates the worktree but can't change the folder. Ask for the path, then work there:

  ```bash
  wt list --format=json | jq -r '.items[] | select(.branch == "SHOP-9-gift-cards") | .worktree.path'
  ```

- **A new worktree has no ignored files:** no installed packages, caches or `.env`. Run the project's setup, or `wt step copy-ignored` to copy them from the main worktree. That includes secrets in `.env`, so do it only on the same machine.
- **Ports and databases are still shared.** Give each worktree its own port, or run one app at a time.
- **Hooks:** a repo can define Worktrunk hooks that run commands. `wt` asks before it runs them the first time. Leave that answer to the human, and don't add `--yes`.
- **Don't use `wt merge`.** It merges into the default branch without a review. In this flow, only the human decides that a branch lands.

## Clean up

After the human has merged a branch, remove its worktree with `wt remove <branch>`. It refuses when there are uncommitted changes. It deletes the branch too, but only if the repo's default branch has its changes. With another base branch, like `develop`, it keeps the branch and says that it is unmerged. Check that the base has it, then delete it yourself:

```bash
git fetch origin
git log --oneline origin/$BASE..SHOP-9-gift-cards   # nothing listed: it is merged
git branch -D SHOP-9-gift-cards
```

If the pull request was squashed, that list isn't empty. Check that the pull request says merged instead. Never use `--force` or `-D` on work that isn't merged without the human's word.

## Without Worktrunk

If the human doesn't want it installed, plain git does the same:

```bash
git worktree add --no-track -b SHOP-9-gift-cards ../shop.SHOP-9-gift-cards origin/$BASE
git worktree remove ../shop.SHOP-9-gift-cards
```

Sources, read December 29, 2026: [wt switch](https://worktrunk.dev/switch/), [wt remove](https://worktrunk.dev/remove/), [wt list](https://worktrunk.dev/list/), [wt step](https://worktrunk.dev/step/). The commands above were tried with version 0.85.1.

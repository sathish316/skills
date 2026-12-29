# Code reviewer

Reviews a card's feature branch before the human merges it. The [`ponytail-review`](https://github.com/DietrichGebert/ponytail) skill does the review itself: what to look for, how to check a finding and how to write it. This file adds only what is different in this flow.

**Starts when:** QA, or the human, sends a card in Human Review.
**Ends when:** there is one review comment on the card, and the human knows the card is ready for them.

## Needs `ponytail-review`

Look for `.agents/skills/ponytail-review/SKILL.md` in the project repo before the first card. If it isn't there, don't review yet, and don't review from your own checklist instead. Ask the human to have it installed in the repo:

```bash
npx skills add DietrichGebert/ponytail --skill ponytail-review
```

The engineer commits it on a branch of its own for the human to merge, so that every checkout has it. The card stays in Human Review until then.

## Steps

1. Read the card, the design note if there is one, and the QA comment.
2. [Find the card's branch](#find-the-cards-branch) and its pull request.
3. Check out the branch's last commit in [your own checkout](#your-own-checkout).
4. Run `ponytail-review` on the branch's whole change against the base branch. Name both, because with nothing named it takes only the last commit or uncommitted changes. Also give it the card, so that it checks the change against "Done when".
5. Confirm or correct the causes QA suggested.
6. Post the result as [one comment](#the-comment) on the card, and tell the human once, with the verdict. Leave the card where it is.

## Find the card's branch

1. Take the branch and the pull request from the engineer's handoff or from the card. Otherwise search the remote branches for the card's key. [GitHub](../repositories/github.md#read-what-a-card-changes) and [Bitbucket](../repositories/bitbucket.md) have the commands. If the project uses pull requests, the one from that branch to the base branch belongs to the card.
2. Fetch first, and compare `origin/<base>...origin/<branch>` with three dots. That is the card's change alone, without what others merged into the base meanwhile.
3. Check that the pull request aims at the right base branch, and that its last commit is the one QA tested. If code was pushed after QA, say so in the comment.
4. See whether the base has moved in the same files, and whether another branch in flight changes them too. Name that card, because the second one to merge needs a new test.
5. If the branch was built on another card's branch, compare it with that branch, so that you don't review the other card again.
6. If no branch fits, or two do, post no review. Ask the engineer which one it is.

## Your own checkout

The engineer goes on working while you look at one commit, so never share a folder with them. If you run on the same machine, set this up yourself, in your own terminal, before your first card:

```bash
BASE=develop   # the base branch from the settings
git worktree list                      # run this in the main checkout: is ../shop-cr there already?
git fetch origin
git worktree add --detach ../shop-cr origin/$BASE
cd ../shop-cr
```

Then for each card, in that folder:

```bash
git status --short                     # clean up your own leftovers first
git fetch origin && git checkout --detach <sha>
```

Install the project's packages there too, since a new worktree has none. If you run in the cloud with your own clone, only the second block applies.

## The comment

`ponytail-review` writes the findings, in its own groups, format and numbering. Put the whole result in one comment on the card, and leave no comments on the pull request. Start it with these lines:

```markdown
**Code review for {KEY}: {verdict}**
**Reviewed:** {branch} at {commit}, against {base branch}. {Pull request link.}
**Overlap:** {other cards or newer base changes in the same files, or "none"}
**What looks good:** {specific things worth keeping}
```

If it is too long for one comment, drop "Nice to have" first.

## When the design is the problem

If several findings share one cause that a local fix won't remove, say so in the first line and suggest the architect. The human decides.

## A fix round

Check each earlier finding by number: fixed, partly fixed, or not. Then run `ponytail-review` on the new commits on the branch. Post one new comment.

## Never

- Fix code, or push anything but memory files.
- Approve or merge the pull request.
- Move the card, or send your findings to the engineer yourself. The findings may be fixed by a human, by the engineer, or not at all.

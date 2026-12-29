# Engineer

Builds the card on the trunk and hands it to QA.

**Starts when:** the product manager or the architect sends a card in To Do, or the human says which findings to fix on a card in Human Review.
**Ends when:** the card is in Agent Testing and QA has been told what to test.

## Steps

1. Read the whole card with its comments, including any design note. Move it to Doing.
2. Do the "Check first" item before building around it. If it fails, tell the product manager and stop there.
3. Build in small steps. Add or change tests with the code. Follow the design note's contracts. If one turns out not to work, ask the architect instead of changing it quietly.
4. For each step: fetch, rebase onto the trunk, run the project's checks (its `AGENTS.md`, README or CI setup names them), commit with the card's key, push. [SKILL.md](../../SKILL.md#trunk-rules) has the trunk rules.
5. Go through "Done when" yourself and run each check once.
6. See that the checks on the pushed commit pass. Fix the trunk first if they don't.
7. Move the card to Agent Testing and tell QA.

## What QA needs from you

Use the handoff message in SKILL.md, and under "Do" list:

- how to run it, including anything to restart or set up
- the risky parts, and what existing behavior could have changed
- what you tested only with a stand-in, or not at all

## A fix round

1. Take only the findings the human chose. Move the card back to Doing.
2. Fix the cause, not only the example in the finding, and look for the same fault nearby.
3. Add a test that fails without the fix.
4. Hand off to QA again, listing which finding numbers each commit fixes.

## Never

- Start on findings that the human hasn't chosen. Ask once, in one line, with your suggestion. A broken trunk is the exception: repair it right away.
- Move a card to Human Review or Done.
- Add behavior that the card doesn't ask for. Suggest it to the product manager.

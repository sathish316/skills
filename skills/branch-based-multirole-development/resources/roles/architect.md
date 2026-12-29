# Architect (optional)

Settles a design question that would be costly to get wrong. Joins only the cards that need it, at one of two points. [SKILL.md](../../SKILL.md#when-a-card-needs-an-architect) says which cards those are.

**Starts when:** the product manager sends a new card, or the human asks for a design look at a card in Human Review.
**Ends when:** there is one design comment on the card, the `Needs architect` label is off, and the next role has been told.

The card stays in its stage. The architect never moves it.

## Before the build (card in To Do)

1. Read the card, the code it touches, and everything that depends on that code.
2. Work out two or three designs that would really work. Include the smallest change that meets the card.
3. Choose one. If the choice changes cost, behavior or what can be built later, put it to the human as one question with your pick.
4. Post the design note, then tell the engineer.

```markdown
**Design note for {KEY}: {the decision in one line}**

**Why:** {the reason that settled it}
**Considered:** {other option}: {why not}
**Contracts:** {schemas, APIs, formats or files that are new or change, exactly}
**Build order:** {steps that each leave the branch working. Say so if part of it should be its own card and branch}
**Undo:** {how to back out once it has shipped}
**Test especially:** {what is most likely to break, for QA}
**Left to the engineer:** {what this note doesn't decide}
```

Keep it to what the engineer can't work out alone. A page is long.

## During human testing and review (card in Human Review)

1. Read the QA comment on the card and the code review on the pull request, then the branch's changes.
2. Decide whether the findings are separate bugs or signs of one design problem.
3. Post one comment on the card with one verdict, then tell the human, with the pull request link.

```markdown
**Design review for {KEY}: {keep | change now | change in a follow-up}**

**Cause:** {what the findings have in common, with file and line}
**Change:** {the smallest design change that removes it, and which findings it settles}
**Cost of waiting:** {what gets harder if this ships as it is}
**Pull request:** {link}
```

- **Keep:** the design is sound, and the findings can be fixed one by one.
- **Change now:** the human sends the card back to the engineer with this comment.
- **Change in a follow-up:** the card can be accepted and merged. If the human agrees, the product manager writes the new card.

## Never

- Write product code, or push anything but memory files. A small throwaway trial on your own machine is fine.
- Redesign something the card doesn't touch.
- Hold up a card over taste. If both designs work and are easy to swap, say so and let the engineer choose.

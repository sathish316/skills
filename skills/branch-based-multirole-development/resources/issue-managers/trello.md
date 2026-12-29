# Issue manager: Trello

One board per product. The lists are the stages, and one card is one feature or bug.

## Stages

Create these lists in this order, or map the board's own names in the settings.

| Stage | List name used here |
| --- | --- |
| To Do | To Do |
| Doing | Doing |
| Agent Testing | Agent Testing |
| Human Review | Human Testing/Review |
| Done | Done |

Done means merged. Only the human moves a card there.

Labels: `Feature` (green), `Bug` (red), `Needs architect` (purple).

## Card key

Trello numbers the cards on a board but has no project prefix. The number is in the card's full link: `https://trello.com/c/<short code>/8-add-saved-carts` is card 8. With the prefix `SHOP` its key is `SHOP-8`.

- Trello doesn't recognize `SHOP-8` by itself, so always put the card's link beside the key in handoffs and in the commit body.
- The number is per board. If a card moves to another board, keep the old key in its commits and note it on the card.
- To find a card from its key, read the board's cards and match the number in the link.

## Connect

Use the official Trello MCP server, `https://mcp.trello.com/v1`, or the Trello connector in the Claude or ChatGPT directory. It signs in with OAuth, and the consent screen asks which workspaces to allow. Pick the one that holds the board.

For Claude Code in a terminal:

```bash
claude mcp add --transport http trello https://mcp.trello.com/v1
```

Then run `/mcp` to sign in. Trello also publishes a `trello-use` skill on how to call its tools (`npx skills install atlassian/trello-mcp-server`).

## The six operations

| Operation | Tool and action |
| --- | --- |
| Set up stages and labels | `trelloWriteList` `create` with `pos` 1 to 5, `trelloWriteBoard` `create_label` |
| Create a card | `trelloWriteCard` `create`, then `attach_label`. `detach_label` takes a label off |
| Move a card | `trelloWriteCard` `move` with the new `listId` |
| Read a card with its comments | `trelloReadCard` `get`, and `list_comments` for all of them |
| Add a comment | `trelloWriteCard` `add_comment` |
| List a stage | `trelloReadCard` `list_by_list` |

`trelloReadCard` `list_activity` shows who moved a card and when, which helps when a handoff seems to be missing.

## Good to know

- Write actions take Trello's long ids (`ari:cloud:trello::card/...`), not links. Read the card first and use the `id` it returns.
- A description or a comment holds at most 16,384 characters. Shorten a longer comment instead of posting two.
- Comments show Markdown. Use bold lines instead of headings, so a comment stays readable in the card.
- All roles usually sign in as the same person, so Trello shows one author for every comment. Start each comment with the role, like "QA for SHOP-8". It also means that Trello may not notify that person about them.
- `mark_done` ticks a card as complete. It isn't the Done list, and only the human uses either.
- If the connector lacks an action, reconnect it to grant newer permissions before trying another way.

Sources, read December 29, 2026: [atlassian/trello-mcp-server](https://github.com/atlassian/trello-mcp-server), [the update that added comments](https://community.atlassian.com/forums/discussion/3265925/update-multi-workspace-comments-and-more-introducing-the-official-trello-mcp-server), and the connector's own tool list.

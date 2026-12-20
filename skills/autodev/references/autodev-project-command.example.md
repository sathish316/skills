---
description: Run autodev for the <project> backlog now (plan, run one issue, or status), with its saved config
argument-hint: run|plan|status
---

<!--
Per-project autodev command, e.g. /autodev-foo. Copy to ~/.claude/commands/autodev-<project>.md
(Claude Code) or save it as a skill named autodev-<project>, and set CONFIG below.
The scheduled routine and this command share the same config and plan.
-->

CONFIG = linear:https://linear.app/example-workspace/document/autodev-config-0000000000
<!-- or claude-doc:<URL>, confluence:<URL>, or a local file such as ~/.claude/autodev/<project>.yml -->

Run the autodev skill (skills/autodev/SKILL.md in github.com/sathish316/skills) as:

    /autodev ${ARGUMENTS:-run} CONFIG

- No argument means `run`: exactly one iteration, then stop.
- If the plan says DRAFT, report that and stop.
- If another run has an issue `in-progress` that started in the last few hours, report it and stop.
- Never merge, close or delete anything.

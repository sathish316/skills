---
name: autodev-foo
description: Autodev instance for the foo repos only. Runs the autodev skill with this folder's config.yml to plan, run one issue, or show status. Use when the user types /autodev-foo [run|plan|status].
argument-hint: run|plan|status
disable-model-invocation: true
---

<!--
Template for one autodev instance: one config, one plan, one set of repos.
Copy to ~/.claude/skills/autodev-<name>/SKILL.md and put the instance's config next to it as
~/.claude/skills/autodev-<name>/config.yml (copied from config.example.yaml). No separate command is needed:
the skill is invoked as /autodev-<name>. disable-model-invocation keeps it from starting unless typed.
For a cloud schedule, point CONFIG at a doc instead (claude-doc:<URL>, linear:<URL>).
-->

# /autodev-foo

CONFIG = config.yml in this skill's folder (~/.claude/skills/autodev-foo/config.yml)

`/autodev-foo [run|plan|status]` (no argument = `run`) expands to `/autodev <verb> CONFIG`; follow the autodev skill.

- Work only on the repos in the config's `code_hosting.repos`. An issue that needs any other repo becomes a question for the user.
- If the plan says DRAFT, report that and stop.
- If another run has an issue `in-progress` that started in the last few hours, report it and stop.
- Never merge, close or delete anything.

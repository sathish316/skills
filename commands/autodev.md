---
description: Run the autodev skill — plan, run one issue, or show status from a YAML config
argument-hint: plan|run|status <config.yml>
---

Invoke the autodev skill with these arguments: $ARGUMENTS

- `run <config.yml>`: execute exactly one iteration once (stall check, pick the next issue, implement, PR, status update, review/test notification, report), then stop.
- `plan <config.yml>`: build or refresh the ordered plan only.
- `status <config.yml>`: read-only summary of open PRs, the stall limit and the next issue.

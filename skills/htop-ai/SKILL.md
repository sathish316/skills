---
name: htop-ai
description: Use when asked for a compact live process report of Herdr, Herdr terminal workloads, Claude, Codex, Pi, or T3 Code on Linux.
metadata:
  short-description: Compact Linux process usage report
---

# htop-ai

Use the bundled CLI for live process counts, sampled CPU, and resident memory. Its process matchers and sample interval live in `{baseDir}/htop-ai.yaml`.

## Run

```bash
{baseDir}/scripts/htop-ai.sh
{baseDir}/scripts/htop-ai.sh --format json
{baseDir}/scripts/htop-ai.sh --format csv
{baseDir}/scripts/htop-ai.sh --interval 1 --config /path/to/custom.yaml
```

When invoking from a shell manually, replace `{baseDir}` with the skill directory path.

For an ordinary request, run the CLI and return its compact table. For data another app can consume, use `--format json` or `--format csv`. Use `--config PATH` to read a specific config and `--interval SECONDS` to change the CPU sampling window.

## Interpret the output

- Rows are mutually exclusive process groups. Agent CLIs and desktop apps include their child processes. Desktop-bundled workers (such as Claude Desktop's embedded Claude Code or ChatGPT Desktop's bundled Codex binary) are attributed to their desktop app rather than the standalone CLI.
- Herdr terminals are grouped per core by `HC_TERMINAL_SOCKET`; JSON and CSV also include the socket path and unique terminal count.
- CPU is sampled over the configured interval and uses 100% for one logical CPU, so parallel work can exceed 100%. RSS totals can count shared pages more than once.
- Check `process_scope` in JSON or the scope note in the table. If it says `codex-sandbox`, the command only sees the Codex sandbox's processes, not the desktop host; ask the user to run the CLI in a regular Linux terminal.
- A local run sees only the current Linux process namespace. Processes on remote Herdr machines need a separate run on each machine.

When the user asks which processes were detected, give the configured group rows and mention that matchers can be adjusted in `htop-ai.yaml` if an installed app uses a different executable name.

## Install a global command (optional)

```bash
mkdir -p ~/.local/bin
ln -sfn "$(pwd)" ~/.local/bin/htop-ai-source  # or point to your installed skill copy
cat > ~/.local/bin/htop-ai <<'EOF'
#!/usr/bin/env bash
exec "$HOME/.agents/skills/htop-ai/scripts/htop-ai.sh" "$@"
EOF
chmod +x ~/.local/bin/htop-ai
```

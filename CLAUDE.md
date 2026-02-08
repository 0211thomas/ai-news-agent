# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

German-language AI news aggregation agent. Runs Claude Code in headless mode (`claude -p`) to research, summarize, and deliver daily AI news digests as Markdown files. Triggered via Cron, GitHub Actions, or Claude Code Scheduler plugin.

## Running the Agent

```bash
# Manual execution
bash /mnt/c/Users/tj/Documents/claudecode/ai-news-agent/ai-news-agent.sh

# View today's report
cat /mnt/c/Users/tj/Documents/claudecode/ai-news-agent/reports/ai-news-$(date +%Y-%m-%d).md
```

## Requirements

- Node.js v18+
- Claude Code CLI (`npm install -g @anthropic-ai/claude-code`)
- `ANTHROPIC_API_KEY` environment variable set
- Linux/macOS (Bash + Cron)

## Architecture

- **`ai-news-agent.sh`** — The entire agent. Sets up paths, creates `reports/` dir, then calls `claude -p --allowedTools "WebSearch,View,Write"` with a heredoc prompt. The prompt is the core logic: it defines 5 search queries, selection criteria (5-7 stories), and German Markdown output format. All stdout/stderr goes to `reports/ai-news-YYYY-MM-DD.md`.
- **`README.md`** — German-language setup guide with extension docs (email, Slack, GitHub Actions, custom subagent, Scheduler plugin).

## Key Conventions

- All output and prompts are in **German**.
- Bash strict mode (`set -euo pipefail`).
- Claude Code tools restricted to `WebSearch`, `View`, and `Write` via `--allowedTools`.
- Reports: `reports/ai-news-YYYY-MM-DD.md`.
- Delivery: file-based + email to `tj@jitc.de` via msmtp. Slack webhook hook is commented out.

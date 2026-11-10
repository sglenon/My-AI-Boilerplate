#!/bin/bash
# Source: claude-code-facts.md §13 (headless.md, cli-reference.md)
# Local script: pipe a git diff to Claude headless and get a review.
# Use this to test locally before setting up GitHub Actions.
#
# Usage:
#   chmod +x headless-review.sh
#   ./headless-review.sh
#
# Requirements:
#   - claude installed and authenticated
#   - jq installed
#   - git repository with a diff against main
#
# To test without a real diff:
#   echo "diff --git a/test.js b/test.js..." | claude -p "Review this." --allowedTools "Read,Grep,Glob"

set -euo pipefail

# Safety flags:
# --allowedTools "Read,Grep,Glob" — Claude can only read. No edits, no Bash.
# --max-turns 5                   — Stop after 5 turns. Prevents infinite loops.
# --max-budget-usd 0.10           — Stop if estimated cost exceeds $0.10.
# --output-format json            — Structured output. Parse with jq.
#
# Note: --bare skips hooks/skills/plugins/MCP/CLAUDE.md. Useful in simple CI.
# --bare needs ANTHROPIC_API_KEY (not an OAuth token).
# Remove --bare if you want skills and hooks to run.

PROMPT="Review this diff for security issues and POPIA violations.
List each finding with: file, line number, what the problem is, and what to do.
If no findings, state 'No issues found.'
Do not suggest changes to the diff — only report findings."

result=$(git diff main | claude -p "$PROMPT" \
  --allowedTools "Read,Grep,Glob" \
  --max-turns 5 \
  --max-budget-usd 0.10 \
  --output-format json)

echo "=== Review result ==="
echo "$result" | jq -r '.result'

echo ""
echo "=== Cost ==="
echo "$result" | jq -r '"USD: \(.total_cost_usd)"'

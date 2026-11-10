# 05a — T4: Headless Mode and CI

Part 1 of T4. See [05b-T4-otel-evals-golive.md](05b-T4-otel-evals-golive.md) for OpenTelemetry, Evals, and Go-live gates.
Lab exercises are in `14-lab-T4.md`.

This file covers the T4 session. Lab exercises are in `14-lab-T4.md`.

---

## Headless mode

### What it is

Normal Claude Code is interactive — you type, Claude responds.
Headless mode is different.
You run one command.
Claude does the work.
Claude prints the result.
The command exits.
No chat window. No keyboard.

The flag is `-p` (or `--print`).

```bash
claude -p "Your task here"
```

### Why it matters at BetterHome

CI runs on every pull request.
You want Claude to review every PR automatically.
Headless mode makes that possible.

### How — step 1: run your first headless command

This command only reads files. It does not change anything.

```bash
cd practice-repo
claude -p "Summarize the purpose of this project in two sentences." \
  --allowedTools "Read,Grep,Glob"
```

Expected output (example):
```
This project is a home-loan application processing service. It handles loan applications, credit checks, and document storage for BetterHome.
```

The command prints the result and exits. The exit code is 0 on success.

Flags used:
- `-p` — headless mode
- `--allowedTools "Read,Grep,Glob"` — Claude can only read files. It cannot run Bash or edit files.

### How — step 2: read the JSON output and the cost

Add `--output-format json` to get structured output. Use `jq` to read it.

```bash
claude -p "Summarize the purpose of this project in two sentences." \
  --allowedTools "Read,Grep,Glob" \
  --output-format json | jq -r '.result'
```

To read the cost:
```bash
claude -p "Summarize the purpose of this project in two sentences." \
  --allowedTools "Read,Grep,Glob" \
  --output-format json | jq -r '.total_cost_usd'
```

Expected output example:
```
0.0021
```

Verified JSON fields: `result`, `session_id`, `total_cost_usd`, `structured_output` (with `--json-schema`).
UNVERIFIED: other fields such as `is_error`, `num_turns`, `usage` — confirm in docs before using.

### How — step 3: pipe a git diff to Claude

You can pipe text into `claude -p`. This is how the CI review workflow works.

```bash
git diff main | claude -p "Review this diff for security issues and POPIA violations. List findings with file and line number." \
  --allowedTools "Read,Grep,Glob"
```

Expected: Claude reads the diff from stdin and returns a list of findings.

### How — step 4: add safety flags

For automated use (not attended by a human), add these flags:

| Flag | What it does |
|------|-------------|
| `--max-turns 5` | Claude stops after 5 turns. Prevents infinite loops. |
| `--max-budget-usd 0.10` | Claude stops if the estimated cost exceeds $0.10. |
| `--permission-mode plan` | Claude describes actions but does not execute them. |
| `--bare` | Skips hooks, skills, plugins, MCP, memory, and CLAUDE.md. Use in CI. Needs `ANTHROPIC_API_KEY` or `apiKeyHelper`. |

Example with safety flags:
```bash
git diff main | claude -p "Review this diff for security issues." \
  --allowedTools "Read,Grep,Glob" \
  --max-turns 5 \
  --max-budget-usd 0.10 \
  --output-format json | jq -r '.result'
```

The local shell wrapper is in `examples/ci/headless-review.sh`:

```bash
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
```

Full headless flag reference:

| Flag | Use |
|------|-----|
| `-p`, `--print` | Non-interactive (headless) |
| `--output-format` | `text` (default), `json`, `stream-json` |
| `--input-format` | `text`, `stream-json` |
| `--allowedTools` | Tools that run without prompt |
| `--disallowedTools` | Deny rules (`Bash(rm *)` etc.) |
| `--tools` | Restrict built-in tools |
| `--permission-mode` | `default`/`acceptEdits`/`plan`/`auto`/`dontAsk`/`bypassPermissions`/`manual` |
| `--permission-prompts none` | Deny prompts without asking (unattended) |
| `--max-turns N` | Limit turns |
| `--max-budget-usd N` | Stop at estimated spend |
| `--model` | Alias or ID |
| `--append-system-prompt(-file)` | Add instructions |
| `--system-prompt(-file)` | Replace prompt |
| `--resume <id>`, `--continue` | Continue a previous session |
| `--json-schema` | Validate output |
| `--bare` | Skip hooks/skills/plugins/MCP/memory/CLAUDE.md; for CI; needs `ANTHROPIC_API_KEY` or `apiKeyHelper` |
| `--mcp-config`, `--strict-mcp-config` | MCP from file |
| `--settings` | Settings for one session |

Exit codes: 0 on success; non-zero on failure; SIGTERM → 143.

### Expected output

The command prints a result and exits. No interactive window opens.

### Check yourself

You add `--max-turns 5` and confirm the command still works.
You can extract `.result` and `.total_cost_usd` from the JSON output.

---

## CI with GitHub Actions

### What it is

You can run Claude headless on every PR automatically using GitHub Actions.

### Why it matters at BetterHome

CI runs on every pull request.
Claude reviews every PR without you needing to remember to ask.

### How — three auth paths

[BACKEND: Claude plan | Bedrock | Vertex]

**Quick setup (any backend with the GitHub App):**
```bash
# In your project folder with git + gh configured
claude /install-github-app
```
Requirements: `gh auth login`, GitHub.com repo, admin access.
This installs the Claude GitHub App, stores your secret, and opens a PR with a workflow file.

**Manual setup:**
1. Install the Claude GitHub App at `github.com/apps/claude`.
2. Add the secret to the repo:
   - **Claude plan:** secret name `ANTHROPIC_API_KEY`
   - **Bedrock:** secret name `AWS_ROLE_TO_ASSUME` (IAM role ARN)
   - **Vertex:** secrets `GCP_WORKLOAD_IDENTITY_PROVIDER` and `GCP_SERVICE_ACCOUNT`
3. Create `.github/workflows/claude-review.yml` — see `examples/ci/claude-review.yml`.

**Warning on public repos:** Anyone who writes `@claude` in a comment starts the workflow. Credential steps run before a write-access check. Add a permission check at the start of the job. Ask IT before enabling on public repos.

The workflow file is in `examples/ci/claude-review.yml`:

```yaml
# Source: claude-code-facts.md §14 (github-actions.md)
# Verified automated PR review workflow. Uses anthropics/claude-code-action@v1.
# GitHub + GitHub Actions is the worked example. Other CI: use the same
# `claude -p` command in a shell step — see headless-review.sh.
#
# Setup:
#   Quick path: run `claude /install-github-app` (needs gh auth login + repo admin).
#   Manual:
#     1. Install Claude GitHub App at github.com/apps/claude
#     2. Add the secret for your backend (see auth sections below)
#     3. Copy this file to .github/workflows/claude-review.yml

name: Code Review

on:
  pull_request:
    types: [opened, synchronize, ready_for_review, reopened]

jobs:
  review:
    runs-on: ubuntu-latest

    # Permissions: read-only for review. id-token for OIDC (Bedrock/Vertex).
    # For the @claude mention workflow (write mode), change contents/pull-requests/issues to write.
    permissions:
      contents: read
      pull-requests: read
      issues: read
      id-token: write

    steps:
      - uses: actions/checkout@v6
        with:
          fetch-depth: 1

      # ----------------------------------------------------------------
      # AUTH: Claude plan (Anthropic API key)
      # Add secret ANTHROPIC_API_KEY to your repo secrets.
      # ----------------------------------------------------------------
      - uses: anthropics/claude-code-action@v1
        with:
          anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}
          plugin_marketplaces: "https://github.com/anthropics/claude-plugins-official.git"
          plugins: "code-review@claude-plugins-official"
          prompt: "/code-review:code-review --comment ${{ github.repository }}/pull/${{ github.event.pull_request.number }}"
          claude_args: '--allowedTools "mcp__github_inline_comment__create_inline_comment"'

      # ----------------------------------------------------------------
      # AUTH ALTERNATIVE: Amazon Bedrock (OIDC, no API key stored)
      # Add secret AWS_ROLE_TO_ASSUME (IAM role ARN).
      # IAM role must trust token.actions.githubusercontent.com.
      # Required IAM actions: bedrock:InvokeModel, bedrock:InvokeModelWithResponseStream,
      # bedrock:ListInferenceProfiles, bedrock:GetInferenceProfile
      # ----------------------------------------------------------------
      # - name: Configure AWS Credentials (OIDC)
      #   uses: aws-actions/configure-aws-credentials@v4
      #   with:
      #     role-to-assume: ${{ secrets.AWS_ROLE_TO_ASSUME }}
      #     aws-region: us-west-2
      # - uses: anthropics/claude-code-action@v1
      #   with:
      #     github_token: ${{ github.token }}
      #     use_bedrock: "true"
      #     claude_args: '--model us.anthropic.claude-sonnet-4-6'

      # ----------------------------------------------------------------
      # AUTH ALTERNATIVE: Google Vertex AI (OIDC, no API key stored)
      # Add secrets GCP_WORKLOAD_IDENTITY_PROVIDER and GCP_SERVICE_ACCOUNT.
      # Service account needs roles/aiplatform.user.
      # Also add variable GCP_PROJECT_ID (vars, not secrets).
      # ----------------------------------------------------------------
      # - uses: google-github-actions/auth@v2
      #   with:
      #     workload_identity_provider: ${{ secrets.GCP_WORKLOAD_IDENTITY_PROVIDER }}
      #     service_account: ${{ secrets.GCP_SERVICE_ACCOUNT }}
      # - uses: anthropics/claude-code-action@v1
      #   with:
      #     use_vertex: "true"
      #     claude_args: '--model claude-sonnet-5'
      #   env:
      #     ANTHROPIC_VERTEX_PROJECT_ID: ${{ vars.GCP_PROJECT_ID }}
      #     CLOUD_ML_REGION: global
```

**Other CI providers:** The same `claude -p` command works in any CI system. Replace the GitHub Actions step with a shell step that runs:
```bash
git diff origin/main | claude -p "Review this diff." \
  --allowedTools "Read,Grep,Glob" \
  --output-format json | jq -r '.result'
```

### Expected output

The CI review job runs on the test PR and posts output or exits with result in logs.

### Check yourself

You open a real PR and see the CI review job run and post output.


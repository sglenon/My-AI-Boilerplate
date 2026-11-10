# 92 — Cheat Sheet

Commands, flags, paths, and JSON keys — byte-exact from source.

---

## Install and log in

```bash
# Install (macOS, Linux, WSL)
curl -fsSL https://claude.ai/install.sh | bash

# Install (Windows PowerShell)
irm https://claude.ai/install.ps1 | iex

# Install (Homebrew — no auto-update)
brew install --cask claude-code

# Install (npm — Node.js 22+ required; no sudo)
npm install -g @anthropic-ai/claude-code

# Verify install
claude --version
claude doctor

# Log in (SSO member step only)
claude
# → choose Continue with SSO

# CLI auth commands
claude auth login [--sso] [--console]
claude auth status
claude auth logout

# Update
claude update
```

---

## Bedrock setup (model IDs are examples — check the current model list)

```bash
export CLAUDE_CODE_USE_BEDROCK=1
export AWS_REGION=us-east-1
export AWS_PROFILE=your-profile-name
export ANTHROPIC_DEFAULT_OPUS_MODEL='us.anthropic.claude-opus-4-8'
export ANTHROPIC_DEFAULT_SONNET_MODEL='us.anthropic.claude-sonnet-4-6'
export ANTHROPIC_DEFAULT_HAIKU_MODEL='us.anthropic.claude-haiku-4-5-20251001-v1:0'
aws sso login --profile=your-profile-name
claude
```

## Vertex setup

```bash
gcloud config set project YOUR-PROJECT-ID
gcloud services enable aiplatform.googleapis.com
gcloud auth application-default login
export CLAUDE_CODE_USE_VERTEX=1
export CLOUD_ML_REGION=global
export ANTHROPIC_VERTEX_PROJECT_ID=YOUR-PROJECT-ID
claude
```

---

## Settings files

| Level | Path | Shared |
|-------|------|--------|
| Managed (macOS) | `/Library/Application Support/ClaudeCode/managed-settings.json` | Yes — IT |
| Managed (Linux/WSL) | `/etc/claude-code/managed-settings.json` | Yes — IT |
| Managed (Windows) | `C:\Program Files\ClaudeCode\managed-settings.json` | Yes — IT |
| Project | `.claude/settings.json` | Yes — commit |
| Project local | `.claude/settings.local.json` | No — auto-excluded |
| User | `~/.claude/settings.json` | No — this user |

Precedence (highest first): managed → `--settings` CLI → project local → project → user.
Lists (`permissions.allow`) merge across all levels. Scalar keys use the highest level.

Validate JSON:
```bash
python3 -m json.tool .claude/settings.json
```

---

## Permission rules — format

```
Tool(specifier)
```

Examples:
```
Bash(npm run build)       exact command
Bash(npm run test *)      prefix match (space before * matters)
Read(./.env)              exact file
Read(./secrets/**)        anything under secrets/
Edit(//srv/prod/**)       absolute path (// = filesystem root)
WebFetch(domain:example.com)
mcp__puppeteer__*         all tools of one MCP server
```

Evaluation order: deny → ask → allow. First match wins. Deny cannot be overridden.

---

## Permission modes

| Mode | Meaning |
|------|---------|
| `default` | Asks before unsure actions |
| `manual` | Alias of `default` |
| `acceptEdits` | Auto-approves file edits; asks for Bash |
| `plan` | Shows plan; asks before all actions |
| `auto` | Classifier decides |
| `dontAsk` | Never asks; runs allow list |
| `bypassPermissions` | Skips all checks (dangerous) |

```bash
claude --permission-mode plan
# or press Shift+Tab in a session
```

---

## Sandbox config

```json
{
  "sandbox": {
    "enabled": true,
    "failIfUnavailable": true,
    "filesystem": { "allowWrite": ["~/.kube", "/tmp/build"] },
    "network": { "allowedDomains": ["github.com", "*.npmjs.org"] },
    "excludedCommands": ["docker compose *"],
    "allowUnsandboxedCommands": false
  }
}
```

Linux prereqs:
```bash
sudo apt-get install bubblewrap socat
```

---

## CLAUDE.md locations

| Scope | Path |
|-------|------|
| Managed (Linux) | `/etc/claude-code/CLAUDE.md` |
| User | `~/.claude/CLAUDE.md` |
| Project | `./CLAUDE.md` or `./.claude/CLAUDE.md` |
| Project local | `./CLAUDE.local.md` (add to .gitignore) |

```bash
# Create starter CLAUDE.md
> /init
```

---

## Daily loop commands

```
# In a session:
> /plan <task>              # describe plan before touching files
Shift+Tab                   # cycle permission modes
Escape                      # stop current task
> /rewind                   # roll back code + conversation
> /clear                    # clear conversation context (files stay)
> /compact <focus>          # summarise conversation
> /diff                     # show session diff
> /review                   # review current diff
> /security-review          # security-focused review
> /usage                    # show session cost (alias: /cost)
> /status                   # show backend, settings sources, mode
```

---

## Headless mode

```bash
# Basic
claude -p "Your task here"

# Read-only review with JSON output
claude -p "Review this diff." \
  --allowedTools "Read,Grep,Glob" \
  --output-format json | jq -r '.result'

# Pipe a diff
git diff main | claude -p "Review for security issues." \
  --allowedTools "Read,Grep,Glob" \
  --max-turns 5 \
  --max-budget-usd 0.10 \
  --output-format json | jq -r '.result'
```

Key flags:
```
-p, --print               non-interactive
--output-format           text | json | stream-json
--allowedTools            tools without prompt
--disallowedTools         deny rules
--max-turns N             limit turns
--max-budget-usd N        cost cap
--bare                    skip hooks/skills/plugins/MCP/CLAUDE.md; needs ANTHROPIC_API_KEY
--permission-mode         default/acceptEdits/plan/auto/dontAsk/bypassPermissions/manual
```

Verified JSON output fields: `result`, `session_id`, `total_cost_usd`, `structured_output`.

Exit codes: 0 success, non-zero failure, SIGTERM → 143.

---

## MCP

```bash
claude mcp add --transport http my-server https://api.example.com/mcp --scope project
claude mcp add --transport stdio my-db -- npx -y some-mcp-server
claude mcp list
claude mcp get <name>
claude mcp remove <name>
# In session:
> /mcp
```

Scopes: `local` (default), `project` (`.mcp.json`), `user`.

---

## Plugin commands

```bash
claude plugin validate ./my-plugin
claude --plugin-dir ./my-plugin
claude plugin install my-plugin@my-marketplace --scope project
claude plugin marketplace add your-org/plugins
claude plugin list
claude plugin details my-plugin
claude plugin eval init
claude plugin eval .
claude plugin eval . --json
# In session:
> /plugin
> /reload-plugins
```

---

## OTel environment variables

```bash
export CLAUDE_CODE_ENABLE_TELEMETRY=1
export OTEL_METRICS_EXPORTER=console          # console | otlp | prometheus | none
export OTEL_LOGS_EXPORTER=otlp                # otlp | console | none
export OTEL_EXPORTER_OTLP_PROTOCOL=grpc       # no default
export OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4317
export OTEL_EXPORTER_OTLP_HEADERS="Authorization=Bearer your-token"
export OTEL_RESOURCE_ATTRIBUTES="department=engineering,team.id=platform,cost_center=eng-123"
export OTEL_METRIC_EXPORT_INTERVAL=60000      # ms; documented default 60000
export OTEL_LOGS_EXPORT_INTERVAL=5000         # ms; documented default 5000
```

Key metrics: `claude_code.cost.usage`, `claude_code.token.usage`, `claude_code.session.count`, `claude_code.lines_of_code.count`.

Important: telemetry vars are ignored in project/local settings files. Set them in the shell, user settings, or managed settings.

---

## Hook config key (in settings.json)

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          { "type": "command", "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/block-secrets.sh", "timeout": 30 }
        ]
      }
    ]
  }
}
```

Exit codes: 0 = allow, 2 = block (stderr → Claude), other = non-blocking error.
`${CLAUDE_PROJECT_DIR}` = project root.
Default timeout: 600 seconds.

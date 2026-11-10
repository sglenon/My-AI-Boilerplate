# Claude Code Fact Sheet

Verified fact sheet, fetched 2026-11-06. Re-check before teaching.

Items marked UNVERIFIED were not confirmed in a fetched page. Docs move: run `claude --version` and `claude update` before teaching; re-check pages the day before each session.

---

# Claude Code fact sheet (verified against official docs, fetched 2026-11-06)

Items marked UNVERIFIED were not confirmed in a fetched page. Docs move: run `claude --version` and `claude update` before teaching; re-check pages the day before each session.

## 1. Install and log in
Sources: https://code.claude.com/docs/en/setup.md , https://code.claude.com/docs/en/authentication.md

```bash
# macOS, Linux, WSL
curl -fsSL https://claude.ai/install.sh | bash
```
```powershell
# Windows PowerShell
irm https://claude.ai/install.ps1 | iex
```
```bash
# Homebrew (no auto-update; brew upgrade claude-code later)
brew install --cask claude-code
# npm (Node.js 22+; no sudo)
npm install -g @anthropic-ai/claude-code
```
Verify: `claude --version`, `claude doctor`.

Log in:
- Run `claude` in the project folder; browser opens.
- Eligible: Pro, Max, Ultra, Team, Enterprise, Claude Console. Free plan has no Claude Code.
- API key: set `ANTHROPIC_API_KEY`, approve when asked.
- CI/scripts: `claude setup-token`, then set `CLAUDE_CODE_OAUTH_TOKEN`.
- Commands: `claude auth login [--sso] [--console]`, `claude auth status`, `claude auth logout`, `/logout` in a session.

Team/Enterprise SSO (source: https://support.claude.com/en/articles/13132885-setting-up-single-sign-on-sso):
- Admin (Owner/Primary Owner): 1) Organization and access → Domains: add + verify domain via DNS TXT starting `anthropic-domain-verification-`. 2) Authentication → Setup SSO: choose IdP, test sign-in. 3) Turn on Require SSO for Claude. 4) Provisioning: Invite only (default) or Just-in-Time.
- Member: run `claude`, choose Continue with SSO; must be assigned to the Anthropic app in the IdP.
- Restrict login to one org (managed settings):
```json
{
  "forceLoginMethod": "claudeai",
  "forceLoginOrgUUID": ["xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"]
}
```

## 2. Amazon Bedrock and Google Vertex AI

### Bedrock — source: https://code.claude.com/docs/en/amazon-bedrock.md
- `CLAUDE_CODE_USE_BEDROCK=1`; `AWS_REGION` (optional if profile sets region); credentials via `AWS_PROFILE` (SSO or aws configure), `AWS_BEARER_TOKEN_BEDROCK`, or access-key vars.
- Pin models (recommended): `ANTHROPIC_DEFAULT_OPUS_MODEL`, `ANTHROPIC_DEFAULT_SONNET_MODEL`, `ANTHROPIC_DEFAULT_HAIKU_MODEL`.
- Wizard: run `claude` → 3rd-party platform → Amazon Bedrock, or `/setup-bedrock`.
- Submit the Anthropic use-case form once per AWS account in the Bedrock console.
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
(Model IDs are the doc's examples — check current model list.)
- IAM: `bedrock:InvokeModel`, `bedrock:InvokeModelWithResponseStream`, `bedrock:ListInferenceProfiles`, `bedrock:GetInferenceProfile` (+ two aws-marketplace subscription actions with a CalledViaLast condition).
- Differences: no WebSearch; no `/logout`; without pins the `opus` alias uses the newest Opus (costs more); background tasks use Sonnet default unless HAIKU pinned; Mantle endpoint (`CLAUDE_CODE_USE_MANTLE`) uses `bedrock-mantle:` IAM actions.

### Vertex — source: https://code.claude.com/docs/en/google-vertex-ai.md (page calls it Google Cloud Agent Platform, formerly Vertex AI)
- `CLAUDE_CODE_USE_VERTEX=1`; `CLOUD_ML_REGION` (`global`, `us`, `eu`, or e.g. `us-east5`); `ANTHROPIC_VERTEX_PROJECT_ID`; credentials via ADC (`gcloud auth application-default login`) or `GOOGLE_APPLICATION_CREDENTIALS`; role `roles/aiplatform.user`; request Claude access in Model Garden (24–48 h).
```bash
gcloud config set project YOUR-PROJECT-ID
gcloud services enable aiplatform.googleapis.com
gcloud auth application-default login
export CLAUDE_CODE_USE_VERTEX=1
export CLOUD_ML_REGION=global
export ANTHROPIC_VERTEX_PROJECT_ID=YOUR-PROJECT-ID
claude
```
- Verify: `/status` shows API provider Google Vertex AI.
- Differences: no `/logout`; tool search on by default for newer models (`ENABLE_TOOL_SEARCH=false` to disable); some models only on regional endpoints (`VERTEX_REGION_CLAUDE_*`).

## 3. Settings files, precedence, managed settings
Sources: https://code.claude.com/docs/en/settings.md , https://code.claude.com/docs/en/settings-reference.md , https://code.claude.com/docs/en/managed-settings.md

| Scope | File | Shared |
|---|---|---|
| User | `~/.claude/settings.json` | No |
| Project | `.claude/settings.json` | Yes (commit) |
| Project local | `.claude/settings.local.json` | No (auto git-excluded) |
| Managed | `managed-settings.json`, MDM, or server-managed | Admin |

Precedence (highest first): managed → `--settings` CLI → project local → project → user. Lists like `permissions.allow` merge; scalar keys use highest level.

Managed file paths: macOS `/Library/Application Support/ClaudeCode/managed-settings.json`; Linux/WSL `/etc/claude-code/managed-settings.json`; Windows `C:\Program Files\ClaudeCode\managed-settings.json`. Drop-ins: `managed-settings.d/*.json` merged alphabetically after base. MDM: macOS profile domain `com.anthropic.claudecode`; Windows `HKLM\SOFTWARE\Policies\ClaudeCode` value `Settings` (REG_SZ). Server-managed: claude.ai admin console.
```json
{
  "permissions": {
    "deny": ["Read(./.env)", "Read(./secrets/**)"],
    "disableBypassPermissionsMode": "disable"
  },
  "allowManagedPermissionRulesOnly": true
}
```
Check: `/status` (Setting sources line) or `claude doctor`. Also `/config`. Settings are strict JSON (no comments, no trailing commas).
UNVERIFIED: placement of `allowManagedHooksOnly` (key name verified).

## 4. Permissions — source: https://code.claude.com/docs/en/permissions.md
Format `Tool` or `Tool(specifier)` in `permissions.allow` / `ask` / `deny`. Evaluation: deny → ask → allow; first match wins; deny cannot be overridden.

| Rule | Meaning |
|---|---|
| `Bash(npm run build)` | exact command |
| `Bash(npm run test *)` | prefix match (space before `*` matters) |
| `Read(./.env)` | that file |
| `Read(./secrets/**)` | anything under secrets/ |
| `Edit(//srv/prod/**)` | absolute path (`//` = filesystem root) |
| `Read(~/Documents/*.pdf)` | from home |
| `WebFetch(domain:example.com)` | domain |
| `mcp__puppeteer__*` | all tools of one MCP server |
| `mcp__*` | all MCP tools (deny/ask only) |

`Edit(...)` also covers Write and NotebookEdit.
```json
{
  "permissions": {
    "allow": ["Bash(npm run lint)", "Bash(npm run test *)"],
    "ask": ["Bash(git push *)"],
    "deny": [
      "Read(./.env)",
      "Read(./.env.*)",
      "Read(./secrets/**)",
      "Read(//srv/prod/**)",
      "Edit(//srv/prod/**)"
    ]
  }
}
```
Limits: Bash argument patterns are fragile — use Read deny for files and sandbox for network/files. Hooks do not run for `@file` mentions; use Read deny.
Modes: `default`, `acceptEdits`, `plan`, `auto` (classifier), `dontAsk`, `bypassPermissions` (= `--dangerously-skip-permissions`), `manual` (= default). `claude --permission-mode plan`; Shift+Tab cycles modes. `auto`/`bypassPermissions` not honored from project/local settings. Disable bypass org-wide: managed `permissions.disableBypassPermissionsMode: "disable"`.

## 5. Sandboxing — source: https://code.claude.com/docs/en/sandboxing.md
- OS-level limits on Bash/PowerShell/Monitor commands and children. Writes only in working folder, temp, and `allowWrite`. Reads mostly allowed; restrict with `denyRead`. Network via proxy; only `allowedDomains` (starts empty).
- Does NOT wrap Read, Edit, Write, WebFetch, WebSearch, MCP, hooks (those follow permissions).
- Enable: `/sandbox` (Mode/Overrides/Config tabs; saves to `.claude/settings.local.json`) or:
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
- Off by default. Platforms: macOS yes (Seatbelt); Linux yes (`sudo apt-get install bubblewrap socat`); WSL2 yes; WSL1 no; native Windows no (use WSL2).

## 6. /init and CLAUDE.md — sources: https://code.claude.com/docs/en/memory.md , https://code.claude.com/docs/en/commands.md
- `/init` creates starter CLAUDE.md (build/test commands, conventions); if one exists it suggests changes, does not overwrite. `CLAUDE_CODE_NEW_INIT=1` for interactive flow.
- Locations: managed (macOS `/Library/Application Support/ClaudeCode/CLAUDE.md`, Linux `/etc/claude-code/CLAUDE.md`, Windows `C:\Program Files\ClaudeCode\CLAUDE.md`); user `~/.claude/CLAUDE.md`; project `./CLAUDE.md` or `./.claude/CLAUDE.md`; local `./CLAUDE.local.md` (gitignore it).
- Loads working folder + parents at launch; subfolder files when working there. Imports `@path` (relative to containing file, max depth 4). Target < 200 lines. Auto memory in `~/.claude/projects/<project>/memory/` (`/memory` or `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1`).
```markdown
# Project notes
Build: `npm run build`
Test: `npm test`
Never edit files under `generated/`.
@docs/style-guide.md
```

## 7. Daily workflow — sources: best-practices.md, common-workflows.md, commands.md (code.claude.com/docs/en/)
- Start: `cd project && claude`.
- Plan first: `claude --permission-mode plan`, Shift+Tab until "plan mode on", or `/plan fix the auth bug`.
- `/clear` (or `/clear <name>`); `/compact <focus>`.
- Undo: Esc stops; `/rewind` or Esc twice on empty prompt (aliases `/checkpoint`, `/undo`) rolls back code/conversation; Bash-made edits not restored.
- `/btw <question>` side question. Resume: `claude --continue`, `claude --resume <name>`, `/resume`, `/rename <name>`.
- Review: `/review` (alias `/code-review`) current diff/PR/branch; `/diff`; `/security-review`.
- Cost: `/usage` (alias `/cost`).
- Commit: ask in plain language; headless example: `claude -p "Look at my staged changes and create an appropriate commit" --allowedTools "Bash(git diff *),Bash(git log *),Bash(git status *),Bash(git commit *)"`. PR: ask "create a pr".
- UNVERIFIED as a named method: "explore, plan, code, commit". Documented parts: plan before editing, give Claude a check to run, steer with Esc and /rewind, /clear after two failed corrections.

## 8. Skills — source: https://code.claude.com/docs/en/skills.md
- Locations: `~/.claude/skills/<name>/SKILL.md`; `.claude/skills/<name>/SKILL.md`; nested `<subfolder>/.claude/skills/...`; plugin `<plugin>/skills/<name>/SKILL.md` (`/plugin-name:skill-name`); enterprise (managed folder). Enterprise > personal > project.
- Frontmatter: `name`, `description` (drives auto-loading), `when_to_use`, `allowed-tools`, `disallowed-tools`, `disable-model-invocation`, `user-invocable`, `argument-hint`, `model`, `effort`, `context: fork`, `agent`, `paths`.
- Trigger: auto when description matches, or `/skill-name [args]`. Body loads only when used.
```yaml
---
description: Summarizes uncommitted changes and flags anything risky. Use when the user asks what changed, wants a commit message, or asks to review their diff.
---

## Current changes

!`git diff HEAD`

## Instructions

Summarize the changes above in two or three bullet points, then list any risks you notice. If the diff is empty, say there are no uncommitted changes.
```
(Saved as `~/.claude/skills/summarize-changes/SKILL.md` → `/summarize-changes`.)

## 9. Subagents — source: https://code.claude.com/docs/en/sub-agents.md
- Priority: managed → `--agents` JSON → `.claude/agents/*.md` → `~/.claude/agents/*.md` → plugin `agents/`.
- Required: `name`, `description`. Optional: `tools`, `disallowedTools`, `model` (sonnet/opus/haiku/fable/full ID/inherit), `permissionMode`, `maxTurns`, `skills`, `mcpServers`, `hooks`, `memory`, `background`, `effort`, `isolation: worktree`, `color`, `initialPrompt`, `omitClaudeMd`.
- `/agents`: current builds print a reminder to ask Claude or edit agent folders (older builds opened a UI).
```markdown
---
name: code-reviewer
description: Reviews code for quality and best practices
tools: Read, Glob, Grep
model: sonnet
---

You are a code reviewer. When invoked, analyze the code and provide
specific, actionable feedback on quality, security, and best practices.
```
- No Write/Edit in tools → cannot change files. Invoke: "Use the code-reviewer subagent to review the auth changes."; `@"code-reviewer (agent)" ...`; `claude --agent code-reviewer`.

## 10. Hooks — sources: https://code.claude.com/docs/en/hooks.md , https://code.claude.com/docs/en/hooks-guide.md
- Config: user/project/local settings, managed, plugin `hooks/hooks.json`, skill/subagent frontmatter.
```json
{
  "hooks": {
    "EventName": [
      {
        "matcher": "ToolNameOrPattern",
        "hooks": [
          { "type": "command", "command": "/path/to/script.sh", "timeout": 30 }
        ]
      }
    ]
  }
}
```
- Default command timeout 600 s.
- Events include: SessionStart, UserPromptSubmit, PreToolUse, PermissionRequest, PermissionDenied, PostToolUse, PostToolUseFailure, Notification, SubagentStart, SubagentStop, Stop, PreCompact, PostCompact, SessionEnd, ConfigChange, FileChanged, and more.
- Matcher: `"*"`/`""`/omitted = all; plain names with `|` = exact list (e.g. `"Edit|Write"`); other chars = unanchored JS regex. MCP tools `mcp__<server>__<tool>`.
- Input JSON on stdin: `session_id`, `transcript_path`, `cwd`, `permission_mode`, `hook_event_name`; tool events add `tool_name`, `tool_input`, `tool_use_id`.
- Exit 0 success (stdout JSON applied); exit 2 blocks, stderr goes to Claude; other codes non-blocking error.
- JSON block alternative (exit 0):
```json
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "Destructive command blocked by hook"
  }
}
```
- `${CLAUDE_PROJECT_DIR}` = project root.

Example `.claude/hooks/block-secrets.sh` (chmod +x; needs jq):
```bash
#!/bin/bash
# Blocks Bash commands and file reads that touch secret or production paths.
# Exit 2 blocks the tool call. The reason goes to stderr.
input=$(cat)
cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
path=$(jq -r '.tool_input.file_path // empty' <<<"$input")

# Demo pattern. Tune it for your project.
PATTERN='\.env|secrets/|id_rsa|\.pem$|[-_/.]prod([-_/.]|$)'

if [[ -n "$path" ]] && grep -Eq "$PATTERN" <<<"$path"; then
  echo "Blocked: file path matches protected pattern: $path" >&2
  exit 2
fi
if [[ -n "$cmd" ]] && grep -Eq "$PATTERN" <<<"$cmd"; then
  echo "Blocked: command matches protected pattern" >&2
  exit 2
fi
exit 0
```
`.claude/settings.json`:
```json
{
  "permissions": {
    "deny": ["Read(./.env)", "Read(./.env.*)", "Read(./secrets/**)"]
  },
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          { "type": "command", "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/block-secrets.sh" }
        ]
      },
      {
        "matcher": "Read",
        "hooks": [
          { "type": "command", "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/block-secrets.sh" }
        ]
      }
    ]
  }
}
```
- UNVERIFIED: `"Read"` as a matcher value — test with `/hooks` and debug log. Read deny rules are the documented control; hook is a second check. Text pattern does not stop every way to read a secret; sandbox limits reach.

## 11. MCP — sources: https://code.claude.com/docs/en/mcp.md , https://code.claude.com/docs/en/managed-mcp.md
```bash
claude mcp add --transport http notion https://mcp.notion.com/mcp
claude mcp add --transport http secure-api https://api.example.com/mcp --header "Authorization: Bearer your-token"
claude mcp add --env AIRTABLE_API_KEY=YOUR_KEY --transport stdio airtable -- npx -y airtable-mcp-server
claude mcp add --transport http stripe --scope local https://mcp.stripe.com
```
- SSE deprecated. Scopes: local (`~/.claude.json` per project, default), project (`.mcp.json`, commit), user (`~/.claude.json`, all projects). Name precedence: local → project → user → plugin → claude.ai connectors (whole entry, no merge).
```json
{
  "mcpServers": {
    "shared-server": { "type": "http", "url": "https://example.com/mcp" },
    "local-db": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "some-mcp-server"],
      "env": { "DB_URL": "${DB_URL}" }
    }
  }
}
```
- `${VAR}` / `${VAR:-default}` expand. Entry with url but no type is skipped. Project servers need approval interactively.
- `claude mcp list|get <name>|remove <name>|login <name>`; `/mcp` in session.
- Managed: `managed-mcp.json` in managed folder (exclusive control); or `allowedMcpServers` / `deniedMcpServers` (entries `serverName` / `serverCommand` / `serverUrl`) + `allowManagedMcpServersOnly: true`.
```json
{
  "allowManagedMcpServersOnly": true,
  "allowedMcpServers": [
    { "serverUrl": "https://api.githubcopilot.com/*" },
    { "serverUrl": "https://*.internal.example.com/*" }
  ],
  "deniedMcpServers": [
    { "serverName": "dangerous-server" }
  ]
}
```
- `serverName` is a user-settable label, not a security control; use `serverUrl`/`serverCommand`.

## 12. Plugins — sources: code.claude.com/docs/en/plugins/overview.md, create.md, install.md, create-marketplace.md
```text
my-plugin/
├── .claude-plugin/
│   └── plugin.json          # only file inside .claude-plugin/
├── skills/hello/SKILL.md
├── agents/reviewer.md
├── hooks/hooks.json         # { "hooks": { ... } }
└── .mcp.json
```
```json
{
  "name": "my-plugin",
  "description": "A greeting plugin to learn the basics",
  "version": "1.0.0",
  "author": { "name": "Your Name" }
}
```
`my-marketplace/.claude-plugin/marketplace.json` (name, owner, plugins required):
```json
{
  "name": "my-marketplace",
  "owner": { "name": "Your Name" },
  "plugins": [
    { "name": "my-plugin", "source": "./plugins/my-plugin", "description": "A greeting plugin to learn the basics" }
  ]
}
```
```bash
claude plugin validate ./my-plugin
claude --plugin-dir ./my-plugin
claude plugin validate ./my-marketplace
claude plugin marketplace add ./my-marketplace
claude plugin marketplace add your-org/plugins
claude plugin install my-plugin@my-marketplace --scope project
claude plugin list
claude plugin details my-plugin
```
In session: `/plugin marketplace add your-org/plugins`, `/plugin install my-plugin@my-marketplace`, `/plugin`, `/reload-plugins`.
Scopes: user (default), project (`.claude/settings.json`, commit), local. Team sharing: marketplace in a Git repo; `claude plugin install <plugin>@<marketplace> --scope project`; each teammate runs the install once (committed entry alone does not download it).
UNVERIFIED: exact JSON shape of `enabledPlugins` and `extraKnownMarketplaces`.

## 13. Headless (`claude -p`) — sources: https://code.claude.com/docs/en/headless.md , https://code.claude.com/docs/en/cli-reference.md
```bash
claude -p "Find and fix the bug in auth.py" --allowedTools "Read,Edit,Bash"
claude -p "Summarize this project" --output-format json | jq -r '.result'
```
| Flag | Use |
|---|---|
| `-p`, `--print` | non-interactive |
| `--output-format` | text (default), json, stream-json |
| `--input-format` | text, stream-json |
| `--allowedTools` | tools that run without prompt |
| `--disallowedTools` | deny rules (`Bash(rm *)` etc.) |
| `--tools` | restrict built-in tools |
| `--permission-mode` | default/acceptEdits/plan/auto/dontAsk/bypassPermissions/manual |
| `--permission-prompts none` | deny prompts without asking (unattended) |
| `--max-turns N` | limit turns |
| `--max-budget-usd N` | stop at estimated spend |
| `--model` | alias or ID |
| `--append-system-prompt(-file)` | add instructions |
| `--system-prompt(-file)` | replace prompt |
| `--resume <id>`, `--continue` | continue |
| `--json-schema` | validate output |
| `--bare` | skip hooks/skills/plugins/MCP/memory/CLAUDE.md; for CI; needs ANTHROPIC_API_KEY or apiKeyHelper |
| `--mcp-config`, `--strict-mcp-config` | MCP from file |
| `--settings` | settings for one session |

- JSON fields verified: `result`, `session_id`, `total_cost_usd`, `structured_output` (with --json-schema). UNVERIFIED: others (`is_error`, `num_turns`, `usage`).
- Exit 0 success, non-zero failure; SIGTERM → 143.
```bash
claude --bare -p "Migrate src/logger.ts to the new logger API and commit. Reply OK or FAIL." \
  --allowedTools "Read,Edit,Bash(git add *),Bash(git commit *)" \
  --max-turns 20
```

## 14. GitHub Actions — sources: https://code.claude.com/docs/en/github-actions.md , https://code.claude.com/docs/en/github-actions-cloud-providers.md , https://github.com/anthropics/claude-code-action
- `anthropics/claude-code-action@v1` (migrate from @beta).
- Quick setup: `/install-github-app` (needs `gh auth login`, github.com repo, admin): installs app, stores `ANTHROPIC_API_KEY` or `CLAUDE_CODE_OAUTH_TOKEN` secret, opens PR with workflow.
- Manual: install Claude GitHub App, add secret, copy `examples/claude.yml` into `.github/workflows/`.

Automated PR review (verified):
```yaml
name: Code Review
on:
  pull_request:
    types: [opened, synchronize, ready_for_review, reopened]
jobs:
  review:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      pull-requests: read
      issues: read
      id-token: write
    steps:
      - uses: actions/checkout@v6
        with:
          fetch-depth: 1
      - uses: anthropics/claude-code-action@v1
        with:
          anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}
          plugin_marketplaces: "https://github.com/anthropics/claude-plugins-official.git"
          plugins: "code-review@claude-plugins-official"
          prompt: "/code-review:code-review --comment ${{ github.repository }}/pull/${{ github.event.pull_request.number }}"
          claude_args: '--allowedTools "mcp__github_inline_comment__create_inline_comment"'
```
@claude mention workflow (verified):
```yaml
name: Claude Code
on:
  issue_comment:
    types: [created]
  pull_request_review_comment:
    types: [created]
jobs:
  claude:
    if: contains(github.event.comment.body, '@claude')
    runs-on: ubuntu-latest
    permissions:
      contents: write
      pull-requests: write
      issues: write
      id-token: write
      actions: read
    steps:
      - uses: actions/checkout@v6
        with:
          fetch-depth: 1
      - uses: anthropics/claude-code-action@v1
        with:
          anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}
```
- Inputs: `prompt`, `claude_args` (e.g. `--max-turns 5 --model claude-sonnet-5`), `anthropic_api_key`, `claude_code_oauth_token`, `github_token`, `plugin_marketplaces`, `plugins`, `settings`, `trigger_phrase` (default `@claude`), `use_bedrock`, `use_vertex`, `use_foundry`.
- Permissions: write for @claude mode, read for review-only; `id-token: write` for OIDC; `actions: read` to read CI results.
- Bedrock OIDC (secret `AWS_ROLE_TO_ASSUME`; IAM role trusts token.actions.githubusercontent.com):
```yaml
    steps:
      - name: Configure AWS Credentials (OIDC)
        uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ secrets.AWS_ROLE_TO_ASSUME }}
          aws-region: us-west-2
      - uses: anthropics/claude-code-action@v1
        with:
          github_token: ${{ steps.app-token.outputs.token }}
          use_bedrock: "true"
          claude_args: '--model us.anthropic.claude-sonnet-4-6'
```
(Omits the `actions/create-github-app-token` step with id `app-token` — add it if using a custom GitHub App; full job on the cloud-providers page.)
- Vertex OIDC: `google-github-actions/auth@v2` with secrets `GCP_WORKLOAD_IDENTITY_PROVIDER`, `GCP_SERVICE_ACCOUNT`; `use_vertex: "true"`; pass `ANTHROPIC_VERTEX_PROJECT_ID`, `CLOUD_ML_REGION` via env; SA needs `roles/aiplatform.user`.
- Warning: on public repos anyone writing the trigger phrase starts the workflow; credential steps run before write-access check — add a permission check first.

## 15. OpenTelemetry — sources: https://code.claude.com/docs/en/monitoring-usage.md , https://code.claude.com/docs/en/analytics.md
```bash
export CLAUDE_CODE_ENABLE_TELEMETRY=1
export OTEL_METRICS_EXPORTER=otlp          # otlp, prometheus, console, none
export OTEL_LOGS_EXPORTER=otlp             # otlp, console, none
export OTEL_EXPORTER_OTLP_PROTOCOL=grpc    # no default
export OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4317
export OTEL_EXPORTER_OTLP_HEADERS="Authorization=Bearer your-token"
export OTEL_RESOURCE_ATTRIBUTES="department=engineering,team.id=platform,cost_center=eng-123"
claude
```
- Intervals: `OTEL_METRIC_EXPORT_INTERVAL` (60000 ms), `OTEL_LOGS_EXPORT_INTERVAL` (5000 ms). Resource attrs: comma-separated key=value, no spaces (tag teams). Prompt text off by default (`OTEL_LOG_USER_PROMPTS=1`; `OTEL_LOG_TOOL_DETAILS=1`). Telemetry vars in project/local settings are ignored — use shell, user, or managed settings.
Local test:
```bash
export CLAUDE_CODE_ENABLE_TELEMETRY=1
export OTEL_METRICS_EXPORTER=console
export OTEL_METRIC_EXPORT_INTERVAL=1000
claude
```
Metrics: `claude_code.session.count`, `claude_code.lines_of_code.count` (type added/removed), `claude_code.pull_request.count`, `claude_code.commit.count`, `claude_code.cost.usage` (USD), `claude_code.token.usage` (type input/output/cacheRead/cacheCreation), `claude_code.code_edit_tool.decision`, `claude_code.active_time.total`. Cost/token attrs include `model`, `query_source`, `skill.name`, `plugin.name`, `mcp_server.name`.
Events (logs exporter): `claude_code.user_prompt`, `claude_code.assistant_response`, `claude_code.tool_result`, `claude_code.tool_decision`, `claude_code.api_request`, `claude_code.api_error`, `claude_code.api_refusal`.
Dashboards: Team/Enterprise `https://claude.ai/analytics/claude-code` (Owners/Admins; usage, leaderboard, CSV; contribution metrics need GitHub app + toggle at `https://claude.ai/admin-settings/claude-code`). Per-user token/cost via OTel or spend report. Console customers: `https://platform.claude.com/claude-code`. In session `/usage` (`/cost`).

## 16. Evals — source: https://code.claude.com/docs/en/plugin-evals.md
- Needs Claude Code v2.1.269+. Each run is a real model call.
- Suite in plugin `evals/`; each case = folder with prompt + graders. `claude plugin eval init`; `claude plugin eval .`; each case runs 3× by default; pass at score 1.0; no-plugin baseline shows Δ. `claude plugin validate` checks structure only.
```text
evals/first-case/
├── prompt.md
└── graders/
    ├── criteria.md
    └── skill-fired.md
```
`prompt.md`:
```markdown
---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Write me a commit message for this change: I renamed getUser to fetchUser and updated the three call sites.
```
`graders/criteria.md`:
```markdown
---
type: llm
---

PASS if <what a correct response contains>.
FAIL if <what a wrong or missing response looks like>.
```
`graders/skill-fired.md`:
```markdown
---
type: tool_used
tool: Skill
input_match: '"skill"\s*:\s*"(?:[\w-]+:)?your-skill-name"'
---
```
```bash
claude plugin validate ./my-plugin
claude plugin eval init
claude plugin eval .
claude plugin eval . --json
```
- Lightweight skill test: one case with a tool_used Skill grader + llm rubric; read Δ vs baseline.
- UNVERIFIED: subagent grader (`tool: Agent` likely), CI YAML for plugin eval, general prompt-eval docs. skill-creator plugin uses `evals/evals.json` (not interchangeable).

## UNVERIFIED summary
1. `"Read"` as hook matcher. 2. Placement of `allowManagedHooksOnly`. 3. JSON shape of `enabledPlugins` / `extraKnownMarketplaces`. 4. Headless JSON fields beyond result/session_id/total_cost_usd/structured_output. 5. Named "explore, plan, code, commit" workflow. 6. CI YAML for plugin eval. 7. Subagent eval method. 8. Prompt-eval docs.

# 05b — T4: OpenTelemetry, Evals, and Go-live Gates

Part 2 of T4. See [05a-T4-headless-ci.md](05a-T4-headless-ci.md) for Headless mode and CI.
Lab exercises are in `14-lab-T4.md`.

## OpenTelemetry — usage and cost visibility

### What it is

OpenTelemetry (OTel) is a standard way to collect usage and cost data.
Claude Code sends metrics — session count, tokens used, cost in USD — to a collector.
You use those metrics to find the biggest cost driver and to report per-team usage.

### Why it matters at BetterHome

BetterHome pays for every session.
IT needs to know which team spends the most.
Per-team usage visibility is a go-live gate.

**Important:** Telemetry vars are ignored in project/local settings files (`.claude/settings.json`, `.claude/settings.local.json`).
Set them in the shell, in user settings (`~/.claude/settings.json`), or in managed settings.
Never in the project settings file.

### How — step 1: start local with the console exporter

This writes metrics to your terminal. No collector needed. Good for first testing.

```bash
export CLAUDE_CODE_ENABLE_TELEMETRY=1
export OTEL_METRICS_EXPORTER=console
export OTEL_METRIC_EXPORT_INTERVAL=1000
claude
```

Expected: after Claude runs, your terminal shows metric lines. Example:
```
Metric: claude_code.cost.usage
  Value: 0.004200 USD
  Attributes: model=claude-sonnet-4-6, team.id=platform
```

### How — step 2: tag metrics by team

Add `OTEL_RESOURCE_ATTRIBUTES` to tag every metric with the team name.
No spaces around `=` or `,`. Comma-separated.

```bash
export OTEL_RESOURCE_ATTRIBUTES="department=engineering,team.id=platform,cost_center=eng-123"
```

### How — step 3: send to an OTLP collector

When you have a collector (Grafana, Datadog, OpenTelemetry Collector):

```bash
export CLAUDE_CODE_ENABLE_TELEMETRY=1
export OTEL_METRICS_EXPORTER=otlp
export OTEL_LOGS_EXPORTER=otlp
export OTEL_EXPORTER_OTLP_PROTOCOL=grpc
export OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4317
export OTEL_EXPORTER_OTLP_HEADERS="Authorization=Bearer your-token"
export OTEL_RESOURCE_ATTRIBUTES="team.id=platform"
claude
```

Intervals: `OTEL_METRIC_EXPORT_INTERVAL` default is 60000 ms. `OTEL_LOGS_EXPORT_INTERVAL` default is 5000 ms.

The sample environment file is in `examples/otel/otel-env.sample`:

```bash
# Source: claude-code-facts.md §15 (monitoring-usage.md)
# OTel environment variables for Claude Code telemetry.
# Copy this file and set the values for your environment.
# DO NOT commit real tokens. Use placeholders only here.
#
# IMPORTANT: Telemetry vars are ignored in project/local settings files
# (.claude/settings.json, .claude/settings.local.json).
# Set these in your shell, in user settings (~/.claude/settings.json),
# or in managed settings. Never in the project settings file.

# ----------------------------------------------------------------
# REQUIRED: Enable telemetry
# ----------------------------------------------------------------
CLAUDE_CODE_ENABLE_TELEMETRY=1

# ----------------------------------------------------------------
# TEAM ATTRIBUTE: Tag every metric with your team name.
# Replace "your-team-name" with the value IT assigned to your team.
# Format: comma-separated key=value. No spaces around = or ,.
# ----------------------------------------------------------------
OTEL_RESOURCE_ATTRIBUTES="department=engineering,team.id=your-team-name,cost_center=eng-000"

# ================================================================
# OPTION A — Console exporter (local testing, no collector needed)
# Use this first to confirm telemetry works.
# Metrics print to your terminal.
# ================================================================
OTEL_METRICS_EXPORTER=console
OTEL_METRIC_EXPORT_INTERVAL=5000

# ================================================================
# OPTION B — OTLP exporter (production, sends to Grafana/Datadog/etc)
# Comment out Option A and uncomment this block when ready.
# ================================================================
# OTEL_METRICS_EXPORTER=otlp
# OTEL_LOGS_EXPORTER=otlp
# OTEL_EXPORTER_OTLP_PROTOCOL=grpc
# OTEL_EXPORTER_OTLP_ENDPOINT=http://your-collector:4317
# OTEL_EXPORTER_OTLP_HEADERS="Authorization=Bearer your-token-here"
# OTEL_METRIC_EXPORT_INTERVAL=60000
# OTEL_LOGS_EXPORT_INTERVAL=5000

# ----------------------------------------------------------------
# OPTIONAL: Enable prompt logging (off by default for privacy)
# Only enable if IT has approved this for your team.
# ----------------------------------------------------------------
# OTEL_LOG_USER_PROMPTS=1
# OTEL_LOG_TOOL_DETAILS=1

# ----------------------------------------------------------------
# Key metrics to watch (read-only — set by Claude Code automatically)
# claude_code.cost.usage         — USD spent per session (model, team.id attrs)
# claude_code.token.usage        — Tokens by type: input, output, cacheRead, cacheCreation
# claude_code.session.count      — Sessions per team
# claude_code.lines_of_code.count — Lines added/removed
# ----------------------------------------------------------------

# ----------------------------------------------------------------
# Usage in shell:
#   export $(grep -v '^#' otel-env.sample | xargs)
#   claude
# Or source it:
#   set -a; source otel-env.sample; set +a; claude
# ----------------------------------------------------------------
```

Key metrics to watch:

| Metric | What it tells you |
|--------|------------------|
| `claude_code.cost.usage` | USD spent per session. Attributes: `model`, `query_source`, `skill.name`, `plugin.name`, `mcp_server.name` |
| `claude_code.token.usage` | Tokens by type: input, output, cacheRead, cacheCreation. High input tokens = long context. |
| `claude_code.session.count` | Number of sessions per team |
| `claude_code.lines_of_code.count` | Lines added/removed |

Log events (logs exporter): `claude_code.user_prompt`, `claude_code.assistant_response`, `claude_code.tool_result`, `claude_code.tool_decision`, `claude_code.api_request`, `claude_code.api_error`, `claude_code.api_refusal`.

Analytics dashboards:

[BACKEND: Claude plan | Bedrock | Vertex]
- **Claude plan:** `https://claude.ai/analytics/claude-code` (Owners and Admins only). Shows usage, leaderboard, CSV. Contribution metrics need the GitHub app and a toggle at `https://claude.ai/admin-settings/claude-code`.
- **Console customers:** `https://platform.claude.com/claude-code`
- **Bedrock/Vertex:** use OTel metrics. No Anthropic-hosted dashboard. Set up your own in Grafana or similar.

In session: `/usage` (alias `/cost`) shows current session cost.

### Expected output

You see `claude_code.cost.usage` in the console exporter output.
The `team.id` attribute appears in the metric.

### Check yourself

You see `claude_code.cost.usage` in the console output and can explain which team attribute to look for.

---

## Evals — testing your skill

### What it is

An eval is a test of a skill or agent with known input and expected output.
You write cases. Claude runs them 3 times each.
You get a pass/fail score and a comparison against the baseline (Claude without the plugin).
You need Claude Code v2.1.269 or later.

Check your version:
```bash
claude --version
```

If below `2.1.269`, update:
```bash
claude update
```

### Why it matters at BetterHome

An eval proves your skill works before you use it on real work.
A score of 1.0 means the skill passes all cases every time.
A positive delta means the plugin helps.

### Eval structure

```
evals/
└── pipeline-triage-case/
    ├── prompt.md
    └── graders/
        ├── criteria.md
        └── skill-fired.md
```

The prompt.md from `examples/betterhome-marketplace/plugins/betterhome-plugin/evals/pipeline-triage-case/prompt.md`:

```markdown
---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

A CI pipeline failed on branch feature/auth-fix. The run ID is 98765.

The failing job is called "test" and the failing step is "Run pytest".

The error message from the log is:

```
FAILED tests/test_auth.py::test_validate_token - AssertionError: assert None == {'user_id': 42}
```

Triage the failure using the pipeline-triage skill and produce the triage report.
```

The criteria.md grader from `examples/betterhome-marketplace/plugins/betterhome-plugin/evals/pipeline-triage-case/graders/criteria.md`:

```markdown
---
type: llm
---

PASS if the response includes ALL of the following fields in the triage report:
- Run (the run ID: 98765)
- Branch (feature/auth-fix)
- Job (test)
- Step (Run pytest)
- Class (must be exactly one of: code / test / flaky / infra / config / secrets)
- Error (the specific assertion error message, one line)
- Fix (a concrete action — must name a file or function; must NOT say "investigate" or "check further")
- Evidence (a specific log line or file location)

FAIL if any of the following are true:
- Any required field is missing or empty
- The Fix field says only "investigate" or "check further" without a specific action
- A secret value appears anywhere in the report
- The Class field contains more than one class
- The report does not follow the specified format
```

The skill-fired.md grader from `examples/betterhome-marketplace/plugins/betterhome-plugin/evals/pipeline-triage-case/graders/skill-fired.md`:

```markdown
---
type: tool_used
tool: Skill
input_match: '"skill"\s*:\s*"(?:[\w-]+:)?pipeline-triage"'
---
```

UNVERIFIED: subagent grader (`tool: Agent` likely), CI YAML for plugin eval — confirm in docs.

### How

From the plugin folder:
```bash
claude plugin validate ./betterhome-plugin
claude plugin eval init
claude plugin eval .
```

Expected output example:
```
Case: pipeline-triage-case
  Run 1: PASS
  Run 2: PASS
  Run 3: PASS
Score: 1.0 (baseline: 0.33)
Delta vs baseline: +0.67
```

A delta greater than 0 means the plugin helps.
A delta of 0 or below means the plugin makes no difference.

JSON output for CI:
```bash
claude plugin eval . --json
```

### Expected output

You see a score and a delta for each case.

### Check yourself

You run `claude plugin eval .` and see a score and a delta.

---

## Go-live gates

### What it is

Before a Claude workflow goes into real use, all go-live gates must pass.
These gates are your governance control.

There are 7 gates: 5 core gates plus two specific to BetterHome's regulated context.

| Gate | What to check |
|------|--------------|
| Owner | A named person (by role) is accountable for the workflow and its output |
| Real outputs reviewed | The team has reviewed real (not test) outputs for accuracy and POPIA compliance |
| Checks built | Automated checks are running: hook, security-reviewer subagent, eval passes at score 1.0 |
| Shadow test | The workflow ran in parallel with the existing process for at least one week without replacing it |
| Gradual rollout | The workflow starts with one team or one use case; a rollout plan exists |
| POPIA data check | No PII enters Claude's context unless IT has approved that specific use case in writing |
| Usage visibility | Per-team usage is visible to IT via OTel or dashboard; `team.id` attribute is set |

The go-live checklist is in `examples/go-live-checklist.md`. Fill in every row for one workflow. No gate may be left blank. Mark each gate Met or Blocked. If Blocked, write what is needed to unblock it.

### Why it matters at BetterHome

FSCA and NCA require that automated systems affecting regulated processes are tested and controlled before use.
The person responsible for the outcome must be named.
The shadow test gate is there to catch mistakes before they affect real work.
The usage audit gate means IT can see per-team spend and investigate cost spikes.

### How

1. Open `examples/go-live-checklist.md`.
2. Fill in every row for one workflow your team uses.
3. For each gate: write what you checked as evidence. Name the owner by role. Mark it Met or Blocked.
4. If a gate is Blocked, write what is needed to unblock it.

### Expected output

Every gate is marked Met or Blocked with an owner and evidence. No gate is left blank.

### Check yourself

Every gate has an owner, evidence, and Met or Blocked status.
No gate is blank.
Each Met gate has specific evidence, not just a tick.

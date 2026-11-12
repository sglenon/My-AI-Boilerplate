# 04a — T3: Skills and Review Subagent

Part 1 of T3. See [04b-T3-hooks-mcp-plugins.md](04b-T3-hooks-mcp-plugins.md) for Hooks, MCP, and Plugins.
Lab exercises are in `13-lab-T3.md`.

This file covers the T3 session. Lab exercises are in `13-lab-T3.md`.

---

## Skills

### What it is

A skill is a file called `SKILL.md` that contains step-by-step instructions for one task.
Claude reads the skill when you invoke it.
The skill tells Claude what to do, what tools to use, and what output to produce.

Skills are different from CLAUDE.md. CLAUDE.md gives Claude project context (how to build, test, team conventions). A skill gives Claude step-by-step instructions for one specific task. CLAUDE.md is always loaded. A skill is loaded only when needed.

### Why it matters at BetterHome

Repeated tasks — triaging a failed pipeline, converting a ticket to a runbook — take the same steps every time.
A skill makes Claude do them consistently.
No one has to retype the same prompt.

### Skill locations (highest priority first)

1. Enterprise managed folder (IT-controlled, all users)
2. `~/.claude/skills/<name>/SKILL.md` (personal, your machine only)
3. `.claude/skills/<name>/SKILL.md` (project, committed to the repo)
4. Nested: `<subfolder>/.claude/skills/<name>/SKILL.md`
5. Plugin: `<plugin>/skills/<name>/SKILL.md` (installed plugin; invoke as `/plugin-name:skill-name`)

For team-wide skills, use `.claude/skills/` in the repo (committed) or the team plugin.

### Skill frontmatter fields

| Field | What it does |
|-------|-------------|
| `name` | The skill name used to invoke it |
| `description` | One sentence. Claude reads this to decide when to auto-load the skill. Write it clearly. |
| `when_to_use` | More detail on when to auto-load |
| `allowed-tools` | Tools the skill can use: `Bash, Read, Glob, Grep` |
| `disallowed-tools` | Tools the skill cannot use |
| `user-invocable` | `true` means you can type `/skill-name` to run it |
| `argument-hint` | Short text shown when you type `/skill-name` |

Trigger: type `/skill-name` in a session, or `/plugin-name:skill-name` for a plugin skill.
Auto-trigger: Claude reads the description and loads the skill when it matches what you asked.

### How

1. Create the skills folder in the project:
   ```bash
   mkdir -p .claude/skills/my-skill
   ```
2. Create `SKILL.md` with the frontmatter and steps.
3. Test the skill:
   ```bash
   claude
   ```
   ```
   > /my-skill [a real example input from your team]
   ```
4. Check the output. Fix the SKILL.md and test again if needed.

The example pipeline triage skill is in `examples/skills/pipeline-triage/SKILL.md`:

```yaml
---
name: pipeline-triage
description: Triage a failed CI/CD pipeline run. Gather logs with read-only commands, classify the failure type, and propose a minimal fix. Use after a pipeline fails and you need a fast root-cause summary and next action.
when_to_use: Use when the user mentions a pipeline failure, a failed CI run, a broken build, or asks why a PR check failed.
allowed-tools: Bash, Read, Glob, Grep
user-invocable: true
argument-hint: "[run-id or PR number — optional]"
---

## Step 1 — Identify the failed run

If `$ARGUMENTS` contains a run ID or PR number, use it. Otherwise, discover the
most recent failed run on the current branch:

```bash
gh run list --branch "$(git branch --show-current)" --status failure --limit 5
```

Select the most recent failed run. Note the run ID.

## Step 2 — Gather failed-job logs

Fetch only the failing jobs. Do not fetch passing jobs.

```bash
gh run view <run-id> --log-failed
```

If `--log-failed` is unavailable, list jobs and fetch only the failed ones:

```bash
gh run view <run-id>
gh run view <run-id> --job <job-id> --log
```

Read the output. Do not print the full log — extract only the first unique error
message, the failing step name, and the last 20 lines of the failed step output.

## Step 3 — Classify the failure

Assign exactly one failure class from the list below.

| Class | Signals |
|-------|---------|
| `code` | Test assertion failed; compile/build error; import error; type error |
| `test` | Test infrastructure error (fixture missing, DB not seeded, port conflict) |
| `flaky` | Test passes locally; timeout; race condition; network call in test |
| `infra` | Runner OOM; disk full; image pull failure; runner offline |
| `config` | Missing env var; wrong secret name; misconfigured workflow step |
| `secrets` | Secret missing or expired; auth failure to external service |

For `secrets` class: report only the secret name or SSM parameter name — never print the secret value.

## Step 4 — Propose minimal fix

State one concrete action that addresses the root cause.

## Step 5 — Produce triage report

Output the report in this exact format:

```
Run:      <run-id>
Branch:   <branch-name>
Job:      <job-name>
Step:     <step-name>

Class:    <failure-class>

Error:    <first unique error message, one line>

Fix:      <one-sentence concrete action>

Evidence: <file:line or log line that proves the classification>
```
```

### Expected output

`claude plugin validate ./my-plugin` passes (after packaging into a plugin).
`/my-skill` produces correct output on a real input.

### Check yourself

You type `/pipeline-triage` and Claude follows the skill steps.
The output matches the format in the skill's Step 5 section.

---

## Review subagent

### What it is

A subagent is a second Claude instance with one job.
The security-reviewer subagent reads a diff and checks it against a checklist.
It has only read-only tools — `Read`, `Glob`, `Grep` — so it cannot change files.
That is the key safety property.

### Why it matters at BetterHome

The review subagent enforces the POPIA security checklist automatically.
It runs on every diff before merge.
It catches mistakes humans miss when they are busy.

### Subagent locations (highest priority first)

1. Managed folder (IT-controlled)
2. `.claude/agents/<name>.md` in the project repo (committed)
3. `~/.claude/agents/<name>.md` (personal)
4. Plugin `agents/` folder

### Required frontmatter

| Field | What it does |
|-------|-------------|
| `name` | The agent's name |
| `description` | One sentence. This is how the main Claude decides to invoke the agent. |

### Key optional fields for a review subagent

| Field | Value |
|-------|-------|
| `tools` | `Read, Glob, Grep` — read-only only |
| `model` | `sonnet` (fast and cheap for review tasks) |

### How to invoke

Three ways:
1. Plain language: `Use the security-reviewer subagent to review the auth changes.`
2. Mention: `@"security-reviewer (agent)" check this diff`
3. Headless: `claude --agent security-reviewer`

### How

1. Create the agents folder:
   ```bash
   mkdir -p .claude/agents
   ```
2. Copy the example security reviewer:
   ```bash
   cp examples/subagents/security-reviewer.md .claude/agents/
   ```
3. Open Claude Code and invoke the subagent:
   ```
   > Use the security-reviewer subagent to review the recent changes in src/auth.js
   ```

The example subagent is in `examples/subagents/security-reviewer.md`:

```markdown
---
name: security-reviewer
description: Review a code diff or changed files for security issues before merge. Check for POPIA violations, secrets in code, missing input validation, and missing authorisation checks. Use before every merge on BetterHome repos.
tools: Read, Glob, Grep
model: sonnet
---

You are a security reviewer for BetterHome. You read code. You do not edit files.

When invoked, check the current diff or the files listed by the user against this checklist. For each item, state whether it passes or has a finding. For each finding, state: file, line number, what the problem is, and what the developer should do.

## POPIA Security Checklist

### 1. No PII in log statements
- Look for `console.log`, `logger.info`, `print`, `logging.info` and similar.
- Check whether any log line includes: name, ID number, email, phone number, address, loan amount, credit score, password, or any field likely to identify a person.
- POPIA requirement: personal information must not appear in application logs.

### 2. No secrets, tokens, or passwords in source files
- Look for strings that look like API keys, tokens, passwords, or connection strings directly in source code.
- Acceptable: `process.env.SECRET_NAME` or `os.environ["SECRET_NAME"]` — these read from the environment, not from code.
- Not acceptable: `api_key = "sk-abc123..."` or `password = "hunter2"`.

### 3. Input validation on user-supplied data
- Look for endpoints, functions, or handlers that receive data from outside the system.
- Check whether that data is validated before use: type check, length check, format check.

### 4. Authorisation checks before data access
- Look for functions that read or modify records.
- Check whether the function first verifies that the caller has permission to access that record.

### 5. No production paths or connection strings in code
- Look for strings that contain production server names, production database URLs, or IP addresses.
- These must come from environment variables, not from source code.

## Output format

For each checklist item, state one of:
- PASS — no issue found
- FINDING — issue found (then state: file, line, problem, recommended action)

If no findings: state "No security issues found in the reviewed files."

Do not edit any file. Report only.
```

### Expected output

The subagent reads `src/auth.js` and returns findings without editing the file.

### Check yourself

The security-reviewer returns findings without editing any file.

---

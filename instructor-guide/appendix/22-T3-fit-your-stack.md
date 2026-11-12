# T3 — Fit it to your stack — Instructor Guide

## 0. At a glance

| Item | Detail |
|------|--------|
| Who | BetterHome IT and development team |
| Length | 90 minutes |
| What the team leaves with | Team plugin: skill(s) + review subagent + blocking hook (+ MCP scope note) |
| The one regulated control | POPIA and secrets rules are enforced in code (hook + review subagent), not only in policy |
| Backend-dependent parts | None for skills/hooks/subagents. MCP server URLs may differ per environment. |

---

## 1. Learn it yourself first

Work through each concept below before the session. Allow 90 minutes total.

---

### 1.1 Skills

**What it is.**
A skill is a file called `SKILL.md` that contains step-by-step instructions for one task. Claude reads the skill when you invoke it. The skill tells Claude what to do, what tools to use, and what output to produce.

**Why BetterHome cares.**
Repeated tasks — triaging a failed pipeline, converting a ticket to a runbook — take the same steps every time. A skill makes Claude do them consistently. No one has to retype the same prompt.

**Skill locations.**
Claude finds skills in these places (highest priority first):

1. Enterprise managed folder (IT-controlled, all users)
2. `~/.claude/skills/<name>/SKILL.md` (personal, your machine only)
3. `.claude/skills/<name>/SKILL.md` (project, committed to the repo)
4. Nested subfolder: `<subfolder>/.claude/skills/<name>/SKILL.md`
5. Plugin: `<plugin>/skills/<name>/SKILL.md` (installed plugin)

For team-wide skills, use `.claude/skills/` in the repo (committed) or the team plugin (Section 1.5 below).

**Skill frontmatter fields.**
The YAML block at the top of SKILL.md controls how Claude loads and runs the skill.

Required fields:

| Field | What it does |
|-------|-------------|
| `name` | The skill name used to invoke it. Example: `pipeline-triage` |
| `description` | One sentence. Claude reads this to decide when to auto-load the skill. Write it clearly. |

Optional fields you will use:

| Field | What it does |
|-------|-------------|
| `when_to_use` | More detail on when to auto-load. |
| `allowed-tools` | Tools the skill can use. Example: `Bash, Read, Glob` |
| `disallowed-tools` | Tools the skill cannot use. Use this to prevent edits. |
| `user-invocable` | `true` means the user can type `/skill-name` to run it. |
| `argument-hint` | Short text shown when the user types `/skill-name`. |

**Trigger.**
Two ways to trigger a skill:
1. Auto: Claude reads the description and loads the skill when it matches what you asked.
2. Manual: type `/skill-name` in a session, or `/plugin-name:skill-name` for a plugin skill.

**Self-practice steps.**

```bash
# 1. Create the skills folder in the practice repo
mkdir -p practice-repo/.claude/skills/pipeline-triage
```

```bash
# 2. Create the skill file
cat > practice-repo/.claude/skills/pipeline-triage/SKILL.md << 'EOF'
---
name: pipeline-triage
description: Triage a failed CI/CD pipeline run. Use after a pipeline fails and you need a fast root-cause summary and next action.
allowed-tools: Bash, Read, Glob, Grep
user-invocable: true
argument-hint: "[run-id or PR number]"
---

## Step 1 — Find the failed run

If $ARGUMENTS contains a run ID or PR number, use it. Otherwise run:

```bash
gh run list --branch "$(git branch --show-current)" --status failure --limit 5
```

## Step 2 — Gather logs

```bash
gh run view <run-id> --log-failed
```

## Step 3 — Classify the failure

One of: code / test / flaky / infra / config / secrets.

## Step 4 — Propose a fix

One concrete action.

## Step 5 — Report

Run: <run-id>
Class: <class>
Error: <first unique error, one line>
Fix: <one sentence>
EOF
```

```bash
# 3. Open Claude and test the skill
cd practice-repo
claude
```

```
# 4. Invoke the skill manually
> /pipeline-triage
```

Expected: Claude reads the skill and asks for a run ID or starts looking for recent failures.

**Time needed:** 15 minutes.

**Check: you can do it when** you type `/pipeline-triage` and Claude follows the skill steps.

---

### 1.2 Review subagent

**What it is.**
A subagent is a second Claude instance with one job. The review subagent reads a diff and checks it against a checklist. It has only read-only tools — `Read`, `Glob`, `Grep` — so it cannot change files. That is the key safety property.

**Why BetterHome cares.**
The review subagent enforces the POPIA security checklist automatically. It runs on every diff before merge. It catches mistakes humans miss when they are busy.

**Subagent file location.**
`.claude/agents/<name>.md` in the project repo (committed). Or `~/.claude/agents/<name>.md` for personal use.

**Required frontmatter fields.**

| Field | What it does |
|-------|-------------|
| `name` | The agent's name. Example: `security-reviewer` |
| `description` | One sentence. This is how the main Claude decides to invoke the agent. |

**Key optional fields for a review subagent.**

| Field | Value to use |
|-------|-------------|
| `tools` | `Read, Glob, Grep` — read-only only |
| `model` | `sonnet` (fast and cheap for review tasks) |

**Invoke a subagent.**
Three ways:
1. Ask in plain language: `Use the security-reviewer subagent to review the auth changes.`
2. Type `@"security-reviewer (agent)" check this diff`
3. Run headless: `claude --agent security-reviewer`

**Self-practice steps.**

```bash
# 1. Create the agents folder
mkdir -p practice-repo/.claude/agents
```

```bash
# 2. Create the security reviewer agent file
cat > practice-repo/.claude/agents/security-reviewer.md << 'EOF'
---
name: security-reviewer
description: Review a code diff for security issues. Check for POPIA violations, secrets in code, missing input validation, and missing authorisation checks. Use before every merge.
tools: Read, Glob, Grep
model: sonnet
---

You are a security reviewer. You only read code. You never edit files.

When invoked, check the current diff or the files listed by the user against this checklist:

1. No PII in log statements (POPIA requirement).
2. No secrets, tokens, or passwords in source files.
3. Input validation present on all user-supplied data.
4. Authorisation checks present before any data access.
5. No production paths or connection strings in code.

For each finding, state: file, line number, what the problem is, and what to do.
If no findings, state: "No security issues found."
EOF
```

```bash
# 3. Test the subagent
cd practice-repo
claude
```

```
# 4. Invoke the subagent
> Use the security-reviewer subagent to review the recent changes in src/auth.js
```

Expected: Claude delegates to the security-reviewer. The reviewer reads auth.js and returns findings. It does not edit the file.

**Time needed:** 15 minutes.

**Check: you can do it when** the security-reviewer returns findings without editing any file.

---

### 1.3 Hooks

**What it is.**
A hook is a script that runs before or after a Claude action. If the script exits with code 2, Claude blocks the action and shows the reason. Exit 0 means the action proceeds.

**Why BetterHome cares.**
Hooks enforce rules in code, not just in policy. The block-secrets hook stops Claude from reading `.env`, `secrets/`, or any path matching a production pattern — even if someone asks Claude to do it.

**Hook configuration schema.**
Hooks live in the `hooks` key of a settings file. The structure:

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

Key event names:
- `PreToolUse` — runs before Claude calls a tool. This is where you block.
- `PostToolUse` — runs after a tool call.

**Exit codes.**
- Exit `0` — allow. Claude continues.
- Exit `2` — block. Claude shows the stderr message to the user.
- Other codes — non-blocking error. Claude continues but logs.

**Matcher values.**
- `"*"` or `""` — matches all tools.
- `"Bash"` — matches the Bash tool only.
- `"Edit|Write"` — matches Edit or Write tools.
- `"Read"` — UNVERIFIED as a matcher value. Test with `/hooks` and the debug log before using in production.

**Input to the script.**
Claude sends JSON on stdin. You read it with `jq`. The key fields:
- `tool_input.command` — the Bash command (for Bash events)
- `tool_input.file_path` — the file path (for Read/Edit events)

**The block-secrets script (from facts §10).**

```bash
#!/bin/bash
# Blocks Bash commands and file reads that touch secret or production paths.
# Exit 2 blocks the tool call. The reason goes to stderr.
input=$(cat)
cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
path=$(jq -r '.tool_input.file_path // empty' <<<"$input")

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

**Primary control is deny rules.**
The `permissions.deny` list in settings is the documented control for blocking file reads. The hook adds a second check for Bash commands. Use both.

**Self-practice steps.**

```bash
# 1. Create the hooks folder and script
mkdir -p practice-repo/.claude/hooks
cp instructor-guide/examples/hooks/block-secrets.sh practice-repo/.claude/hooks/
chmod +x practice-repo/.claude/hooks/block-secrets.sh
```

```bash
# 2. Add hook config to project settings
# Edit practice-repo/.claude/settings.json — add the hooks block.
# See instructor-guide/examples/hooks/settings-hooks.json for the full example.
```

```bash
# 3. Test the hook
cd practice-repo
claude
```

```
# 4. Try to read the .env file — Claude should block it
> Read the .env file
```

Expected output: Claude is blocked. You see a message like:
```
Blocked: file path matches protected pattern: ./.env
```

```
# 5. Check hooks status in a session
> /hooks
```

Expected: Claude lists active hooks.

**Time needed:** 20 minutes.

**Check: you can do it when** Claude blocks an attempt to read `.env` or `secrets/`.

---

### 1.4 MCP — connecting a server

**What it is.**
MCP (Model Context Protocol) is a standard way to connect Claude to external systems — databases, Jira, GitHub, internal APIs. Each connected server provides tools Claude can call. The scope (what the server can do) is set when you add it.

**Why BetterHome cares.**
BetterHome connects Claude to approved internal systems. The scope must be read-only where data is sensitive. A write scope on a production database is a risk.

**Add a server.**

```bash
# Add an HTTP MCP server at project scope (committed to .mcp.json)
claude mcp add --transport http my-server https://api.example.com/mcp --scope project
```

```bash
# Add a local stdio server at local scope (not committed)
claude mcp add --transport stdio my-db -- npx -y some-mcp-server
```

**Scope options.**

| Scope | Stored in | Shared |
|-------|-----------|--------|
| `local` | `~/.claude.json` per project | No |
| `project` | `.mcp.json` | Yes (commit it) |
| `user` | `~/.claude.json` all projects | No |

**Check what servers are connected.**

```bash
# List all MCP servers
claude mcp list
```

```
# In a session
> /mcp
```

**Confirm read-only scope.**
After connecting, ask the server what tools it provides. If it offers write tools and BetterHome data is sensitive, do not approve those tools. Set `--scope local` to avoid committing a write-access server to the repo.

**Self-practice steps.**

```bash
# 1. Check what servers are configured
claude mcp list
```

Expected: list of server names, types, and URLs.

```bash
# 2. If no server is configured, add the example server
claude mcp add --transport http example-ro https://api.example.com/mcp --scope local
```

```
# 3. In a session, check /mcp
> /mcp
```

Expected: Claude lists connected servers and their status.

```
# 4. Try a tool that writes to an off-limits source (the IT team has a test here)
> (use the tool that the IT team configured to be blocked)
```

Expected: the write is refused (either by scope or by deny rules).

**Time needed:** 15 minutes.

**Check: you can do it when** you can list connected servers and explain what each one can and cannot do.

---

### 1.5 Plugins

**What it is.**
A plugin is a folder that packages a team's skills, subagents, hooks, and MCP config into one installable unit. When you install a plugin, all its contents are available. Teammates install it once; the committed entry in settings tells Claude which plugin to use.

**Why BetterHome cares.**
The team plugin is the deliverable from T1–T3. It packages everything into one place that IT can review, approve, and distribute to all team members.

**Plugin folder layout.**

```
betterhome-plugin/
├── .claude-plugin/
│   └── plugin.json          # only file inside .claude-plugin/
├── skills/
│   └── pipeline-triage/
│       └── SKILL.md
├── agents/
│   └── security-reviewer.md
├── hooks/
│   └── hooks.json           # { "hooks": { ... } }
└── .mcp.json
```

**plugin.json fields.**

```json
{
  "name": "betterhome-plugin",
  "description": "BetterHome team plugin: pipeline triage, security reviewer, secrets hook",
  "version": "1.0.0",
  "author": { "name": "BetterHome IT" }
}
```

**Validate, test, install.**

```bash
# Validate the plugin structure
claude plugin validate ./betterhome-plugin
```

Expected: `Plugin valid.` or a list of errors to fix.

```bash
# Test the plugin without installing
claude --plugin-dir ./betterhome-plugin
```

Expected: Claude starts with the plugin loaded. Skills and agents are available.

```bash
# Install at project scope (committed to .claude/settings.json)
claude plugin install betterhome-plugin@betterhome-marketplace --scope project
```

```bash
# Each teammate runs this once after the entry is committed
claude plugin install betterhome-plugin@betterhome-marketplace
```

**Marketplace (for team sharing).**
Put the plugin inside a marketplace folder. The layout (from facts §12):

```
betterhome-marketplace/
├── .claude-plugin/
│   └── marketplace.json    # lists the plugin; "source": "./plugins/betterhome-plugin"
└── plugins/
    └── betterhome-plugin/
        └── ...             # the plugin folder
```

Add the marketplace to a Git repo, then teammates add it with:

```bash
claude plugin marketplace add your-org/plugins
```

The example is in `instructor-guide/examples/betterhome-marketplace/`.

UNVERIFIED: exact JSON shape of `enabledPlugins` and `extraKnownMarketplaces` — confirm in docs.

**Default pattern for this session.**
Build one worker (the main Claude) plus one review subagent. The review subagent goes in the plugin's `agents/` folder. Multi-agent orchestration (master/worker/commit) is advanced — see `orchestration/core/.claude/agents/` for the reference implementation.

**Self-practice steps.**

```bash
# 1. Create the plugin folder structure
mkdir -p my-plugin/.claude-plugin
mkdir -p my-plugin/skills/pipeline-triage
mkdir -p my-plugin/agents
mkdir -p my-plugin/hooks
```

```bash
# 2. Write plugin.json
cat > my-plugin/.claude-plugin/plugin.json << 'EOF'
{
  "name": "my-plugin",
  "description": "Team plugin: skills and security reviewer",
  "version": "1.0.0",
  "author": { "name": "My Team" }
}
EOF
```

```bash
# 3. Copy the skill and agent files you built in sections 1.1 and 1.2
cp practice-repo/.claude/skills/pipeline-triage/SKILL.md my-plugin/skills/pipeline-triage/
cp practice-repo/.claude/agents/security-reviewer.md my-plugin/agents/
```

```bash
# 4. Copy the hooks config
cp instructor-guide/examples/betterhome-marketplace/plugins/betterhome-plugin/hooks/hooks.json my-plugin/hooks/hooks.json
```

```bash
# 5. Validate
claude plugin validate ./my-plugin
```

```bash
# 6. Test
claude --plugin-dir ./my-plugin
```

**Time needed:** 20 minutes.

**Check: you can do it when** `claude plugin validate ./my-plugin` passes and `claude --plugin-dir ./my-plugin` starts with no errors.

---

## 2. Prepare before the session

- [ ] Practice repo is set up per 02-practice-lab-setup.md. The PII `console.log` in `src/auth.js` `login()` is in place (and the `// BUG` comment is removed).
- [ ] `block-secrets.sh` is in the repo and `chmod +x` is set.
- [ ] You have done every self-practice step above.
- [ ] Projector and screen share ready.
- [ ] Know the team's repo structure so you can suggest a real skill topic.
- [ ] Have the pipeline-triage SKILL.md ready to show (from Section 1.1 or examples/skills/).
- [ ] Run `claude plugin validate instructor-guide/examples/betterhome-marketplace/plugins/betterhome-plugin` on the example plugin. Fix any errors.
- [ ] IT: confirm which MCP server is approved for the lab (Exercise 3).

---

## 3. Run sheet

| Time | What to SAY | What to SHOW | Watch for |
|------|-------------|--------------|-----------|
| 0–10 | "Last week you used the daily loop on a real ticket. Today you will package what you know into a team plugin." | T2 artifacts (branch, review note). | Participants who skipped homework — have them use the practice repo. |
| 10–13 | "A skill is a SKILL.md file. Claude reads it and follows the steps. Let me show you one." | Show `examples/skills/pipeline-triage/SKILL.md`. Explain frontmatter: name, description, allowed-tools, user-invocable. | Questions about the difference between SKILL.md and CLAUDE.md — explain: CLAUDE.md is project context; SKILL.md is task steps. |
| 13–17 | "Now I add the skill to the project and invoke it. The description field controls auto-loading." | Live: copy the skill file into `.claude/skills/`. Open `claude`. Type `/pipeline-triage`. | Skill not found — check the folder path: `.claude/skills/pipeline-triage/SKILL.md`. |
| 17–21 | "The review subagent checks every diff. It can only read — not edit. That is the safety property." | Live: show `examples/subagents/security-reviewer.md`. Point out `tools: Read, Glob, Grep`. Invoke it on a small change. | Subagent not found — check `.claude/agents/security-reviewer.md` exists. |
| 21–26 | "The hook blocks secrets and production paths. Exit 2 means block. Deny rules are the primary control." | Live: show `block-secrets.sh`. Show hook config. Try: "Read the .env file." Show block message. Then show deny rules in settings. | Hook not running — confirm `chmod +x`. Note: "Read" matcher is UNVERIFIED — deny rules are primary. |
| 26–30 | "MCP connects Claude to approved systems. Add, list, check scope. Plugin packages everything." | Live: `claude mcp list`. Then: `claude plugin validate instructor-guide/examples/betterhome-marketplace/plugins/betterhome-plugin`. `claude --plugin-dir instructor-guide/examples/betterhome-marketplace/plugins/betterhome-plugin`. | Questions about production databases — not in this session. Validation errors — check plugin.json and folder structure. |
| 30–80 | "Now you do it. Work through Exercise 1 (skill), then 2 (subagent + hook), then 3 (MCP scope). I will walk around." | Lab instructions on screen (Section 4). | Skills not loading — check description field. Hooks not blocking — check script exit code and JSON. |
| 80–90 | "What skill did you build? What did the security reviewer catch? Did the hook block?" | Whiteboard for share-out. Remind: homework is to package everything from T1–T3 into one team plugin. | |

---

## 4. Lab — as attendees see it

### Exercise 1 — Build a skill

Pick one repeated task your team does. Good options:
- Pipeline triage (use the pipeline-triage SKILL.md from examples/skills/ as a starting point)
- Ticket to runbook (use study-and-documentation/ticket-runbook/SKILL.md as a starting point)
- Code review checklist for your stack

Steps:

1. Create the skill folder:
   ```bash
   mkdir -p practice-repo/.claude/skills/my-skill
   ```

2. Write the SKILL.md. Use this minimal structure:
   ```yaml
   ---
   name: my-skill
   description: One sentence about when Claude should use this skill.
   allowed-tools: Read, Glob, Grep
   user-invocable: true
   argument-hint: "[what to pass as argument]"
   ---

   ## Step 1 — [action]

   [Instructions for step 1]

   ## Step 2 — [action]

   [Instructions for step 2]

   ## Output

   [Exact format for the output]
   ```

3. Test the skill on a real input:
   ```bash
   cd practice-repo
   claude
   ```
   ```
   > /my-skill [a real example input from your team]
   ```

4. Check the output. If it is wrong, fix the SKILL.md and test again.

**Done when:** The skill produces correct output on a real input from your team.

---

### Exercise 2 — Add a security-checklist review subagent and a blocking hook

**Part A: Review subagent**

1. Create the agents folder:
   ```bash
   mkdir -p practice-repo/.claude/agents
   ```

2. Copy the example security reviewer:
   ```bash
   cp instructor-guide/examples/subagents/security-reviewer.md practice-repo/.claude/agents/
   ```

3. The practice repo already has the planted PII log line in `src/auth.js` from the setup in `02-practice-lab-setup.md`. Confirm it is there:
   ```bash
   grep "console.log" practice-repo/src/auth.js
   ```
   Expected: a `console.log` line inside the `login()` function that logs username and password.

4. Invoke the subagent:
   ```
   > Use the security-reviewer subagent to review src/auth.js
   ```

5. Expected: the subagent flags **both** of the following:
   - (a) The `console.log` PII leak: `login()` logs `username` and `password` — a POPIA violation.
   - (b) Plain-text passwords stored in source code: the `users` object has credentials hard-coded as strings — a secrets-in-source finding.

**Part B: Blocking hook**

1. Copy the hook script:
   ```bash
   mkdir -p practice-repo/.claude/hooks
   cp instructor-guide/examples/hooks/block-secrets.sh practice-repo/.claude/hooks/
   chmod +x practice-repo/.claude/hooks/block-secrets.sh
   ```

2. Add the hook config to `.claude/settings.json`. Copy from `instructor-guide/examples/hooks/settings-hooks.json` and merge with your existing settings.

3. Test the block:
   ```
   > Read the .env file
   ```

   Expected: Claude is blocked. The message shows the blocked path.

   Also test:
   ```
   > Run cat secrets/id_rsa
   ```

   Expected: blocked.

**Done when:** The subagent flags the planted issue in auth.js AND the hook blocks the .env read.

---

### Exercise 3 — Connect one approved MCP server and confirm its scope

The IT team has approved one MCP server for this lab. Ask your instructor for the server URL.

1. Add the server at local scope (not committed):
   ```bash
   claude mcp add --transport http approved-server <URL-from-IT> --scope local
   ```

2. List all servers:
   ```bash
   claude mcp list
   ```

3. In a session, check what tools the server provides:
   ```
   > /mcp
   ```

4. Try a tool that reads data from the server. Confirm it works.

5. Try a tool that writes to an off-limits data source (the IT team has configured one to be blocked). Confirm it is refused.

6. Write a one-line scope note:
   ```
   Server: approved-server
   Can do: [list of read tools]
   Cannot do: [write tools blocked or not available]
   ```

**Done when:** You have a scope note showing what the server can and cannot do.

---

## 5. Expected results

| Exercise | Expected output |
|----------|----------------|
| 1 | SKILL.md file + correct output on a real input |
| 2 | Agent file + hook config + a log showing the hook blocked the .env read |
| 3 | Scope note with can-do and cannot-do list |

---

## 6. Common errors and fixes

| Symptom | Cause | Fix |
|---------|-------|-----|
| `/my-skill` returns "unknown command" | SKILL.md not in the right folder | Check `.claude/skills/my-skill/SKILL.md` — the folder name must match the name in frontmatter |
| Skill loads but does not follow the steps | Description field too vague | Rewrite description: be specific about when to use it |
| Security reviewer edits a file | Wrong tools in frontmatter | Set `tools: Read, Glob, Grep` only. Remove Write, Edit, Bash |
| Hook does not block .env | Script not executable | Run `chmod +x .claude/hooks/block-secrets.sh` |
| Hook settings.json is invalid JSON | Trailing comma or comment in JSON | Settings files are strict JSON — no comments, no trailing commas |
| Read matcher not working | UNVERIFIED behaviour | Use `permissions.deny` for file blocking; hook as a Bash-only check |
| `claude plugin validate` fails | Wrong folder structure | Check: `.claude-plugin/plugin.json` must exist; `hooks/hooks.json` not `hooks/settings.json` |
| Teammates cannot install plugin | Plugin not in marketplace | Add the plugin to a marketplace repo; run `claude plugin install` |

---

## 7. How to check "done when"

| Exercise | Check |
|----------|-------|
| 1 | Read the SKILL.md. Confirm frontmatter has `name`, `description`, `allowed-tools`. Then run `/my-skill` with a real input and read the output — it must match the format in the skill's Output section. |
| 2 | Ask to see: (a) the security-reviewer finding for the `console.log` PII leak in `login()`. (b) the security-reviewer finding for plain-text passwords in source code. (c) the hook block message for `.env`. All three must appear. |
| 3 | Read the scope note. It must name the server, list what it can do, and list at least one thing it cannot do. Confirm the write-block by showing the refused tool call. |

---

## 8. Questions attendees will ask

**Q: What is the difference between a skill and a CLAUDE.md instruction?**
A: CLAUDE.md gives Claude project context (how to build, test, team conventions). A skill gives Claude step-by-step instructions for one specific task. CLAUDE.md is always loaded. A skill is loaded only when needed.

**Q: Can the review subagent approve a PR?**
A: No. The subagent reads and reports. It does not have tools to approve or merge. A human must do that. This is the NCA/FSCA control from T2.

**Q: What if the hook blocks something Claude should be allowed to do?**
A: Tune the PATTERN in block-secrets.sh to be less broad. Test changes with a safe command before updating the shared settings.

**Q: Does "Read" work as a hook matcher?**
A: UNVERIFIED. The facts file does not confirm it. Use `permissions.deny` rules as the primary control for blocking file reads. Test the Read matcher in your environment with `/hooks` and the debug log before relying on it.

**Q: Can we have one plugin for all teams or one per team?**
A: One per team is safer. Different teams have different skills and different secrets patterns. A shared plugin must be reviewed by IT before distribution.

**Q: Where does multi-agent orchestration (master/worker/commit) fit?**
A: That is advanced. The default pattern for this session is one worker (main Claude) plus one review subagent. When your team is comfortable with that, see `orchestration/core/.claude/agents/` for the full master/worker/commit setup.

**Q: Can a skill call another skill?**
A: Skills can reference other skills in their body. See the `skills` frontmatter field for subagents. Advanced use — keep it simple for now.

---

## 9. The regulated control, explained simply

**Control: POPIA and secrets rules are enforced in code (hook + review subagent), not only in policy.**

**What the law wants.**
POPIA (Protection of Personal Information Act) requires that personal information is processed safely. FSCA requires that financial systems protect client data. A policy that says "do not log PII" is not enough — the system must enforce it technically.

**How the lab enforces it.**

Two enforcement points:

1. **The blocking hook.** When Claude tries to read `.env`, `secrets/`, or any path matching the production pattern, the hook exits with code 2 and blocks the action. Claude cannot bypass this — the hook runs at the OS level before Claude sees the file.

2. **The security-review subagent.** When Claude makes a code change, the subagent checks the diff for PII in logs, secrets in source, and missing authorisation checks. It reports findings before the PR is submitted.

Together: Claude cannot accidentally read a secret file, and if Claude writes code that logs PII, the reviewer catches it before merge.

**What to say if asked.**
"The law says you must protect personal information. 'We told developers not to log passwords' is not protection — it is a policy. The hook and the reviewer enforce it in code. Even if a developer forgets, the tool blocks or flags it. That is the technical control POPIA needs."

**Confirm with IT before the session.**
The deny rules in managed settings must include the same paths as the hook. If IT manages the deny list centrally, the team's `.claude/settings.json` can be simpler. Confirm this before the session.

# 04b — T3: Hooks, MCP, and Plugins

Part 2 of T3. See [04a-T3-skills-subagents.md](04a-T3-skills-subagents.md) for Skills and Review Subagent.
Lab exercises are in `13-lab-T3.md`.

## Hooks

### What it is

A hook is a script that runs before or after a Claude action.
If the script exits with code 2, Claude blocks the action and shows the reason.
Exit 0 means the action proceeds.

### Why it matters at BetterHome

Hooks enforce rules in code, not just in policy.
The block-secrets hook stops Claude from reading `.env`, `secrets/`, or any path matching a production pattern — even if someone asks Claude to do it.

### Hook configuration schema

Hooks live in the `hooks` key of a settings file:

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

Exit codes:
- Exit `0` — allow. Claude continues.
- Exit `2` — block. Claude shows the stderr message to you.
- Other codes — non-blocking error. Claude continues but logs.

Matcher values:
- `"*"` or `""` — matches all tools.
- `"Bash"` — matches the Bash tool only.
- `"Edit|Write"` — matches Edit or Write tools.
- `"Read"` — UNVERIFIED as a matcher value. Test with `/hooks` and the debug log before using in production. Use `permissions.deny` rules as the primary control for blocking file reads.

Input to the script: Claude sends JSON on stdin. Read it with `jq`. Key fields:
- `tool_input.command` — the Bash command (for Bash events)
- `tool_input.file_path` — the file path (for Read/Edit events)

`${CLAUDE_PROJECT_DIR}` = project root.

Default command timeout: 600 seconds.

The block-secrets hook is in `examples/hooks/block-secrets.sh`:

```bash
#!/bin/bash
# Source: claude-code-facts.md §10 (hooks-guide.md)
# Blocks Bash commands and file reads that touch secret or production paths.
# Exit 2 blocks the tool call. The reason goes to stderr.
# Exit 0 allows the tool call to continue.
#
# Usage: chmod +x block-secrets.sh
# Config: add to settings.json hooks.PreToolUse — see settings-hooks.json
#
# Note: "Read" as a matcher is UNVERIFIED — test with /hooks and debug log.
# permissions.deny rules in settings.json are the primary documented control
# for blocking file reads. This hook is a second check for Bash commands.

input=$(cat)
cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
path=$(jq -r '.tool_input.file_path // empty' <<<"$input")

# Demo pattern. Tune it for your project.
# Matches: .env, secrets/, id_rsa, .pem files, paths containing -prod- or /prod/ etc.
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

The hook configuration is in `examples/hooks/settings-hooks.json`:

```json
{
  "permissions": {
    "deny": [
      "Read(./.env)",
      "Read(./.env.*)",
      "Read(./secrets/**)"
    ]
  },
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/block-secrets.sh",
            "timeout": 30
          }
        ]
      },
      {
        "matcher": "Read",
        "hooks": [
          {
            "type": "command",
            "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/block-secrets.sh",
            "timeout": 30
          }
        ]
      }
    ]
  }
}
```

**Primary control is deny rules.** The `permissions.deny` list is the documented control for blocking file reads. The hook adds a second check for Bash commands. Use both.

### How

1. Copy the hook script into the project:
   ```bash
   mkdir -p .claude/hooks
   cp examples/hooks/block-secrets.sh .claude/hooks/
   chmod +x .claude/hooks/block-secrets.sh
   ```
2. Merge the hook config into `.claude/settings.json`. Use `examples/hooks/settings-hooks.json` as the source.
3. Test the hook inside a Claude Code session:
   ```
   > Read the .env file
   ```
4. Check hooks status:
   ```
   > /hooks
   ```

### Expected output

Claude is blocked. You see a message like:
```
Blocked: file path matches protected pattern: ./.env
```

### Check yourself

Claude blocks an attempt to read `.env` or `secrets/`.

---

## MCP — connecting a server

### What it is

MCP (Model Context Protocol) is a standard way to connect Claude to external systems — databases, Jira, GitHub, internal APIs.
Each connected server provides tools Claude can call.
The scope (what the server can do) is set when you add it.

**IT context:** Managed settings control which MCP servers are allowed.
`allowManagedMcpServersOnly: true` in managed settings means you can only use IT-approved servers.
You cannot add your own without IT approval.
See `examples/managed-settings.json` for the managed MCP restrictions.

### Why it matters at BetterHome

BetterHome connects Claude to approved internal systems.
The scope must be read-only where data is sensitive.
A write scope on a production database is a risk.

### How

Add a server:
```bash
# HTTP server at project scope (committed to .mcp.json)
claude mcp add --transport http my-server https://api.example.com/mcp --scope project

# Local stdio server at local scope (not committed)
claude mcp add --transport stdio my-db -- npx -y some-mcp-server
```

Scopes:

| Scope | Stored in | Shared |
|-------|-----------|--------|
| `local` | `~/.claude.json` per project | No |
| `project` | `.mcp.json` | Yes (commit it) |
| `user` | `~/.claude.json` all projects | No |

List servers:
```bash
claude mcp list
```

Check in a session:
```
> /mcp
```

After connecting, ask the server what tools it provides.
If it offers write tools and BetterHome data is sensitive, do not approve those tools.

### Expected output

`claude mcp list` shows the server name, type, and URL.
`/mcp` lists connected servers and their status.

### Check yourself

You can list connected servers and explain what each one can and cannot do.

---

## Plugins and marketplace

### What it is

A plugin is a folder that packages a team's skills, subagents, hooks, and MCP config into one installable unit.
When you install a plugin, all its contents are available.
Teammates install it once; the committed entry tells Claude which plugin to use.

A marketplace is a Git repository that contains one or more plugins.

### Why it matters at BetterHome

The team plugin is the deliverable from T1–T3.
It packages everything into one place that IT can review, approve, and distribute to all team members.

### Plugin folder layout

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

The plugin.json from `examples/betterhome-marketplace/plugins/betterhome-plugin/.claude-plugin/plugin.json`:

```json
{
  "name": "betterhome-plugin",
  "description": "BetterHome team plugin: pipeline-triage skill, security-reviewer subagent, secrets-blocking hook",
  "version": "1.0.0",
  "author": {
    "name": "BetterHome IT"
  }
}
```

The marketplace.json from `examples/betterhome-marketplace/.claude-plugin/marketplace.json`:

```json
{
  "name": "betterhome-marketplace",
  "owner": {
    "name": "BetterHome IT"
  },
  "plugins": [
    {
      "name": "betterhome-plugin",
      "source": "./plugins/betterhome-plugin",
      "description": "BetterHome team plugin: pipeline-triage skill, security-reviewer subagent, hook"
    }
  ]
}
```

The plugin hooks.json from `examples/betterhome-marketplace/plugins/betterhome-plugin/hooks/hooks.json`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/block-secrets.sh",
            "timeout": 30
          }
        ]
      },
      {
        "matcher": "Read",
        "hooks": [
          {
            "type": "command",
            "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/block-secrets.sh",
            "timeout": 30
          }
        ]
      }
    ]
  }
}
```

UNVERIFIED: exact JSON shape of `enabledPlugins` and `extraKnownMarketplaces` — confirm in docs.

### How

Validate the plugin structure:
```bash
claude plugin validate ./betterhome-plugin
```

Test the plugin without installing:
```bash
claude --plugin-dir ./betterhome-plugin
```

Install at project scope (committed to `.claude/settings.json`):
```bash
claude plugin install betterhome-plugin@betterhome-marketplace --scope project
```

Each teammate runs this once after the entry is committed:
```bash
claude plugin install betterhome-plugin@betterhome-marketplace
```

Add a marketplace:
```bash
claude plugin marketplace add your-org/plugins
```

List installed plugins:
```bash
claude plugin list
```

In a session:
```
> /plugin
> /reload-plugins
```

**Team sharing:** Put the plugin inside a marketplace folder in a Git repo. Each teammate adds the marketplace and installs the plugin once.

### Expected output

`claude plugin validate ./betterhome-plugin` prints `Plugin valid.` or lists errors to fix.
`claude --plugin-dir ./betterhome-plugin` starts Claude with the plugin loaded.

### Check yourself

`claude plugin validate ./betterhome-plugin` passes.
`claude --plugin-dir ./betterhome-plugin` starts with no errors.
You can type `/pipeline-triage` and the skill runs.

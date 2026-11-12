# 07 — S2 MCPs and Connectors

**Session 2, Part B — Exercise 6 content**

Lab exercises are in `12-lab-S2.md` (Exercise 6).

---

## What MCP is

MCP (Model Context Protocol) is a standard way to connect Claude to external systems — calendars, ticket systems, Slack, databases, internal APIs.
Each connected server provides tools Claude can call.
You add a server once and Claude can use it in every session.

**Why devs need this:**
You have your own IDE, your own ticket system, your own pipeline. MCPs are how Claude Code fits into those systems instead of forcing you to copy-paste between tools.

---

## Connect a server

Add a server at project scope (committed to `.mcp.json`, shared with teammates):
```bash
claude mcp add --transport http my-server https://api.example.com/mcp --scope project
```

Add a server at local scope (not committed, your machine only):
```bash
claude mcp add --transport http my-server https://api.example.com/mcp --scope local
```

Add a stdio server (local process):
```bash
claude mcp add --transport stdio my-db -- npx -y some-mcp-server
```

| Scope | Stored in | Shared? |
|-------|-----------|---------|
| `local` | `~/.claude.json` per project | No |
| `project` | `.mcp.json` | Yes — commit it |
| `user` | `~/.claude.json` all projects | No |

List servers:
```bash
claude mcp list
```

Check in a session:
```
> /mcp
```

---

## Linear connector

[CONFIRM: Linear MCP server URL and whether IT has approved it]

```bash
claude mcp add --transport http linear https://[LINEAR-MCP-URL] --scope project
```

After connecting, check what tools are available:
```
> /mcp
```

Then use it:
```
> Show me the open tickets assigned to me in Linear.
```
```
> Update ticket ENG-456: status is "In Review", add a note that the fix is in PR #12.
```

---

## Slack connector

[CONFIRM: Slack MCP server URL and whether IT has approved it]

```bash
claude mcp add --transport http slack https://[SLACK-MCP-URL] --scope project
```

Use it:
```
> Post a message to the #dev-updates channel: "Auth bug fixed. PR is ready for review."
```

---

## Build an MCP server or API with Claude Code

You can ask Claude to build a minimal MCP server for you.

```
> Build a minimal MCP server in Python that exposes one tool: get-project-status. The tool reads a JSON file called status.json and returns its contents. Show me the full implementation.
```

```
> Now add a second tool: update-project-status. It writes a new status to status.json. Include input validation.
```

Claude will generate the server code, the tool definitions, and a test command.
Review the code before running it.

**What a minimal MCP server needs:**
- A tool name and description
- Input schema (what arguments the tool accepts)
- Output schema (what it returns)
- Handler function

The existing examples in `examples/team-marketplace/plugins/team-plugin/` show the plugin structure. MCP is a separate concept but uses similar patterns for tool definitions.

---

## Hooks (optional — apply to all MCP and local tools)

A hook is a script that runs before or after a Claude action.
If the script exits with code 2, Claude blocks the action.

The block-secrets hook is in `examples/hooks/block-secrets.sh`.
It blocks reads of `.env`, `secrets/`, and production paths.

```bash
cp examples/hooks/block-secrets.sh .claude/hooks/
chmod +x .claude/hooks/block-secrets.sh
```

Then add to `.claude/settings.json`:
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

Test it:
```
> Read the .env file
```
Expected: Claude is blocked. The message shows the blocked path.

---

## Check yourself

- `claude mcp list` shows at least one server.
- `/mcp` in a session shows the server and its tools.
- You tried at least one tool from a connected server.
- You can describe what the server can do and what it cannot do.

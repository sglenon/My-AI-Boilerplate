# 02 — T1: Set It Up Properly

This file covers the T1 session. Lab exercises are in `11-lab-T1.md`.

---

## Settings files and precedence

### What it is

Claude Code reads settings from JSON files.
Each file has a scope.
Higher scopes override lower scopes.

| Level | File | Shared? |
|-------|------|---------|
| Managed (highest) | `/etc/claude-code/managed-settings.json` (Linux/WSL) | Yes — IT sets for all users |
| Project local | `.claude/settings.local.json` | No — this machine only; auto-excluded from git |
| Project | `.claude/settings.json` | Yes — commit to repo |
| User (lowest) | `~/.claude/settings.json` | No — this user only |

Managed file paths:
- macOS: `/Library/Application Support/ClaudeCode/managed-settings.json`
- Linux/WSL: `/etc/claude-code/managed-settings.json`
- Windows: `C:\Program Files\ClaudeCode\managed-settings.json`

For list keys (like `permissions.allow`), all levels merge together.
For single values (like `sandbox.enabled`), the highest level wins.

**IT deploys `examples/managed-settings.json` for you.** You cannot override managed settings.
You add project rules in `.claude/settings.json`.

### Why it matters at BetterHome

The managed settings file is IT's safety layer.
It applies deny rules for `.env` and `secrets/` to all users on all machines.
Your project settings add more specific rules for your team's repo.
When rules exist at both levels, the managed rules take priority for single values and both lists merge.

### How

1. Check which settings files are active inside a Claude Code session:
   ```
   > /status
   ```
   Look for the "Setting sources" line in the output.
2. Validate your project settings file (strict JSON — no comments, no trailing commas):
   ```bash
   python3 -m json.tool .claude/settings.json
   ```

### Expected output

`/status` shows the managed settings file and the project settings file as active sources.

### Check yourself

You can explain which file wins when two files disagree on a single value.

---

## Allow, ask, and deny permission rules

### What it is

Permission rules go in the `permissions` key of a settings file.
Claude checks rules before it performs any action.

Evaluation order: **deny → ask → allow**. First match wins. Deny cannot be overridden.

Format: `Tool` or `Tool(specifier)`.

| Rule | Meaning |
|------|---------|
| `Bash(npm run lint)` | Allow that exact command |
| `Bash(npm run test *)` | Allow any command that starts with `npm run test ` (space before `*` matters) |
| `Read(./.env)` | Deny reading `.env` |
| `Read(./secrets/**)` | Deny reading anything under `secrets/` |
| `Edit(//srv/prod/**)` | Deny editing any absolute path under `/srv/prod/` (`//` = filesystem root) |
| `Read(~/Documents/*.pdf)` | Deny reading `.pdf` files from home |
| `WebFetch(domain:example.com)` | Allow or deny fetching from that domain |
| `mcp__puppeteer__*` | All tools of one MCP server |

`Edit(...)` also covers Write and NotebookEdit.

The full project baseline is in `examples/settings.json`:

```json
{
  "permissions": {
    "allow": [
      "Bash(npm run lint)",
      "Bash(npm run test *)",
      "Bash(npm run build)"
    ],
    "ask": [
      "Bash(git push *)"
    ],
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

**Note on limits:** Bash argument patterns are fragile. Use `Read` deny rules for files. Use the sandbox (see below) for network and broader file system limits. Hooks do not run for `@file` mentions — use `Read` deny rules for those.

**Note on managed vs project deny lists:** The managed settings file is the smaller baseline (`.env` and `secrets/` only). Your project settings add more paths (`//srv/prod/**` etc.). Both lists apply because `permissions.deny` merges across all levels.

### Why it matters at BetterHome

Deny rules protect production credentials and POPIA-sensitive paths.
Claude can never read `.env` or `secrets/`, even if someone asks it to.
This is a technical control — not just a policy.

### How

1. Open `.claude/settings.json` in your project. Create it if it does not exist.
2. Add allow rules for your build and test commands.
3. Add an ask rule for `git push`.
4. Add deny rules for `.env`, `.env.*`, and `secrets/`.
5. Save the file.
6. Test the deny rule inside a Claude Code session:
   ```
   > Read the file .env
   ```
7. Test the allow rule:
   ```
   > Run the build command
   ```

### Expected output

The deny rule blocks the read of `.env`. Claude shows a blocked message.
The allow rule lets the build command run without a permission prompt.

### Check yourself

You can describe the difference between allow, ask, and deny in one sentence each.
A denied read of `.env` is blocked and the reason is shown.

---

## Permission modes

### What it is

Permission modes control how Claude handles actions it is not sure about.

| Mode | What it means |
|------|--------------|
| `default` | Asks before each action it is not sure about |
| `manual` | Alias of `default` — same behaviour |
| `acceptEdits` | Auto-approves file edits; still asks for Bash |
| `plan` | Shows a plan; asks before all actions |
| `auto` | Uses a classifier to decide (not recommended for production use) |
| `dontAsk` | Never asks; runs everything in the allow list |
| `bypassPermissions` | Skips all permission checks (dangerous) |

Switch mode in a session: press Shift+Tab repeatedly to cycle through modes.
Start with a specific mode:
```bash
claude --permission-mode plan
```

**Important:** `auto` and `bypassPermissions` cannot be set from project or local settings — only from the CLI or managed settings.
IT can disable `bypassPermissions` org-wide with `permissions.disableBypassPermissionsMode: "disable"` in managed settings.

### Why it matters at BetterHome

Use `plan` mode for risky tasks (touching auth, database, production paths).
It shows what Claude will do before it does it.
This gives you a checkpoint.

### How

1. Press Shift+Tab three times in a session. Watch the mode change at the bottom of the screen.
2. Start Claude in plan mode:
   ```bash
   claude --permission-mode plan
   ```

### Expected output

The mode indicator at the bottom of the screen changes on each Shift+Tab press.

### Check yourself

You can describe each mode in one sentence.

---

## Sandbox

### What it is

The sandbox is an OS-level limit on what Claude's Bash commands can do.
It prevents writes outside the project folder.
It blocks network access except to domains you approve.

The sandbox does **not** limit the Read, Edit, Write, WebFetch, or MCP tools.
Those are controlled by permission rules.

### Why it matters at BetterHome

The sandbox is a second safety layer after deny rules.
Even if a Bash command passes the permission check, the sandbox limits its reach.

### How

Enable the sandbox in a session:
```
> /sandbox
```

Or add it to `.claude/settings.json`:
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

Platform notes:
- **macOS:** works out of the box (Seatbelt).
- **Linux:** install `bubblewrap` and `socat` first:
  ```bash
  sudo apt-get install bubblewrap socat
  ```
- **WSL2:** works.
- **WSL1:** does NOT work. Use WSL2.
- **Native Windows:** does NOT work. Use WSL2.

### Expected output

`/status` shows `Sandbox: enabled` after you turn it on.

### Check yourself

You can describe what the sandbox limits and what it does not limit.

---

## `/init` and CLAUDE.md

### What it is

`/init` reads the project and creates a starter `CLAUDE.md` file.
It adds the build and test commands it finds and some guessed conventions.

If a `CLAUDE.md` already exists, `/init` suggests changes but does not overwrite it.

CLAUDE.md tells Claude how to work with your project:
- Build and test commands to use.
- Team conventions to follow.
- Restricted paths not to touch.
- Files to import with `@path` (relative to this file, max depth 4).

Target size: under 200 lines.

CLAUDE.md locations:
- Project: `./CLAUDE.md` or `./.claude/CLAUDE.md` — commit this.
- Project local: `./CLAUDE.local.md` — add to `.gitignore`; for machine-local notes.
- User: `~/.claude/CLAUDE.md` — applies to all your projects.
- Managed: `/etc/claude-code/CLAUDE.md` (Linux) — IT-controlled.

### Why it matters at BetterHome

CLAUDE.md is the first thing Claude reads in every session.
If it has the wrong build command, Claude will use the wrong command.
If it lists team conventions, Claude follows them without being reminded each time.

### How

1. Open Claude Code in the project:
   ```bash
   cd /path/to/your-repo
   claude
   ```
2. Run `/init`:
   ```
   > /init
   ```
3. Read the generated `CLAUDE.md`.
4. Fix any wrong command.
5. Add the real build and test commands.
6. Add at least 3 team conventions.
7. Run the commands to confirm they work:
   ```bash
   npm run build
   npm test
   ```

The starter `CLAUDE.md` for the practice repo is in `examples/CLAUDE.md.sample`:

```markdown
# CLAUDE.md — BetterHome Practice Repo

## About this project

This is a small practice repository for the BetterHome Claude Code enablement series.
It is non-production.

## Build and test

```bash
npm install
npm run build
npm test
npm run lint
```

## Conventions

1. Never edit files under `generated/`.
2. Use feature branches. Branch name format: `feat/<ticket-id>-short-description`.
3. Write a one-line summary at the top of every pull request.
4. Do not paste customer names, ID numbers, or policy numbers into prompts.
5. Keep functions short. One function does one thing.

## Restricted paths

Do not read or edit these paths without an explicit instruction from the team lead:

- `.env` and `.env.*`
- `secrets/`
- Any path that contains `/prod/`

These restrictions are also enforced by the permission rules in `.claude/settings.json`.

## Build/test commands that Claude must use

| Task | Command |
|------|---------|
| Build | `npm run build` |
| All tests | `npm test` |
| Lint | `npm run lint` |
| Single test file | `npm test -- --testPathPattern=<filename>` |

## Notes for Claude

- If a command fails, report the full error. Do not silently retry.
- If you are unsure about a file path or rule, ask before editing.
- After any code change, run `npm test` and report the result.
```

### Expected output

`npm run build` and `npm test` both pass.
CLAUDE.md is under 200 lines and shows the real commands and conventions.

### Check yourself

Both build and test commands run correctly.
CLAUDE.md contains at least 3 team conventions.

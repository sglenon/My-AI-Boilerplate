# 01 — Foundations

**Session 1, Part A — Talk block (~30 min)**

This file is the spoken/read portion of Part A. Lab exercises are in `11-lab-S1.md`.

---

## What Claude Code is

Claude Code is a command-line AI assistant.
You run it in a terminal.
You type a task in plain English.
Claude reads your project files, writes code, runs commands, and reports results.

**Claude Code is not:**
- A chat window in a browser.
- A plugin inside your code editor (though it can sit alongside editors).
- An automated system that runs without you.

You are always in control.
Claude proposes changes.
You review and approve before anything is committed.

One rule that applies in all sessions: never paste real customer data, credentials, or personal information into a Claude Code prompt. Use dummy data or describe the problem without real values.

---

## What a CLAUDE.md file is

A CLAUDE.md file is a plain Markdown file that tells Claude how to work with your project.
Claude reads it at the start of every session.

It contains:
- Build and test commands to use.
- Team conventions to follow.
- Restricted paths not to touch.

CLAUDE.md locations (Claude reads all that exist):

| Location | Shared? |
|----------|---------|
| `/etc/claude-code/CLAUDE.md` (Linux) | Yes — IT-managed |
| `~/.claude/CLAUDE.md` | No — your machine |
| `./CLAUDE.md` or `./.claude/CLAUDE.md` | Yes — commit to repo |
| `./CLAUDE.local.md` | No — machine-local; add to .gitignore |

Target size: under 200 lines.

There is also an AGENTS.md file. It works the same way but is specifically for subagent instructions. See `91-glossary.md` for the difference.

---

## What skills are

A skill is a file called `SKILL.md` with step-by-step instructions for one task.
You invoke a skill by typing `/skill-name` in a session.
Claude reads the skill and follows the steps.

Skills are different from CLAUDE.md:
- CLAUDE.md gives Claude project context (always loaded).
- A skill gives Claude step-by-step instructions for one specific task (loaded only when you invoke it).

Skill locations (highest priority first):

1. Enterprise managed folder (IT-controlled, all users)
2. `~/.claude/skills/<name>/SKILL.md` (personal, your machine)
3. `.claude/skills/<name>/SKILL.md` (project, committed to repo)

**Examples from this repo:**

This repo has real skills you can reference and invoke today:

| Invoke as | File | What it does |
|-----------|------|-------------|
| `/eod-updates` | `study-and-documentation/eod-updates/SKILL.md` | Writes an end-of-day update from your session |
| `/system-overview` | `study-and-documentation/system-overview/SKILL.md` | Builds a knowledge base summary of a repo |
| `/pipeline-triage` | `coding-skills/pipeline-triage/SKILL.md` | Triages a failed CI/CD pipeline |
| `/plan` | `coding-skills/plan/SKILL.md` | Runs spec-driven planning mode |
| `/orchestrate` | `coding-skills/orchestrate/SKILL.md` | Runs a task with multiple sub-agents in parallel |
| `/code-review` | `coding-skills/code-review/SKILL.md` | Reviews code for bugs, style, and correctness |

> **Note:** To use skills from `coding-skills/` in your terminal, copy the skill folder into `.claude/skills/` in your project, or add the path to `~/.claude/skills/`.
> Skills already under `.claude/skills/` (like `/speckit` and its variants) are available immediately.

---

## The terminal and .claude folder

The terminal is a window where you type commands.
Claude Code runs in the terminal.

Open a terminal:
- macOS: Cmd+Space → type `Terminal` → Enter.
- Linux: Ctrl+Alt+T.
- Windows: open Windows Terminal (WSL2 required for full Claude Code support).

The `.claude` folder in your project holds Claude's configuration:

```
.claude/
├── settings.json        # permission rules (commit this)
├── settings.local.json  # machine-local overrides (do not commit)
├── skills/              # project skills
│   └── my-skill/
│       └── SKILL.md
└── agents/              # subagents
    └── my-agent.md
```

---

## Plan mode

Plan mode is a way to ask Claude to show what it will do before it does it.
Claude lists the actions it plans to take.
You review and correct the plan.
Only then does Claude make changes.

Three ways to enter plan mode:

```bash
# Option A: start Claude in plan mode
claude --permission-mode plan
```

```
# Option B: type the command in a session
> /plan describe what you will change before touching any file
```

```
# Option C: press Shift+Tab repeatedly until you see "plan mode on"
Shift+Tab
Shift+Tab
```

Use plan mode for any task that touches files you care about.

---

## What Claude does not do

- Claude does not store your code between sessions. Each session starts fresh.
- Claude does not make decisions for you. You review every suggestion.
- Claude does not replace developers. It helps developers work faster.
- Claude can be wrong. Always verify its claims by reading the actual file.

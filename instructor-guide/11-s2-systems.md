# Session 2 — AI Systems for Work — Instructor Run Sheet

**Total length: 2 hours | Part A: 60 min | Part B: 60 min**

Student files: `06-s2-admin.md`, `07-s2-mcps-connectors.md`, `08-s2-agents.md`
Lab: `12-lab-S2.md`
Prompts: `../students-module/prompts.html`

---

## Part A — Admin & Repeating Tasks (60 min)

**What attendees leave with:** A formatted EOD update; a ticket update (copy or via MCP); a handover note; a custom skill that works on a real input.

### Minute-by-minute run sheet

| Min | What to SAY | What to SHOW | Watch for |
|-----|-------------|--------------|-----------|
| 0–5 | "Session 1 was about coding. Session 2 is about the work around coding — the admin, the communication, the repeating tasks. Part A is about those. Part B is about connecting Claude to your tools." | Show the 4-part map from `../students-module/00-start-here.md`. | Attendees who missed Session 1 — pair them with someone who was there. |
| 5–15 | "The EOD-updates skill writes your end-of-day update from your session. It reads what you touched and your git log. No more typing the same update format every afternoon." | Demo: in a session with some activity, type `/eod-updates`. Read the output aloud. "Would you send this?" Show what you would change. | Skill not installed — use the plain-prompt alternative (prompt 2.A.5b). |
| 15–25 | "Ticket updates work the same way. If you have an MCP connected to Linear or Jira, Claude can write to it directly. If not, generate the text and paste it." Then: "Handover notes are the same habit. The next person on call or on Monday morning needs to know what state things are in." | Demo: type the ticket update prompt (2.A.5d — no MCP version). Then type the handover note prompt (2.A.5e). Read both aloud. | [CONFIRM: ticket system before this session. Adjust the ticket prompt to match.] |
| 25–30 | "If you do a task more than twice, make a skill for it. Here is how." | Show `06-s2-admin.md` — the SKILL.md template. Demo: type prompt 2.A.5g to ask Claude to write a skill. Show the generated SKILL.md. Copy it to `.claude/skills/my-task/SKILL.md`. Run `/my-task`. | Attendees unsure what repeating task to pick — give examples: PR description from diff, release notes from git log, meeting-action-items from notes. |
| 30–55 | "Exercise 5 — your turn. EOD update, ticket update, handover note, build a skill." | Show `12-lab-S2.md` Exercise 5. Walk the room. | Custom skill does not produce correct output — tell them to fix the description field first. It is the most common cause. |
| 55–60 | Debrief: "Who built a skill? What does it do? How long did it take?" | Whiteboard: skill names and what they do. | Ask: "What else would you automate?" |

**Talk total: 30 min | Hands-on: 25 min | Debrief: 5 min**

### Facilitation tips for quiet devs

- Ask: "What is the most annoying repeating task on your team?" Get one answer from each person. That becomes their skill topic.
- If attendees are stuck on the SKILL.md format: show them an existing skill from the repo. `coding-skills/pipeline-triage/SKILL.md` is a good model.
- Pair up for the custom skill exercise — one person describes the task, the other types the prompt.

### Fallback if demo fails

- If `/eod-updates` skill is not installed: use the plain-prompt alternative (2.A.5b). The result is the same — just slower.
- If attendees have no repeating task idea: use the PR-description-from-diff example. Everyone writes PRs.

---

## Part B — Systems: MCPs, Connectors, and Agents (60 min)

**What attendees leave with:** At least one MCP server connected and tested; a read-only agent that returns findings; one headless command run.

### Minute-by-minute run sheet

| Min | What to SAY | What to SHOW | Watch for |
|-----|-------------|--------------|-----------|
| 0–5 | "MCPs are how Claude Code fits your tools — your calendar, your ticket system, your Slack. Without them, Claude is isolated. With them, it can read and write to the systems you already use." | Show the diagram: Claude → MCP → Linear / Slack / database. Use Mermaid or a whiteboard sketch. | No projector — sketch on whiteboard. |
| 5–15 | "Adding an MCP server is one command. After that, Claude can use its tools in every session." | Demo: `claude mcp add --transport http linear [CONFIRM: MCP URL] --scope local`. Then: `claude mcp list`. In a session: `/mcp`. Show the tools list. Ask Claude: `Show me the open tickets assigned to me.` | [CONFIRM: MCP URL and credentials before this session. Test the connection yourself the day before.] |
| 15–25 | "MCPs are also how you build systems for Claude. Here is how to have Claude build a minimal MCP server." | Demo: type prompt 2.B.6c. Read the generated code. "You would review this before running it." Show the tool definition structure. Then: "You can extend it." Type prompt 2.B.6d. | Do not run the generated code live — just read it. The goal is to understand the structure. |
| 25–30 | "Agents are sub-Claude instances with their own job and tools. A read-only agent cannot edit files. That is a safety property." | Show `08-s2-agents.md`. Demo: create `.claude/agents/my-reviewer.md` live. Invoke it: `Use the my-reviewer agent to review src/calculator.js`. Show it returns findings without editing anything. | Agent edits a file — wrong tools in frontmatter. Set `tools: Read, Glob, Grep` only. |
| 30–55 | "Exercise 6 — connect an MCP, test its tools, write a scope note. Exercise 7 — create your agent, run headless." | Show `12-lab-S2.md` Exercises 6 and 7. Walk the room. | MCP URL not approved — attendees must use the IT-approved URL only. Headless command opens interactive window — they forgot `-p`. |
| 55–60 | "The Slack AI-news system. [CONFIRM: describe the actual system here.]" | [CONFIRM: show a screenshot or the actual Slack channel if available.] Ask: "What would you automate in your team's workflow? What agents would you need?" | Keep this discussion tight — 5 min only. |

**Talk total: 30 min | Hands-on: 25 min | Debrief: 5 min**

### Facilitation tips for quiet devs

- The MCP demo is hands-on and visual — it usually gets questions. Have a list of tool names from the connected server ready to show.
- For the agent exercise: "Start with the YAML frontmatter. Get that right first, then write the body." The frontmatter is the most common failure point.
- If attendees finish early: ask them to extend their MCP server with a second tool (prompt 2.B.6d).

### The Slack AI-news system — what to say

[CONFIRM: Get 3 sentences from the teammate who built it before delivering this session.]

Talking points (fill in with confirmed details):
- Research agent: reads [CONFIRM: sources] and summarises the top 3 stories.
- Publishing agent: formats the summary as a Slack post.
- Sharing agent: posts to [CONFIRM: channel] via the Slack MCP.
- Runs on [CONFIRM: scheduler — cron / GitHub Actions / cloud function].
- [CONFIRM: how often does it run?]

If details are not confirmed, say: "A teammate built a system that runs a Slack channel for AI news using multiple agents and a Slack MCP. We will share the details once we confirm them. The important thing is the pattern: research, publish, share — each is a separate agent."

### Fallback if demo fails

- If the MCP server is unavailable: skip the live connection. Show `claude mcp list` output from your own setup. Attendees do the exercise with a local test server.
- If the agent exercise is taking too long: skip extending the MCP server (prompt 2.B.6d) and go straight to the agent creation.
- If headless command fails: check that `claude` is on `PATH` and `ANTHROPIC_API_KEY` is set (for `--bare` mode).

---

## Questions attendees will ask

**Q: Can I add any MCP server?**
A: Only IT-approved servers. If your organisation uses `allowManagedMcpServersOnly: true` in managed settings, non-approved servers are blocked. Talk to IT to get a server approved.

**Q: What is the difference between an agent and a skill?**
A: A skill is a checklist Claude follows inside a conversation. An agent is a separate Claude instance with its own context, tools, and goal. An agent can run independently and report back.

**Q: Can an agent run on a schedule without me being there?**
A: Yes — that is headless mode. You set up the agent, schedule the command with cron or GitHub Actions, and it runs without a human at the keyboard.

**Q: How do I run Claude on Bedrock in production?**
A: Set the Bedrock environment variables in your server or CI environment, then run `claude -p "task" --allowedTools "Read,Grep,Glob"`. See `08-s2-agents.md` for the full headless flag reference.

**Q: How is the Slack AI-news system different from just having Claude in Slack?**
A: The system runs on a schedule and uses multiple specialised agents — one to research, one to publish, one to share. Claude in Slack is interactive. This system is autonomous.

---

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| MCP server not found | Confirm server URL is correct. `allowManagedMcpServersOnly` may be blocking it — check with IT. |
| `claude -p` opens interactive window | Missing `-p` flag. Add it before the prompt text. |
| `jq: command not found` | `sudo apt-get install jq` (Linux) or `brew install jq` (macOS). |
| Agent edits a file | `tools:` frontmatter includes Edit or Write. Remove them. Set `tools: Read, Glob, Grep` only. |
| `/my-task` returns "unknown command" | SKILL.md folder name must match `name` in frontmatter. |
| MCP write tool not blocked | Write tools only blocked if server does not expose them or if deny rules are set. Set deny rules for sensitive paths. |

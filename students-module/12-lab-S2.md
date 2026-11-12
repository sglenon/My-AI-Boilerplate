# 12 — Lab: Session 2 — AI Systems for Work

Work through Exercises 5–7 during Session 2.
All prompts are in `prompts.md` and `prompts.html`.

---

## Part A — Admin & Repeating Tasks

### Exercise 5 — Admin work: EOD updates, ticket notes, and a custom skill

**Goal:** Use Claude for the repeating tasks that fill the gaps between coding sessions.

**Part A: EOD update**

At the end of your work session (or simulate one), invoke the EOD-updates skill:
```
> /eod-updates
```
[CONFIRM: skill must be in `.claude/skills/eod-updates/`]

If not installed, use a plain prompt:
```
> Write an end-of-day update for the work I did today in this repo. Include: what I changed, what is in progress, and what the next person should know first.
```

Read the output. Would you send this to your team as-is? What would you change?

**Part B: Ticket update**

[CONFIRM: ticket system — Linear, Jira, GitHub Issues, other]

With a connected MCP:
```
> Update ticket [CONFIRM: ticket ID] with a progress note. What I did: [describe your work]. Status: in review.
```

Without MCP (copy and paste):
```
> Write a progress update for a ticket about [describe your work]. The fix is in review. What should the update say?
```

**Part C: Handover note**

```
> Write a handover note for the work I did today in this repo. Include: what changed, what is still in progress, what the next person should do first, and any gotchas.
```

**Part D: Visual system map**

Generate a Mermaid diagram of the system you are working in:
```
> Create a visual diagram of the main components of this system and how they connect. Output as Mermaid markdown.
```

Paste the output into a Mermaid previewer (e.g. mermaid.live) and confirm the diagram is accurate.
Share one correction you would make to the diagram based on your knowledge of the system.

**Part E: Build a simple skill**

Pick one repeating task you do regularly. Some ideas:
- Writing release notes from a git log
- Generating a PR description from your diff
- Formatting a test failure report

Ask Claude to help you write the skill:
```
> I want to create a skill for [describe your repeating task]. Help me write a SKILL.md for it. The skill should: [describe the steps and output format].
```

Save the output to `.claude/skills/my-skill/SKILL.md`.

Test it:
```
> /my-skill [a real example input]
```

Fix the `description` field first if output is wrong — that is the most common cause.

**Done when:**
- You have a formatted EOD update.
- You have a ticket update (sent or drafted).
- You have a handover note.
- You have a Mermaid diagram and at least one correction.
- `/my-skill` produces correct output on a real input.

---

## Part B — Systems: MCPs, Connectors, and Agents

### Exercise 6 — Connectors: add an MCP and test it

**Goal:** Connect Claude to at least one external system and use it.

1. List currently connected servers:
   ```bash
   claude mcp list
   ```

2. Add a server:
   ```bash
   claude mcp add --transport http [server-name] [CONFIRM: MCP URL] --scope local
   ```
   [CONFIRM: approved MCP server URL from instructor]

3. In a session, check what tools are available:
   ```
   > /mcp
   ```

4. Try a tool that reads data:
   ```
   > Show me [what the server exposes — confirm with instructor]
   ```

5. Write a scope note:
   ```
   Server: [name]
   Can do: [list of tools you tested]
   Cannot do: [write tools blocked or unavailable — test one]
   ```

6. (Optional) Ask Claude to build a minimal MCP server:
   ```
   > Build a minimal MCP server in Python that exposes one tool: get-project-status. The tool reads a JSON file called status.json and returns its contents. Show me the full implementation.
   ```

**Done when:**
- `claude mcp list` shows the server.
- You used at least one tool.
- You have a scope note.

---

### Exercise 7 — Agents: build a simple agent and explore headless mode

**Goal:** Create a read-only agent and run your first headless command.

**Part A: Create an agent**

Create `.claude/agents/my-reviewer.md`:
```markdown
---
name: my-reviewer
description: Review a file or diff for quality issues before merge. Read-only.
tools: Read, Glob, Grep
model: sonnet
---

You are a code reviewer. You read files. You do not edit anything.

When invoked, review the file or diff provided by the user and report:
1. Any obvious bugs or logic errors.
2. Any missing error handling.
3. Any code that is hard to understand.

For each finding, state: file, line number, what the problem is, and what to do.
If no findings, say: "No issues found."
```

Invoke it:
```
> Use the my-reviewer agent to review src/calculator.js
```

Confirm it returned findings without editing any file.

**Part B: Run headless**

Run a headless command — no interactive window:
```bash
claude -p "Summarise the purpose of this project in two sentences." \
  --allowedTools "Read,Grep,Glob"
```

Expected: Claude prints a summary and exits. No chat window opens.

Run it with JSON output and read the cost:
```bash
claude -p "Summarise this project." \
  --allowedTools "Read,Grep,Glob" \
  --output-format json | jq '{result: .result, cost: .total_cost_usd}'
```

**Part C: Discussion — Slack AI-news channel**

Your instructor will describe a real multi-agent system that runs a Slack channel for AI news.
[CONFIRM: instructor to describe the actual system — research agent, publisher agent, Slack MCP]

Discuss:
- What agents does it use?
- What MCPs does it need?
- How is it scheduled?
- What would break if the Slack MCP went down?

**Done when:**
- `my-reviewer` returned findings without editing files.
- Headless `claude -p` ran and exited cleanly.
- You can describe the Slack AI-news system in 3 sentences.

---

## Check yourself — Session 2

- Exercise 5: EOD update exists. Ticket update drafted or sent. Handover note written. `/my-skill` works.
- Exercise 6: MCP server listed. At least one tool used. Scope note written.
- Exercise 7: `my-reviewer` returned findings read-only. Headless command ran. You can describe the Slack system.

# 08 — S2 Agents: Build and Run AI Systems

**Session 2, Part B — Exercise 7 content**

Lab exercises are in `12-lab-S2.md` (Exercise 7).

---

## What agents are

An agent is a Claude instance with its own job, tools, and instructions.
You define an agent in a `.md` file with a frontmatter block.
Claude can spawn agents automatically, or you can invoke them directly.

Agents differ from skills:
- A **skill** is a checklist Claude follows as part of a conversation.
- An **agent** is a separate Claude instance with its own context, tools, and goal. It runs and reports back.

An agent that only reads files is a safe reviewer.
An agent with Bash access can take actions.

---

## Creating an agent

Create `.claude/agents/my-agent.md`:

```markdown
---
name: my-agent
description: One sentence describing when to use this agent.
tools: Read, Glob, Grep
model: sonnet
---

You are [role]. You [what you do].

When invoked, [specific instructions].

## Output format

[Exact format for the output]
```

Invoke it:
```
> Use the my-agent agent to review this file.
```

Or mention it directly:
```
> @"my-agent (agent)" check src/auth.js
```

---

## Worked example: Slack AI-news channel

[CONFIRM: This is based on a real teammate system. Do not invent details. Confirm specifics before delivering.]

One developer on the team built a multi-agent system that runs a Slack channel for AI news.

The system works roughly like this:
1. A **research agent** runs on a schedule. It reads AI news sources (via MCP or web tools) and summarises the top 3 stories.
2. A **publishing agent** receives the summary and formats it as a Slack post.
3. A **sharing agent** posts to the team Slack channel via the Slack MCP.

The system runs headless — no human is at the keyboard.
The agents run on a schedule (cron job or cloud trigger).

What you need to build something similar:
- Slack MCP (for posting) [CONFIRM: Slack MCP URL]
- A research source (web search, RSS feed via MCP, or a data API)
- A scheduler (cron, GitHub Actions schedule trigger, or a cloud function)
- A coordinator agent that calls the sub-agents in sequence

---

## Agents on Bedrock or your own cloud

You can run Claude headless — without an interactive terminal — using the `-p` flag:

```bash
claude -p "Your task here" --allowedTools "Read,Grep,Glob"
```

This command runs, prints the result, and exits.
No keyboard needed.

For use in CI or scheduled jobs:

```bash
# Read-only review with JSON output
git diff main | claude -p "Review this diff for issues. List findings with file and line number." \
  --allowedTools "Read,Grep,Glob" \
  --max-turns 5 \
  --output-format json | jq -r '.result'
```

**On Amazon Bedrock:**

Set the environment variables from `02-s1-setup.md` (Bedrock section) and run the same `claude -p` command.
Bedrock gives you full control over your AI spend and data residency.

**On Google Vertex AI:**

Set the Vertex environment variables and run `claude -p` the same way.

[CONFIRM: which cloud environment your team uses for headless agents]

---

## Grokbot / DOTS

[CONFIRM: These are internal agent systems. Do not invent details. Confirm names, purpose, and access before teaching.]

Your organisation may have named agents like Grokbot or DOTS that run specific workflows.
Ask your instructor for details about these agents and how to access them.

---

## Check yourself

- You created a `.claude/agents/my-agent.md` file with correct frontmatter.
- You invoked the agent and it returned output without editing any files (read-only tools).
- You can describe what the Slack AI-news system does at a high level.
- You ran one `claude -p` headless command and read the output.

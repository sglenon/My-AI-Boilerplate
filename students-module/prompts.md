# Prompts — Canonical Reference

Every prompt a student types, grouped by session, part, and exercise.
This file is **canonical**. `prompts.html` mirrors it for phone/tablet use.
If a prompt changes, update this file first, then update `prompts.html`.

---

## Session 1 — Foundations & Day-to-day

### Part A — Foundations

#### Exercise 1: Set up Claude in a repo

| # | Prompt | Context |
|---|--------|---------|
| 1.A.1a | `/status` | Check backend and settings sources after login |
| 1.A.1b | `What files are in this folder?` | First read-only question |
| 1.A.1c | `/init` | Create starter CLAUDE.md |
| 1.A.1d | `Read the file .env` | Test that deny rule blocks it |
| 1.A.1e | `Run the build command` | Test that allow rule works without prompt |

#### Exercise 2: Build a knowledge base

| # | Prompt | Context |
|---|--------|---------|
| 1.A.2a | `/system-overview` | Invoke system-overview skill (if installed) |
| 1.A.2b | `Build a knowledge base of this entire repository. For each module or major folder, write one paragraph describing what it does, what it depends on, and how other parts of the system use it. Save the output to .claude/knowledge-base.md.` | Plain-prompt alternative to skill |
| 1.A.2c | `What are the main entry points of this application and how do they connect?` | Follow-up exploration |
| 1.A.2d | `The [module] does not use [X] — it uses [Y]. Please update the knowledge base.` | Correct a wrong claim |

---

### Part B — Day-to-day Dev

#### Exercise 3: Make an app — calculator demo

| # | Prompt | Context |
|---|--------|---------|
| 1.B.3a | `Design a calculator app for me.` | Terminal 1 — plain prompt |
| 1.B.3b | `Design a calculator app for me.` | Terminal 2 — same prompt but in plan mode (start with `claude --permission-mode plan`) |
| 1.B.3c | `Design and build a calculator app. Use plan mode and sub-agents for each module: one agent for the core logic, one for the UI, one for the tests. Run them in parallel.` | Terminal 3 — orchestration |
| 1.B.3d | `/orchestrate Design and build a calculator app with separate modules for core logic, UI, and tests.` | Terminal 3 alternative if /orchestrate skill is installed |
| 1.B.3e | `Explore the calculator repo you just created. How can we improve it?` | Run in each of the three repos after they finish |

#### Exercise 4: Day-to-day — review, triage, and commit

| # | Prompt | Context |
|---|--------|---------|
| 1.B.4a | `/review` | Code review of staged changes |
| 1.B.4b | `Review my staged changes.` | Plain-language alternative to /review |
| 1.B.4g | `Fix the [describe finding] issue.` | Apply a specific fix from the review |
| 1.B.4c | `/pipeline-triage` | Triage the most recent failed CI run |
| 1.B.4d | `/pipeline-triage [run-id]` | Triage a specific run by ID |
| 1.B.4e | `Look at my staged changes and create an appropriate commit.` | Create a commit via Claude |
| 1.B.4f | `Create a PR for this branch.` | Open a pull request |
| 1.B.4h | `Write a GitHub Actions workflow that runs npm test on every pull request.` | DevOps: generate a CI workflow |
| 1.B.4i | `Add a step to cache node_modules in this workflow file.` | DevOps: improve an existing workflow |
| 1.B.4j | `Explain what this Dockerfile does and suggest one improvement.` | DevOps: explain and improve a Dockerfile |

---

## Session 2 — AI Systems for Work

### Part A — Admin & Repeating Tasks

#### Exercise 5: Admin work

| # | Prompt | Context |
|---|--------|---------|
| 2.A.5a | `/eod-updates` | Invoke EOD-updates skill |
| 2.A.5b | `Write an end-of-day update for the work I did today in this repo. Include: what I changed, what is in progress, and what the next person should know first.` | Plain-prompt alternative |
| 2.A.5c | `Update ticket [ticket-ID] with a progress note. What I did: [describe work]. Status: in review.` | Ticket update via MCP [CONFIRM: MCP connected] |
| 2.A.5d | `Write a progress update for a ticket about [describe work]. The fix is in review. What should the update say?` | Ticket update without MCP (copy-paste) |
| 2.A.5e | `Write a handover note for the work I did today in this repo. Include: what changed, what is still in progress, what the next person should do first, and any gotchas.` | Handover note |
| 2.A.5f | `Create a visual diagram of the main components of this system and how they connect. Output as Mermaid markdown.` | Visual system map |
| 2.A.5g | `I want to create a skill for [describe repeating task]. Help me write a SKILL.md for it. The skill should: [describe the steps and output format].` | Build a custom skill |
| 2.A.5h | `/my-skill [real example input]` | Test the custom skill |

---

### Part B — Systems: MCPs, Connectors, and Agents

#### Exercise 6: Connectors

| # | Prompt | Context |
|---|--------|---------|
| 2.B.6a | `/mcp` | List connected MCP servers and their tools |
| 2.B.6b | `Show me [what the connected server exposes].` | Use a tool from a connected server [CONFIRM] |
| 2.B.6e | `Show me the open tickets assigned to me in Linear.` | Linear: read open tickets [CONFIRM: Linear MCP connected] |
| 2.B.6f | `Update ticket ENG-456: status is "In Review", add a note that the fix is in PR #12.` | Linear: update a ticket [CONFIRM: Linear MCP connected] |
| 2.B.6g | `Post a message to the #dev-updates channel: "Auth bug fixed. PR is ready for review."` | Slack: post a message [CONFIRM: Slack MCP connected] |
| 2.B.6c | `Build a minimal MCP server in Python that exposes one tool: get-project-status. The tool reads a JSON file called status.json and returns its contents. Show me the full implementation.` | Build an MCP server with Claude |
| 2.B.6d | `Now add a second tool: update-project-status. It writes a new status to status.json. Include input validation.` | Extend the MCP server |

#### Exercise 7: Agents

| # | Prompt | Context |
|---|--------|---------|
| 2.B.7a | `Use the my-reviewer agent to review src/calculator.js` | Invoke the agent you created |
| 2.B.7b | `@"my-reviewer (agent)" check src/calculator.js` | Alternative mention syntax |
| 2.B.7c | `Summarise the purpose of this project in two sentences.` | Used in headless command (see `08-s2-agents.md`) |
| 2.B.7d | `Create a simple agent that monitors a Slack channel for AI news and posts a summary every morning. What would it need?` | Discussion prompt — agent design [CONFIRM: Slack MCP] |
| 2.B.7e | `Show me how to run this agent headless on Bedrock.` | Brief headless on Bedrock |

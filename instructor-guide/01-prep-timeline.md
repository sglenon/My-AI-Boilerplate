# Prep Timeline — Instructor Guide

## Self-study plan before Session 1

Work through this plan before the first session.
Do not teach a session until every check in the matching module passes.

---

### Day 1–2: S1 Part A — Install, login, /init, settings, skills

**Goal:** You can run everything in S1 Part A yourself without looking at notes.

1. Install Claude Code:
   ```bash
   curl -fsSL https://claude.ai/install.sh | bash
   claude --version
   claude doctor
   ```

2. Log in with your chosen backend. See `92-claude-code-facts.md` §2 for exact variables.
   [CONFIRM: backend before teaching]

3. Run `/init` in the practice repo. Read and fix the generated `CLAUDE.md`.

4. Create `.claude/settings.json` with the permission baseline from `examples/settings.json`.

5. Test a deny rule: ask Claude to read `.env`. Confirm blocked.

6. Add a skill: copy `../coding-skills/pipeline-triage/SKILL.md` to `.claude/skills/pipeline-triage/SKILL.md` in your practice repo. Invoke `/pipeline-triage`.

7. Try the EOD-updates skill: copy `../study-and-documentation/eod-updates/SKILL.md` to `.claude/skills/eod-updates/SKILL.md`. Invoke `/eod-updates`.

8. Run the system-overview skill: copy `../study-and-documentation/system-overview/SKILL.md` to `.claude/skills/system-overview/SKILL.md`. Invoke `/system-overview`. Read the output.

**Check:**
- `/status` shows the correct backend.
- A deny rule blocks `.env`.
- `/pipeline-triage` and `/eod-updates` produce output.
- `/system-overview` creates `.claude/knowledge-base.md`.

**Time needed:** about 3 hours across 2 days.

---

### Day 3–4: S1 Part B — Calculator demo, review, pipeline triage

**Goal:** You can run all three calculator demo terminals and explain what each one shows.

1. Create three folders: `calc-plain`, `calc-plan`, `calc-orchestrate`.

2. Run the plain prompt in `calc-plain`:
   ```bash
   cd calc-plain && claude
   ```
   Type: `Design a calculator app for me.`

3. Run the plan-mode version in `calc-plan`:
   ```bash
   cd calc-plan && claude --permission-mode plan
   ```
   Same prompt. Read the plan before approving.

4. Run the orchestration version in `calc-orchestrate`:
   ```bash
   cd calc-orchestrate && claude
   ```
   Type: `Design and build a calculator app. Use plan mode and sub-agents for each module: one agent for the core logic, one for the UI, one for the tests. Run them in parallel.`

5. In each repo, type: `Explore the calculator repo you just created. How can we improve it?`

6. In the practice repo: make a small change, run `/review`, act on one finding, then commit via Claude.

7. Run `/pipeline-triage` on a real or simulated CI failure.

**Check:**
- All three repos exist. You can describe the difference between them.
- `/review` returns findings.
- A commit exists in `git log`.

**Time needed:** about 2.5 hours across 2 days.

---

### Day 5–6: S2 Part A — Admin skills, build a custom skill

**Goal:** You can deliver all S2 Part A exercises.

1. Run `/eod-updates`. Read the output. Would you send it?

2. Write a handover note with a plain prompt.

3. Build a simple custom skill for a repeating task you actually do.
   Save to `.claude/skills/my-task/SKILL.md`. Test with `/my-task`.

4. Connect a test MCP server (read-only, non-production):
   ```bash
   claude mcp add --transport http test-server [CONFIRM: MCP URL] --scope local
   claude mcp list
   ```
   In a session, run `/mcp` and check what tools are available.

**Check:**
- `/eod-updates` produces a summary you can read back to the room.
- `/my-task` works on a real input.
- `claude mcp list` shows the test server.

**Time needed:** about 2 hours across 2 days.

---

### Day 7–8: S2 Part B — MCPs, agents, headless

**Goal:** You can deliver all S2 Part B exercises and explain the Slack AI-news system.

1. Create a read-only agent in `.claude/agents/my-reviewer.md`. Invoke it. Confirm it does not edit files.

2. Run headless:
   ```bash
   claude -p "Summarise the purpose of this project in two sentences." \
     --allowedTools "Read,Grep,Glob"
   ```
   Expected: prints summary and exits.

3. Run with JSON output:
   ```bash
   claude -p "Summarise this project." \
     --allowedTools "Read,Grep,Glob" \
     --output-format json | jq '{result: .result, cost: .total_cost_usd}'
   ```

4. Ask Claude to build a minimal MCP server:
   ```
   > Build a minimal MCP server in Python that exposes one tool: get-project-status.
   ```
   Review the output. You do not need to run it — just understand the structure.

5. [CONFIRM: get details about the Slack AI-news system from the teammate who built it. Prepare 3 sentences to describe it to the room.]

**Check:**
- Agent runs without editing files.
- Headless command exits cleanly with output.
- You can describe the Slack AI-news system in 3 sentences.

**Time needed:** about 3 hours across 2 days.

---

### Day 9: Dry-run

1. For each session module, read the run sheet aloud as if attendees are in the room.
2. Run every command. Confirm expected output is correct.
3. Time yourself: each part must fit 60 minutes.
4. Open `../students-module/prompts.html` on your phone. Confirm all copy buttons work.

---

### Day 10: Buffer

1. List any fact you could not confirm. Resolve before teaching.
2. Run `claude update`.
3. Check the official docs for changes since 2026-11-06.
4. Confirm the backend with attendees. Update all `[CONFIRM]` markers.

---

## Per-session prep checklist

### 1 week before

- [ ] Re-read the session module file.
- [ ] Run all self-practice steps. Confirm they work.
- [ ] `claude update`.
- [ ] Check official docs for changes.
- [ ] Confirm room setup (screen, terminal, internet).
- [ ] Send practice repo URL and pre-read instructions to attendees.

### 1 day before

- [ ] Re-run the full lab yourself. Time it.
- [ ] Reset the practice repo to starting state (see `02-practice-lab-setup.md`).
- [ ] Install required skills in the practice repo (pipeline-triage, eod-updates, system-overview).
- [ ] Run `claude doctor` on the demo machine.
- [ ] Increase terminal font size. Close all other apps.
- [ ] Open `../students-module/prompts.html` on your phone — backup if projector fails.

### 1 hour before

- [ ] Open the terminal and the practice repo.
- [ ] Log in to Claude Code. Run `/status`.
- [ ] Run one test command to confirm environment works.
- [ ] Have the session module file open on a second screen or printed.

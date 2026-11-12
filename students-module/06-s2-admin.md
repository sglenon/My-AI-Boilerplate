# 06 — S2 Admin: Repeating Tasks and Skills

**Session 2, Part A — Exercise 5 content**

Lab exercises are in `12-lab-S2.md` (Exercise 5).

---

## EOD updates

An end-of-day (EOD) update is a short summary of what you did today, what is in progress, and what the next person needs to know.

This repo has an EOD-updates skill at `study-and-documentation/eod-updates/SKILL.md`.

Invoke it at the end of any work session:
```
> /eod-updates
```

The skill reads your session, the files you touched, and the git log. It produces a formatted update you can paste into Slack, email, or a ticket.

[CONFIRM: check whether `study-and-documentation/eod-updates/SKILL.md` is installed in your `.claude/skills/`]

---

## Ticket updates

If your team uses a ticket system, Claude can help you write ticket updates.

[CONFIRM: which ticket system your team uses — Linear, Jira, GitHub Issues, Zoho, other]

**With Linear MCP connected:**
```
> Update ticket ENG-123 with a progress note. What I did: fixed the login bug in auth.js. Status: in review.
```
[CONFIRM: Linear MCP URL and whether it is connected]

**Without MCP (paste manually):**
```
> Write a progress update for a ticket about fixing the login bug. I fixed the undefined-user logic error. The fix is in review. What should the update say?
```

Copy the output and paste it into your ticket system.

---

## Handover notes

A handover note tells the next person what state the work is in.

```
> Write a handover note for the work I did today in this repo. Include: what changed, what is still in progress, what the next person should do first, and any gotchas.
```

For a visual summary of the system state:
```
> Create a visual diagram of the main components of this system and how they connect. Output as Mermaid markdown.
```

---

## Golden test sets and QA

A golden test set is a known-good input/output pair that you use to verify system behavior.

```
> Look at this function and generate 5 test cases that cover edge cases. Include the expected output for each. Format as a table.
```

```
> Here is my test suite. Which cases are missing? What would you add to give full coverage?
```

For QA work:
```
> I want to test this API endpoint. Write a test script that sends 10 requests covering normal use, edge cases, and error conditions.
```

---

## Build a skill for a repeating task

If you do the same task more than twice, make a skill for it.

### How

1. Identify the task. Write down the steps you follow every time.
2. Create the skill folder:
   ```bash
   mkdir -p .claude/skills/my-task
   ```
3. Write `SKILL.md`:
   ```yaml
   ---
   name: my-task
   description: One sentence about when Claude should use this skill.
   allowed-tools: Read, Glob, Grep
   user-invocable: true
   argument-hint: "[what to pass as argument]"
   ---

   ## Step 1 — [action]

   [Instructions]

   ## Step 2 — [action]

   [Instructions]

   ## Output

   [Exact format for the output]
   ```
4. Test it:
   ```
   > /my-task [a real example input]
   ```
5. Fix and repeat until the output is correct.

### Good candidates for skills

- Writing release notes from a git log
- Converting a failed pipeline log to a triage report
- Updating a ticket from your session summary
- Generating a PR description from the diff
- Creating a handover note in your team's format

The examples in this repo (like `study-and-documentation/ticket-runbook/SKILL.md` and `coding-skills/pipeline-triage/SKILL.md`) are good starting points.

---

## Check yourself

- `/eod-updates` runs and produces a formatted summary.
- You wrote a ticket update (with or without MCP).
- You wrote a handover note for your work today.
- You created a simple skill for one repeating task and it produces correct output.

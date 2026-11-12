# 04 — S1 Make an App: Calculator Demo

**Session 1, Part B — Exercise 3 content**

Lab exercises are in `11-lab-S1.md` (Exercise 3).

---

## The calculator demo

This demo shows three ways to give Claude the same task.
You run all three in parallel, in separate terminals.
The goal is to see the difference — in speed, quality, and control — between a plain prompt, plan mode, and orchestration.

The task: design and implement a calculator app.

---

## Terminal 1 — Plain prompt

Open a terminal in an empty folder:
```bash
mkdir calc-plain && cd calc-plain
claude
```

Type this exact prompt:
```
> Design a calculator app for me.
```

Watch what Claude does. It will immediately start generating code with minimal structure.

---

## Terminal 2 — Plan mode

Open a second terminal in a different folder:
```bash
mkdir calc-plan && cd calc-plan
claude --permission-mode plan
```

Type the same task:
```
> Design a calculator app for me.
```

In plan mode, Claude shows you what it will build before it builds it.
Read the plan. Notice what it includes and what it leaves out.
Approve or correct the plan. Then let Claude implement.

---

## Terminal 3 — Orchestration with sub-agents

Open a third terminal:
```bash
mkdir calc-orchestrate && cd calc-orchestrate
claude
```

Type this prompt to trigger orchestration:
```
> Design and build a calculator app. Use plan mode and sub-agents for each module: one agent for the core logic, one for the UI, one for the tests. Run them in parallel.
```

Or use the orchestrate skill if it is available:
```
> /orchestrate Design and build a calculator app with separate modules for core logic, UI, and tests.
```

[CONFIRM: check whether `coding-skills/orchestrate/SKILL.md` is installed in your project's `.claude/skills/`]

---

## After all three finish

Switch to each repo in turn and run:
```
> Explore the calculator repo you just created. How can we improve it?
```

Look at the difference in output between the three approaches.

Discuss with the person next to you:
- Which version is most complete?
- Which would you trust most without reviewing?
- What did the planner catch that the plain prompt missed?

---

## What to notice

| Approach | Typical outcome |
|----------|----------------|
| Plain prompt | Fast but may skip edge cases; structure varies |
| Plan mode | Slower start; plan is reviewable; you catch mistakes before code is written |
| Orchestration | Runs multiple agents in parallel; best for modular apps; requires more prompt precision |

None of these approaches removes the need for human review.
The plan mode version gives you the most control at the planning stage.
The orchestration version scales for larger tasks.

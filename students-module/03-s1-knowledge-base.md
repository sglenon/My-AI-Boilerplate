# 03 — S1 Knowledge Base: Map a Whole Repo

**Session 1, Part A — Exercise 2 content**

Lab exercises are in `11-lab-S1.md` (Exercise 2).

---

## What a knowledge base is

A knowledge base is a summary of your whole repo that Claude generates and saves.
It describes every module, what it does, and how the pieces connect.

**Why this matters:**

1. **Onboarding habit.** A new developer (or a returning one) can read the knowledge base to understand the project before touching code.
2. **Agent context.** When you use subagents or run Claude in a new session, the knowledge base gives Claude the context it needs to work accurately without re-reading every file.
3. **Mental model.** Building the knowledge base forces you to see the system as a whole. You will catch gaps, stale docs, and missing connections.

This is a habit — run it whenever you join a new repo or return after a break.

---

## How to build a knowledge base

### Option A: use the system-overview skill

This repo has a `system-overview` skill that does this automatically.

```
> /system-overview
```

The skill reads the repo structure, summarises each module, and writes the output to `.claude/knowledge-base.md`.

> To use this skill, make sure `study-and-documentation/system-overview/SKILL.md` is copied to `.claude/skills/system-overview/SKILL.md` in your project, or is accessible from your global skills folder.

### Option B: plain prompt

If the skill is not set up yet:

```
> Build a knowledge base of this entire repository. For each module or major folder, write one paragraph describing what it does, what it depends on, and how other parts of the system use it. Save the output to .claude/knowledge-base.md.
```

### Option C: explore and ask

Start with a broad question:
```
> What are the main entry points of this application and how do they connect?
```

Then go deeper:
```
> Describe the data flow from an incoming request to the database.
```

---

## Expected output

`.claude/knowledge-base.md` exists with one paragraph per major module.
Each paragraph names the module, what it does, its key dependencies, and who uses it.

---

## Check yourself

- Open `.claude/knowledge-base.md` and read it.
- Find one claim that seems wrong or incomplete.
- Verify it by reading the actual file Claude described.
- Correct Claude if needed:
  ```
  > The auth module does not use JWT — it uses session tokens. Please update the knowledge base.
  ```

Done when you have a knowledge base and can name one thing it got right and one thing you corrected.

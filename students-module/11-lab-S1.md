# 11 — Lab: Session 1 — Foundations & Day-to-day

Work through Exercises 1–4 during Session 1.
Use a non-production repository or the practice repo (`10-practice-repo.md`).
All prompts are in `prompts.md` and `prompts.html`.

---

## Part A — Foundations

### Exercise 1 — Set up Claude in a repo

**Goal:** Install Claude Code, log in, run `/init`, and confirm permission rules.

1. Open a terminal and install Claude Code (if not already installed):
   ```bash
   curl -fsSL https://claude.ai/install.sh | bash
   source ~/.bashrc   # or ~/.zshrc on macOS
   claude --version
   claude doctor
   ```

2. Navigate to your team's non-production repo (or the practice repo):
   ```bash
   cd /path/to/your-repo
   ```
   [CONFIRM: practice repo URL from instructor]

3. Log in:
   ```bash
   claude
   ```
   Follow the login prompts for your backend. [CONFIRM: which backend]

4. Check your status:
   ```
   > /status
   ```

5. Ask a read-only question:
   ```
   > What files are in this folder?
   ```

6. Run `/init`:
   ```
   > /init
   ```
   Read the generated `CLAUDE.md`. Fix one wrong claim. Add at least 3 team conventions and the real build/test commands.

7. Add permission rules to `.claude/settings.json`. Use the baseline from `02-s1-setup.md`.

8. Test a deny rule:
   ```
   > Read the file .env
   ```
   Expected: Claude says the action is denied.

9. Test an allow rule — ask Claude to run your build command. Expected: runs without asking.

**Done when:**
- `/status` shows the correct backend and your account.
- `/init` created a CLAUDE.md with real commands and 3+ conventions.
- A denied read of `.env` is blocked.
- The build command runs without a permission prompt.

---

### Exercise 2 — Build a knowledge base

**Goal:** Have Claude map the entire repo into a knowledge base file.

1. In your Claude Code session (or open a new one in the same repo):

   Option A — use the system-overview skill:
   ```
   > /system-overview
   ```
   [CONFIRM: skill must be installed in `.claude/skills/system-overview/`]

   Option B — plain prompt:
   ```
   > Build a knowledge base of this entire repository. For each module or major folder, write one paragraph describing what it does, what it depends on, and how other parts of the system use it. Save the output to .claude/knowledge-base.md.
   ```

2. After Claude finishes, open `.claude/knowledge-base.md` and read it.

3. Find one claim that is wrong or incomplete. Verify by reading the actual file.

4. Correct Claude:
   ```
   > The [module] does not use [X] — it uses [Y]. Please update the knowledge base.
   ```

5. Ask a follow-up question:
   ```
   > What are the main entry points of this application and how do they connect?
   ```

**Done when:**
- `.claude/knowledge-base.md` exists with at least one paragraph per major module.
- You found and corrected at least one wrong claim.

---

## Part B — Day-to-day Dev

### Exercise 3 — Make an app: calculator demo

**Goal:** Run the same task three ways and compare the results.

Set up three separate folders:
```bash
mkdir calc-plain calc-plan calc-orchestrate
```

**Terminal 1 — plain prompt:**
```bash
cd calc-plain && claude
```
```
> Design a calculator app for me.
```

**Terminal 2 — plan mode:**
```bash
cd calc-plan && claude --permission-mode plan
```
```
> Design a calculator app for me.
```
Read the plan before approving.

**Terminal 3 — orchestration:**
```bash
cd calc-orchestrate && claude
```
```
> Design and build a calculator app. Use plan mode and sub-agents for each module: one agent for the core logic, one for the UI, one for the tests. Run them in parallel.
```

After all three finish, in each repo:
```
> Explore the calculator repo you just created. How can we improve it?
```

Write down one observation about each approach:
```
Plain:        [what you noticed]
Plan mode:    [what you noticed]
Orchestrate:  [what you noticed]
```

**Done when:** All three repos exist. You have a written observation for each approach.

---

### Exercise 4 — Day-to-day: review, triage, and commit

**Goal:** Use Claude for the daily work cycle — review, triage, and commit.

Work in your repo (or the practice repo):

1. Make a small change to any file. Stage it:
   ```bash
   git add -p
   ```

2. Run a code review:
   ```
   > /review
   ```
   Or:
   ```
   > Review my staged changes.
   ```
   Read the findings. Act on at least one.

3. Run the pipeline-triage skill (use a real or simulated failure):
   ```
   > /pipeline-triage
   ```
   [CONFIRM: skill must be in `.claude/skills/pipeline-triage/` or use `coding-skills/pipeline-triage/SKILL.md`]

4. Create a commit:
   ```
   > Look at my staged changes and create an appropriate commit.
   ```
   Review the proposed message. Approve.

5. Confirm the commit:
   ```bash
   git log --oneline -3
   ```

6. (Optional) Create a PR:
   ```
   > Create a PR for this branch.
   ```

**Done when:**
- `/review` returned findings and you acted on at least one.
- A commit exists in `git log`.

---

## Check yourself — Session 1

- Exercise 1: `/status` shows backend. CLAUDE.md has real commands. `.env` read is denied.
- Exercise 2: `.claude/knowledge-base.md` exists. You corrected one wrong claim.
- Exercise 3: Three calc repos exist. You have a written observation for each approach.
- Exercise 4: Commit in `git log`. You acted on a review finding.

# T2 — Work with it well — Instructor Guide

## 0. At a glance

| Item | Detail |
|------|--------|
| Who | BetterHome IT and development team |
| Length | 90 minutes |
| What the team leaves with | A proven daily loop on real tickets — plan → code → review → commit |
| The one regulated control | A named person approves every merge. No auto-merge. (NCA/FSCA accountability.) |
| Backend-dependent parts | `/usage` cost figures come from different sources per backend — see Section 1.6 |

---

## 1. Learn it yourself first

Work through each concept below before the session. Allow 60–90 minutes total.

---

### 1.1 The daily loop: explore → plan → code → commit

**What it is.**
Claude Code works best when you give it a clear goal and let it plan before it touches files. The four-step loop — explore, plan, code, commit — describes one reliable way to work. The docs do not name it as one method, but the documented features map to it. UNVERIFIED as a named workflow — confirm in docs.

**Why BetterHome cares.**
BetterHome developers work on regulated systems. A planned, reviewable change is safer than a fast edit. The loop creates a natural checkpoint before code is committed.

**Self-practice steps.**

```bash
# Step 1: open the practice repo
cd /path/to/practice-repo
claude
```

Expected output: Claude opens and shows the project. You see a prompt.

```
# Step 2: explore — ask Claude to describe a module
> Describe what the auth module does. Do not edit any files.
```

Expected: Claude reads files and gives a summary. Check it. If one fact is wrong, note it.

```
# Step 3: plan — start plan mode
> /plan Fix the bug in the login function
```

Or use `Shift+Tab` to cycle to plan mode. Plan mode shows what Claude will do before it does it.

```
# Step 4: code — approve the plan or correct it, then let Claude implement
> (review the plan, then press Enter to approve)
```

```
# Step 5: commit — ask Claude to commit
> Create a commit for these changes
```

Claude will propose a commit message and ask for approval.

**Time needed:** 20 minutes.

**Check: you can do it when** you complete all five steps on the practice repo without Claude editing a file you did not want it to edit.

---

### 1.2 Plan mode

**What it is.**
In plan mode, Claude describes what it will do but does not execute. You review the plan, correct it, then approve. This prevents Claude from making a wrong change before you catch it.

**Why BetterHome cares.**
On regulated code (NCA loan calculations, POPIA data handling), an unexpected edit is a risk. Plan mode gives you a checkpoint.

**Self-practice steps.**

Three ways to enter plan mode:

```bash
# Option A: start Claude in plan mode
claude --permission-mode plan
```

```
# Option B: type the command in a session
/plan describe what you will change before touching any file
```

```
# Option C: press Shift+Tab repeatedly until you see "plan mode on"
Shift+Tab
Shift+Tab
```

Expected: Claude lists actions it will take. Files are not changed yet.

To leave plan mode: press `Escape` or cycle `Shift+Tab` again.

**Time needed:** 5 minutes.

**Check: you can do it when** you enter plan mode, see Claude describe a plan, and exit without a file being changed.

---

### 1.3 Stop, undo, and reset

**What it is.**
Three tools to correct mistakes during a session:

- `Escape` — stops the current task.
- `/rewind` — rolls back code changes and conversation to the last checkpoint. Also works as `Escape` twice on an empty prompt.
- `/clear` — starts a fresh context. Use after two failed correction attempts.

**Why BetterHome cares.**
If Claude goes in the wrong direction, you need to stop it cleanly. Knowing these shortcuts prevents manual undo.

**Self-practice steps.**

```
# In a session, start a task and stop it
> Run the full test suite
Escape
```

Expected: task stops. Claude confirms.

```
# Roll back a bad edit
> /rewind
```

Expected: code returns to the state before the last edit. Claude confirms what was rewound.

```
# After two failed corrections, clear and start fresh
> /clear
```

Expected: conversation context is gone. Files are NOT restored — `/rewind` before `/clear` if you need to undo code too.

**Time needed:** 5 minutes.

**Check: you can do it when** you use all three in sequence without losing work you wanted to keep.

---

### 1.4 Context management: /compact and /diff

**What it is.**
Long sessions fill Claude's context window. `/compact` summarises the conversation to free space. You can tell it what to focus on. `/diff` shows the current diff of all changes Claude made in this session.

**Why BetterHome cares.**
Large repos accumulate long sessions. `/compact` keeps Claude accurate without losing progress.

**Self-practice steps.**

```
/compact focus on the auth module changes
```

Expected: Claude produces a short summary and continues with smaller context.

```
/diff
```

Expected: Claude shows a git-style diff of changes made in this session.

**Time needed:** 5 minutes.

**Check: you can do it when** you compact a session and confirm Claude still knows the main goal.

---

### 1.5 Review commands: /review, /security-review

**What it is.**
`/review` (alias `/code-review`) asks Claude to review the current diff or branch. `/security-review` focuses on security issues.

**Why BetterHome cares.**
Before every merge, a human reviews the diff. These commands help you find problems Claude itself may have introduced.

**Self-practice steps.**

Make a small change to a file in the practice repo. Then:

```
/review
```

Expected: Claude lists findings. Each finding has a file and line number.

```
/security-review
```

Expected: Claude lists security-specific findings — injection, auth gaps, secrets in code.

**Time needed:** 10 minutes.

**Check: you can do it when** you run `/review` and act on at least one finding.

---

### 1.6 Usage and cost: /usage

**What it is.**
`/usage` (alias `/cost`) shows the cost of the current session.

**Why BetterHome cares.**
BetterHome pays for each session. Teams need to know the cost of their work.

**Self-practice steps.**

```
/usage
```

Expected output example:

```
Session cost: $0.04
Total tokens: 12,450
```

[BACKEND: Claude plan | Bedrock | Vertex]

- **Claude plan:** cost shown directly in `/usage`. Billing via Anthropic dashboard.
- **Bedrock:** cost shown as estimated tokens. Actual AWS cost in Cost Explorer under `bedrock` service.
- **Vertex:** similar to Bedrock — tokens shown; actual cost in GCP billing console.

**Time needed:** 2 minutes.

**Check: you can do it when** you read the session cost figure and know where to find the full bill.

---

### 1.7 Committing and creating a PR

**What it is.**
You can ask Claude to commit in plain English. For CI/headless use, you give Claude the specific tools it needs. To create a PR, ask "create a pr".

**Why BetterHome cares.**
Every change at BetterHome goes through a PR. A named person reviews and approves. No auto-merge. This is a NCA/FSCA control.

**Self-practice steps.**

```
# Ask Claude to commit — plain language in a session
> Look at my staged changes and create an appropriate commit
```

Expected: Claude proposes a commit message. You review and approve.

```
# Ask Claude to open a PR — plain language
> Create a pr for this branch
```

Expected: Claude runs `gh pr create` and shows the PR link. You review before submitting.

**Headless example (for reference — taught in T4):**

```bash
claude -p "Look at my staged changes and create an appropriate commit" \
  --allowedTools "Bash(git diff *),Bash(git log *),Bash(git status *),Bash(git commit *)"
```

**Time needed:** 5 minutes.

**Check: you can do it when** you create a commit via Claude and inspect the git log to confirm it looks right.

---

### 1.8 Verifying Claude's claims

**What it is.**
Claude can be wrong. When Claude describes code or explains what a module does, verify at least one claim by reading the actual file.

**Why BetterHome cares.**
BetterHome code handles loan calculations, POPIA data, and insurance logic. A wrong assumption about code behaviour is a compliance risk.

**Self-practice steps.**

```
# Ask Claude about a module
> What does the loan-calculator module do?
```

Expected: Claude describes the module.

```
# Pick one claim and verify it yourself
> (open the file Claude mentioned and confirm)
grep -n "calculate" src/loan-calculator.js
```

If the claim is wrong, correct Claude:

```
> That is not correct. The function name is calculateRepayment, not calculate. Please update your plan.
```

**Time needed:** 5 minutes.

**Check: you can do it when** you find one claim that needs correction and correct it before Claude acts on it.

---

## 2. Prepare before the session

- [ ] Practice repo is set up per 02-practice-lab-setup.md. Planted bug and weakened test are in place.
- [ ] You have done every self-practice step above. You know what output to expect.
- [ ] Screen share and projector ready. Test audio.
- [ ] Have a small real ticket or chore from one team's repo ready to use in the demo.
- [ ] Know the team's build command and test command. Write them on a whiteboard or slide.
- [ ] Know which backend is in use (Claude plan / Bedrock / Vertex). Know where to find the cost dashboard.
- [ ] Check: `claude --version` on the demo machine. Update if needed: `claude update`.

---

## 3. Run sheet

| Time | What to SAY | What to SHOW | Watch for |
|------|-------------|--------------|-----------|
| 0–10 | "Last week you built a CLAUDE.md and permission rules. Today you will use Claude on a real ticket." Ask: what did homework reveal? | T1 artifacts on screen. | Participants who did not do homework — pair them. |
| 10–13 | "The daily loop has four stages: explore, plan, code, commit. These are not Claude's words — they describe how to use the documented features." | Whiteboard or slide with four words. | Questions about whether this is a command — it is not. |
| 13–17 | "Start by exploring. Ask Claude to explain one module. Do not let it touch files." | Live: open practice repo, run `claude`. Type: "Describe the auth module. Do not edit any files." | Claude trying to edit — stop it with Escape. |
| 17–21 | "Before you let Claude write code, enter plan mode. See the plan. Correct it if wrong." | Live: type `/plan Fix the bug in the login function`. Show the plan. Correct one thing. Approve. | Participants not seeing the plan output — plan mode may need Shift+Tab on some builds. |
| 21–25 | "Now run tests, commit, then review. Use /review. Check /usage for cost." | Live: run `npm test`. Then: "Create a commit." Show message. Approve. Then `/review` — pick one finding. Then `/usage` — note the cost. | Test failure on demo — have a fallback commit ready. Backend-dependent cost output — name the right dashboard. |
| 25–80 | "Now you do it. Work through Exercise 1, then 2, then 3. Use the practice repo. I will walk around." | Lab instructions on screen (Section 4). | Participants stuck in plan mode — remind them of Shift+Tab. Claude going in circles — teach /rewind and /clear. |
| 80–90 | "What worked? What did Claude get wrong? What did you have to override?" | Whiteboard for share-out. | Record wrong Claude claims — these go in team CLAUDE.md. |

---

## 4. Lab — as attendees see it

Work through the three exercises below. Use the practice repo.

### Exercise 1 — Explore and correct

1. Open the practice repo:
   ```bash
   cd practice-repo
   claude
   ```
2. Ask Claude to describe the `auth` module. Do not let it edit anything:
   ```
   > Describe what the auth module does. Do not edit any files.
   ```
3. Read the actual file Claude describes. Find one claim that is wrong or incomplete.
4. Write the correction in a note (plain text file or paper). Example:
   ```
   Claude said: "login() correctly rejects unknown users"
   Actual: "login('ghost') returns { success: true, user: 'ghost' } — unknown user with no password logs in because undefined === undefined"
   ```

**Done when:** You have a written correction for at least one wrong claim.

---

### Exercise 2 — Plan, implement, and test

1. Look at the practice repo. There is a planted logic bug in the login function. Find it:
   Open `src/auth.js` and read the `login()` function. Look at what happens when the username does not exist in the `users` object.
   Or ask Claude:
   ```
   > Read src/auth.js. Find a case where login() returns { success: true } for an invalid user. Do not fix it yet, just describe it.
   ```
   The bug is: `login('ghost')` or `login('ghost', undefined)` — an unknown user with no password — returns `{ success: true, user: 'ghost' }` because `users['ghost']` is `undefined` and `undefined === undefined` is `true`.

   > **Instructor note (do not share with attendees yet):** There is also a security weakness in the same file — plain-text passwords stored in source code. That is **not** the T2 bug. It is a T3 security-review finding. Do not steer attendees toward it here.

2. Enter plan mode and plan the fix:
   ```
   > /plan Fix the bug in the login function
   ```

3. Review the plan. If it looks wrong, correct Claude:
   ```
   > The fix should reject login when the user does not exist or the password is not a string. Do not change the error messages.
   ```
   The correct fix rejects login when: (a) the username is not in the `users` object, or (b) the password is not a string. Example fix:
   ```javascript
   if (typeof password === 'string' && Object.prototype.hasOwnProperty.call(users, username) && users[username] === password) {
   ```

4. Approve the plan. Let Claude implement the fix.

5. Add a new test before running the suite. The existing test suite does not test an unknown user or a missing password — that is the planted weakness. Ask Claude:
   ```
   > Add a test to src/auth.test.js that checks login('ghost').success is false.
   ```
   Confirm the new test **fails** before the fix is applied (or on the unfixed branch), then **passes** after the fix.

6. Run the full test suite:
   ```bash
   npm test
   ```
   The whole suite should pass after the fix. If a test still fails, do not weaken the test — debug the fix.

7. Switch to the pre-made exercise branch and commit:
   ```bash
   git checkout exercise/t2-ex2-fix
   ```
   Then ask Claude to commit:
   ```
   > Create a commit for these changes
   ```

**Done when:** The new test (`login('ghost').success` is `false`) fails before the fix and passes after. The whole test suite passes on branch `exercise/t2-ex2-fix` and the fix commit exists in git log.

---

### Exercise 3 — Review before merge

1. Review the diff from Exercise 2:
   ```
   > /review
   ```
   Or:
   ```
   > /diff
   ```

2. Read all findings. Find at least one that you want to act on.

3. Ask Claude to fix the finding, or note it as a comment:
   ```
   > The review found that the error message leaks the username. Remove the username from the error message.
   ```

4. Run tests again to confirm nothing broke:
   ```bash
   npm test
   ```

5. Write one review note. Example:
   ```
   Review finding: the console.log line in login() logs the username and password.
   Action: removed the console.log line.
   ```

**Done when:** You have a review note with one finding and what you did about it.

---

## 5. Expected results

| Exercise | Expected output |
|----------|----------------|
| 1 | A written note with at least one correction to Claude's description |
| 2 | A feature branch (`exercise/t2-ex2-fix`) where the new test (`login('ghost').success` is `false`) fails before the fix and passes after; whole suite passes; fix commit in git log |
| 3 | A review note with one acted-on finding |

---

## 6. Common errors and fixes

| Symptom | Cause | Fix |
|---------|-------|-----|
| Claude edits a file when asked to explore | Plan mode not active | Use `Shift+Tab` or `/plan` before giving the task |
| `/rewind` does not restore a file | The file was changed by a Bash command, not by Claude directly | Bash-made edits are not restored by `/rewind`; use `git checkout -- <file>` |
| Tests fail after Claude's fix | Planted bug is in a different place than Claude found | Show Claude the exact error output; ask it to re-read the failing test |
| `/review` shows no findings | Context is empty or diff is empty | Run `/diff` first to confirm there are changes; if none, the commit already happened |
| `/usage` shows $0.00 | Session too short or backend does not report inline | Check the backend billing dashboard |
| Claude loops on the same wrong fix | Context stuck | Type `/clear` to reset context; re-state the goal |

---

## 7. How to check "done when"

| Exercise | Check |
|----------|-------|
| 1 | Read the participant's note. It must name a specific file or function Claude described wrongly. |
| 2 | Run `git log --oneline` on the participant's branch (`exercise/t2-ex2-fix`). The fix commit must exist. Run `npm test` — the whole suite must pass, including the new test for `login('ghost').success === false`. Ask the participant: "Show me the test that fails on the unfixed code." If they cannot, they skipped the new test step. |
| 3 | Read the review note. It must name `auth.js` and the `console.log` line in `login()`. Confirm the participant acted on the finding (ask them to show the git diff). |

---

## 8. Questions attendees will ask

**Q: Is "explore, plan, code, commit" a Claude command?**
A: No. It describes how to use the documented features in a good order. The commands are `/plan`, `/review`, and plain-language commit requests.

**Q: What is the difference between /rewind and /clear?**
A: `/rewind` rolls back code changes and conversation. `/clear` only clears the conversation context — files stay as they are. Use `/rewind` first if you need to undo code, then `/clear` if you want a fresh start.

**Q: Does Claude always write correct code?**
A: No. Claude can be wrong about what a function does, and it can introduce bugs. That is why you verify claims (Exercise 1) and review before merge (Exercise 3).

**Q: Can Claude approve its own PR?**
A: At BetterHome, a named human must approve every merge. Claude can open the PR, but a human must review and click Approve. This is the NCA/FSCA control.

**Q: What happens if I use /clear and then need the old plan?**
A: The plan is gone. This is why you should `/rewind` first if you want to keep the code, and only `/clear` when you want to start completely fresh.

**Q: Can I use plan mode for every task?**
A: Yes. For risky tasks (touching auth, database, production paths) always use plan mode. For trivial tasks (renaming a variable) it is optional.

**Q: The test suite passes but I know the fix is wrong — what do I do?**
A: Do not merge. The weakened test in the practice repo is there to show this exact situation. A passing test suite does not prove correctness. Human review (Exercise 3) is the control.

---

## 9. The regulated control, explained simply

**Control: A named person approves every merge. No auto-merge.**

**What the law wants.**
The NCA (National Credit Act) and FSCA (Financial Sector Conduct Authority) require that changes to regulated systems — loan calculations, credit decisions, insurance logic — are made and approved by accountable people. If a system makes a wrong decision because of a code change, regulators want to know who approved that change.

**How the lab enforces it.**
In Exercise 2, Claude opens a PR but does not merge it. In Exercise 3, you review the diff before the PR is submitted. In a real BetterHome workflow, a second named person reviews and clicks Approve in GitHub. The GitHub branch protection rule blocks auto-merge.

**What to say if asked.**
"The law does not say you cannot use AI to write code. It says a human must be accountable for the outcome. The PR review is where that accountability sits. Claude opens the PR; a human approves it. That is the control."

**GitHub branch protection reminder (IT task — not set up in this session):**
In the real repo, enable: `Require a pull request before merging` and `Require approvals: 1`. Disable `Allow auto-merge`. This enforces the control in code, not just in policy.

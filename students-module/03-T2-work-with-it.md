# 03 — T2: Work with It Well

This file covers the T2 session. Lab exercises are in `12-lab-T2.md`.

---

## The daily loop: explore → plan → code → commit

### What it is

UNVERIFIED as a named workflow — confirm in docs.

A reliable way to work with Claude Code is to use four steps in order:

1. **Explore** — ask Claude to describe a module. Do not let it edit anything yet.
2. **Plan** — ask Claude to plan the change before it touches files.
3. **Code** — approve the plan. Let Claude implement it. Run tests.
4. **Commit** — ask Claude to create a commit. Review the message. Approve.

The docs cover plan mode, `/review`, and plain-language commit requests as separate features.
Using them in this order creates a natural checkpoint before code is committed.

### Why it matters at BetterHome

BetterHome developers work on regulated systems.
A planned, reviewable change is safer than a fast edit.
The loop creates a checkpoint before code is committed.

### How

1. Open the practice repo in Claude Code:
   ```bash
   cd practice-repo
   claude
   ```
2. Explore — ask Claude to describe a module without editing:
   ```
   > Describe what the auth module does. Do not edit any files.
   ```
3. Plan — start plan mode and describe the task:
   ```
   > /plan Fix the bug in the login function
   ```
   Or press Shift+Tab until the mode shows `plan mode on`.
4. Code — review the plan. Correct any wrong detail. Approve. Let Claude implement.
5. Run tests:
   ```bash
   npm test
   ```
6. Commit — ask Claude to create a commit:
   ```
   > Create a commit for these changes
   ```
   Claude proposes a commit message. Review it. Approve.

### Expected output

You complete all steps without Claude editing a file you did not want it to edit.
The test suite passes.

### Check yourself

You can describe each step in one sentence.
You have created a commit via Claude and confirmed it in `git log`.

---

## Plan mode

### What it is

In plan mode, Claude describes what it will do but does not execute.
You review the plan, correct it if needed, then approve.
Only then does Claude make changes.

### Why it matters at BetterHome

On regulated code (NCA loan calculations, POPIA data handling), an unexpected edit is a risk.
Plan mode gives you a checkpoint before any file is touched.

### How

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

To leave plan mode: press Escape or cycle Shift+Tab again.

### Expected output

Claude lists the actions it will take. Files are not changed yet.

### Check yourself

You enter plan mode, see Claude describe a plan, and exit without a file being changed.

---

## Stop, undo, and reset

### What it is

Three tools to correct mistakes during a session:

- `Escape` — stops the current task.
- `/rewind` — rolls back code changes and conversation to the last checkpoint. Also works as Escape twice on an empty prompt. Aliases: `/checkpoint`, `/undo`.
- `/clear` — starts a fresh context. Clears conversation history. Files are NOT restored.

**Important:** Use `/rewind` before `/clear` if you need to undo code changes. `/clear` does not restore files.
Bash-made edits (for example, a file deleted by a shell command) are not restored by `/rewind`. Use `git checkout -- <file>` for those.

### Why it matters at BetterHome

If Claude goes in the wrong direction, you need to stop it cleanly.
These shortcuts prevent manual undo.

### How

1. Stop a running task:
   ```
   Escape
   ```
2. Roll back a bad edit:
   ```
   > /rewind
   ```
3. After two failed correction attempts, clear and start fresh:
   ```
   > /clear
   ```

### Expected output

`/rewind` returns code to the state before the last edit. Claude confirms what was rewound.
`/clear` removes the conversation context. Files stay as they are.

### Check yourself

You use all three in sequence without losing work you wanted to keep.

---

## Context management: /compact and /diff

### What it is

Long sessions fill Claude's context window.
`/compact` summarises the conversation to free space. You can tell it what to focus on.
`/diff` shows the current diff of all changes Claude made in this session.

### Why it matters at BetterHome

Large repos accumulate long sessions.
`/compact` keeps Claude accurate without losing progress.

### How

```
/compact focus on the auth module changes
```

```
/diff
```

### Expected output

`/compact` produces a short summary. Claude continues with smaller context.
`/diff` shows a git-style diff of changes made in this session.

### Check yourself

You compact a session and confirm Claude still knows the main goal.

---

## Review before merge: /review and /security-review

### What it is

`/review` (alias `/code-review`) asks Claude to review the current diff or branch.
`/security-review` focuses on security issues: injection, auth gaps, secrets in code.

### Why it matters at BetterHome

Before every merge, a human reviews the diff.
These commands help you find problems Claude itself may have introduced.

### How

Make a small change to a file. Then:

```
> /review
```

```
> /security-review
```

### Expected output

`/review` lists findings. Each finding has a file and line number.
`/security-review` lists security-specific findings.

### Check yourself

You run `/review` and act on at least one finding.

---

## Usage and cost: /usage

### What it is

`/usage` (alias `/cost`) shows the cost of the current session.

### Why it matters at BetterHome

BetterHome pays for each session.
Teams need to know the cost of their work.

### How

```
> /usage
```

[BACKEND: Claude plan | Bedrock | Vertex]

- **Claude plan:** cost shown directly in `/usage`. Billing via Anthropic dashboard.
- **Bedrock:** tokens shown. Actual AWS cost in Cost Explorer under the `bedrock` service.
- **Vertex:** tokens shown. Actual cost in GCP billing console.

### Expected output

```
Session cost: $0.04
Total tokens: 12,450
```

### Check yourself

You read the session cost figure and know where to find the full bill for your backend.

---

## Commit and create a PR

### What it is

You ask Claude to commit in plain English.
For CI or headless use, you give Claude the specific tools it needs.
To create a PR, ask "create a pr".

### Why it matters at BetterHome

Every change at BetterHome goes through a PR.
A named person reviews and approves.
No auto-merge.
This is a NCA/FSCA control.

### How

Ask Claude to commit — plain language in a session:
```
> Look at my staged changes and create an appropriate commit
```

Expected: Claude proposes a commit message. You review and approve.

Ask Claude to open a PR:
```
> Create a pr for this branch
```

Expected: Claude runs `gh pr create` and shows the PR link. You review before submitting.

Headless example (reference — taught in T4):
```bash
claude -p "Look at my staged changes and create an appropriate commit" \
  --allowedTools "Bash(git diff *),Bash(git log *),Bash(git status *),Bash(git commit *)"
```

### Expected output

A commit exists in `git log`.
The commit message is correct.

### Check yourself

You create a commit via Claude and inspect `git log` to confirm it looks right.

---

## Verify Claude's claims

### What it is

Claude can be wrong.
When Claude describes code or explains what a module does, verify at least one claim by reading the actual file.

### Why it matters at BetterHome

BetterHome code handles loan calculations, POPIA data, and insurance logic.
A wrong assumption about code behaviour is a compliance risk.

### How

1. Ask Claude about a module:
   ```
   > What does the loan-calculator module do?
   ```
2. Pick one claim and verify it yourself:
   ```bash
   grep -n "calculate" src/loan-calculator.js
   ```
3. If the claim is wrong, correct Claude:
   ```
   > That is not correct. The function name is calculateRepayment, not calculate. Please update your plan.
   ```

### Expected output

Claude updates its understanding and continues with the corrected information.

### Check yourself

You find one claim that needs correction and correct it before Claude acts on it.

# Optional Intro — Intro to Claude Code — Instructor Guide

## 0. At a glance

| Item | Detail |
|------|--------|
| **Who** | People who are new to the command line. Fluent developers can skip this. |
| **Length** | 90 minutes |
| **What participants leave with** | A working Claude Code install; confidence using the terminal; understanding of what Claude Code is and is not |
| **The one regulated control** | Never paste customer data (names, ID numbers, policy numbers) into prompts |
| **Backend-dependent parts** | Login step (§1 "Learn it yourself first") |

---

## 1. Learn it yourself first

### Concept 1: What is the terminal?

The terminal is a window where you type commands. The computer runs those commands and prints the result.
You do not need to click on icons. You type text and press Enter.
Claude Code runs in the terminal.

**Why BetterHome cares:** Claude Code is a command-line tool. Everyone on the team must know how to open a terminal, navigate folders, and run a command.

**Self-practice:** Open a terminal on your machine.
- macOS: press Cmd+Space, type "Terminal", press Enter.
- Linux: press Ctrl+Alt+T or search for "Terminal".
- Windows: open "Windows Terminal" or "PowerShell".

Type this command and press Enter:
```bash
pwd
```
Expected output: the path to your current folder. For example:
```
/home/lars
```

Type this command to list files:
```bash
ls
```
Expected output: a list of files in the current folder.

Navigate to a folder:
```bash
cd Desktop
ls
```

Go back up one folder:
```bash
cd ..
```

**Time needed:** 10 minutes.

**Check: you can do it when** you can open a terminal, navigate to a folder, and list its files.

---

### Concept 2: Install Claude Code

Install Claude Code using this command.
```bash
curl -fsSL https://claude.ai/install.sh | bash
```
Expected: the installer prints a progress message, then "Installation complete" (or similar).

If `curl` is not available, install it first. The installer page at code.claude.com shows alternatives.

Verify the install:
```bash
claude --version
```
Expected output: a version number. For example:
```
1.0.0
```

Run the health check:
```bash
claude doctor
```
Expected output: a summary of your environment. All items should be green or OK.

**Time needed:** 10 minutes.

**Check: you can do it when** `claude --version` prints a version number and `claude doctor` shows no errors.

---

### Concept 3: Log in

[BACKEND: Claude plan | Bedrock | Vertex]

**Claude plan:**
Run `claude` in a folder. A browser tab opens. Sign in with SSO (your company login). After login, the browser closes and Claude Code starts in the terminal.

**Bedrock:**
Set environment variables, then run `claude`. See `92-claude-code-facts.md` §2 for the exact variables. Run `/setup-bedrock` inside a Claude Code session for a guided setup.

**Vertex:**
Set environment variables, then run `claude`. See `92-claude-code-facts.md` §2 for the exact variables.

After login:
```bash
claude auth status
```
Expected: shows your logged-in account.

**Time needed:** 10 minutes.

**Check: you can do it when** `claude auth status` shows your account without errors.

---

### Concept 4: Ask a read-only question

After login, type a question. This example asks Claude to list the files:
```
> What files are in this folder?
```
Press Enter. Claude reads the folder and prints a list.

This is a read-only command. Claude does not change any files.

**Why this matters:** Always start with a read-only question. Confirm Claude understands the project before you ask it to change anything.

**Self-practice:** Ask Claude to explain one file in the practice repo:
```
> Explain what src/calculator.js does.
```
Expected: Claude reads the file and explains it.

**Time needed:** 5 minutes.

**Check: you can do it when** Claude answers a question about a file without errors.

---

### Concept 5: Plan mode and key commands

**Plan mode:** Ask Claude to plan before it changes anything.
Press Shift+Tab to cycle through permission modes. Stop when you see "plan mode on" at the bottom of the screen.
In plan mode, Claude shows what it would do. It does not make changes until you approve.

You can also type:
```
> /plan fix the divide-by-zero bug
```
Claude will show a plan and wait for your approval.

**Key commands:**

| Command | What it does |
|---------|-------------|
| Esc | Stop the current action |
| Shift+Tab | Cycle through permission modes (plan, default, etc.) |
| `/rewind` | Undo the last change (also `/checkpoint`, `/undo`) |
| `/clear` | Start a fresh session. Clears the conversation history. |
| `/usage` | Show cost and token usage for this session (also `/cost`) |
| `/exit` | Exit Claude Code. You can also press Ctrl+C. |

**Self-practice:**
1. Enter plan mode: press Shift+Tab until you see "plan mode on".
2. Ask Claude to fix the bug in `src/formatter.js`.
3. Read the plan. Press Esc to cancel without making changes.
4. Type `/rewind` to confirm there is nothing to undo.
5. Type `/clear` to start fresh.
6. Type `/usage` to see the cost.

**Time needed:** 10 minutes.

**Check: you can do it when** you can enter plan mode, read a plan, cancel it, and check usage.

---

## 2. Prepare before the session

- [ ] Confirm that all attendees have a working terminal.
- [ ] Confirm that all attendees can install software (or install Claude Code for them before the session).
- [ ] Confirm the backend and have login instructions ready.
- [ ] Have the practice repo URL ready. Attendees will clone it.
- [ ] Test the install and login steps on a fresh machine if possible.

---

## 3. Run sheet

| Time | What to SAY | What to SHOW | Watch for |
|------|-------------|--------------|-----------|
| 0–10 min | "Today we learn what the terminal is and how to run Claude Code. No coding experience needed." | Open a terminal. Run `pwd` and `ls`. | Some attendees may never have seen a terminal. Go slowly. |
| 10–25 min | "Claude Code is an AI assistant that works in the terminal. We install it with one command." | Run the install command. Run `claude --version`. Run `claude doctor`. | Install errors (network, permissions). See §6. |
| 25–40 min | "Login links Claude to your company account. After login, Claude knows who you are." | Walk through login for the chosen backend. Run `claude auth status`. | SSO may require IT setup. Confirm before the session. |
| 40–55 min | "Let us ask Claude a question. We will read a file. Claude will not change anything." | Open the practice repo. Ask a read-only question. Show the response. | Some attendees may try to ask Claude to change things. Remind them to use plan mode first. |
| 55–75 min | "Plan mode shows what Claude will do before it does it. Use it when you are unsure." | Show plan mode. Run a plan. Cancel with Esc. Show `/rewind`, `/clear`, `/usage`. | Shift+Tab may not work in all terminals. Show the `/plan` command as an alternative. |
| 75–90 min | "One rule: never paste customer names, ID numbers, or policy numbers into a prompt." | Show a prompt. Point to where NOT to put customer data. | Ask attendees to repeat the rule back to you. |

---

## 4. Lab — as attendees see it

### Exercise 1: Install and verify

1. Open a terminal.
2. Install Claude Code:
   ```bash
   curl -fsSL https://claude.ai/install.sh | bash
   ```
3. Verify:
   ```bash
   claude --version
   claude doctor
   ```

**Done when:** `claude --version` prints a version number and `claude doctor` shows no errors.

### Exercise 2: Log in

1. Run `claude` in the practice repo folder.
2. Follow the login prompts for your backend. [CONFIRM: backend]
3. Verify:
   ```bash
   claude auth status
   ```

**Done when:** `claude auth status` shows your account.

### Exercise 3: Ask a read-only question

1. Open Claude Code in the practice repo:
   ```bash
   cd betterhome-practice
   claude
   ```
2. Ask: `What files are in this folder?`
3. Ask: `Explain what src/calculator.js does.`

**Done when:** Claude answers both questions without errors.

### Exercise 4: Use plan mode and key commands

1. Press Shift+Tab until you see "plan mode on".
2. Ask: `Fix the bug in src/formatter.js`
3. Read the plan. Do not approve it yet. Press Esc to cancel.
4. Type `/rewind`. Confirm nothing was changed.
5. Type `/clear`.
6. Type `/usage`.

**Done when:** You can enter plan mode, cancel, and check usage.

---

## 5. Expected results

| Exercise | Expected result |
|----------|----------------|
| 1 | `claude --version` prints a version; `claude doctor` shows no errors |
| 2 | `claude auth status` shows the account |
| 3 | Claude explains the files and the calculator module |
| 4 | Plan appears; Esc cancels; `/rewind` says nothing to undo; `/usage` shows cost |

---

## 6. Common errors and fixes

| Symptom | Cause | Fix |
|---------|-------|-----|
| `curl: command not found` | curl not installed | Install curl, or use the alternative install method from the docs |
| `claude: command not found` after install | PATH not updated | Restart the terminal, or run `source ~/.bashrc` (Linux) / `source ~/.zshrc` (macOS) |
| Login browser does not open | No default browser | Open the printed URL manually |
| `claude doctor` shows red items | Missing dependencies | Follow the error message for each item |
| Shift+Tab does not change mode | Terminal captures the key | Use `/plan` command instead |

---

## 7. How to check "done when"

| Exercise | Check |
|----------|-------|
| 1 | Run `claude --version` and `claude doctor`. Both succeed. |
| 2 | Run `claude auth status`. Shows account name. |
| 3 | Claude prints a description of the files and the calculator module. No errors. |
| 4 | Plan mode text appears at the bottom of the screen. Plan shows. Esc cancels. `/usage` shows a cost. |

---

## 8. Questions attendees will ask + answers

**Q: Do I need to know how to code to use Claude Code?**
A: No. You need to know how to open a terminal and run a command. Claude does the coding.

**Q: Can Claude see my whole computer?**
A: Claude can read files in the folder you open it in. The permission rules we set in Module 1.5 control what it can access.

**Q: Is my conversation private?**
A: Check the data terms for the backend we use with Tessa or legal. Do not paste customer data into prompts.

**Q: What does "plan mode" actually do?**
A: In plan mode, Claude shows you what it will do. It does not make any changes until you tell it to continue. It is a safety check.

**Q: Can I undo what Claude does?**
A: Yes. `/rewind` undoes the last change to the conversation and code. But it does not undo changes that bash commands made (like deleting a file). Be careful with destructive commands.

---

## 9. The regulated control, explained simply

**What the rule is:**
Never paste customer data into a Claude Code prompt.
This includes names, ID numbers, policy numbers, loan amounts, or any personal information.

**Why:**
When you paste data into a prompt, it becomes part of the conversation that is sent to the AI backend.
POPIA requires that personal data is used only for the purpose it was collected for.
Using customer data to train or run an AI model may not match that purpose.

**How to follow it:**
Use dummy data or placeholders in prompts. For example:
- Do: "Fix the function that formats a loan amount."
- Do not: "Fix the function that formats R 450 000 for John Smith's policy number 12345678."

**What to say:**
"The rule is simple: never paste customer data into a prompt. Use dummy data or describe the problem without real names or numbers."

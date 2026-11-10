# T1 — Set It Up Properly — Instructor Guide

## 0. At a glance

| Item | Detail |
|------|--------|
| **Who** | Full IT and development team |
| **Length** | 90 minutes |
| **What teams leave with** | `CLAUDE.md` + permission and sandbox baseline in the team repo |
| **The one regulated control** | Deny by default for production credentials and POPIA-sensitive paths |
| **Backend-dependent parts** | Login step (SSO, Bedrock, or Vertex); `/status` output differs per backend |

**Prerequisite:** Module 1.5 must be complete before T1. IT must have deployed managed settings.

---

## 1. Learn it yourself first

### Concept 1: Install and login per backend

Install Claude Code (if not done in the optional intro):
```bash
curl -fsSL https://claude.ai/install.sh | bash
```

Verify:
```bash
claude --version
claude doctor
```
Expected: version number; all checks green.

[BACKEND: Claude plan | Bedrock | Vertex]

**Claude plan:** `claude` opens a browser. Sign in with SSO.

**Bedrock:**
```bash
export CLAUDE_CODE_USE_BEDROCK=1
export AWS_REGION=us-east-1
export AWS_PROFILE=your-profile-name
export ANTHROPIC_DEFAULT_SONNET_MODEL='us.anthropic.claude-sonnet-4-6'
aws sso login --profile=your-profile-name
claude
```
Check model IDs in the current Bedrock docs — they change.

**Vertex:**
```bash
gcloud config set project YOUR-PROJECT-ID
gcloud auth application-default login
export CLAUDE_CODE_USE_VERTEX=1
export CLOUD_ML_REGION=global
export ANTHROPIC_VERTEX_PROJECT_ID=YOUR-PROJECT-ID
claude
```

After login, run `/status` to confirm the backend:
```
> /status
```
Expected: shows API provider (Anthropic / Amazon Bedrock / Google Vertex AI) and setting sources.

**Why BetterHome cares:** Every developer must know how to log in with the company account. The backend determines billing and data handling. Use only the approved backend.

**Time needed:** 15 minutes.

**Check: you can do it when** `/status` shows the correct backend and your account.

---

### Concept 2: `/init` and CLAUDE.md

`/init` reads the project and creates a starter `CLAUDE.md`.
It adds the build/test commands it finds and some guessed conventions.

```
> /init
```
Expected: Claude creates or suggests changes to `CLAUDE.md`.

> If `CLAUDE.md` already exists, `/init` suggests changes but does not overwrite it.

After `/init`, read the file. Fix anything wrong. The key items to check:
1. Build command is correct and actually works.
2. Test command is correct and actually works.
3. At least 3 real team conventions are listed.
4. Restricted paths are listed.

CLAUDE.md format (source: facts §6):
```markdown
# Project notes
Build: `npm run build`
Test: `npm test`
Never edit files under `generated/`.
@docs/style-guide.md
```

Target: under 200 lines.

**Self-practice:**
1. Run `/init` in the practice repo.
2. Read the generated `CLAUDE.md`.
3. Fix one wrong claim.
4. Add the real build and test commands.
5. Add 3 team conventions.
6. Run the build command to confirm it works:
   ```bash
   npm run build
   ```
   Expected: `build OK` (or the build output of your project).

**Time needed:** 20 minutes.

**Check: you can do it when** `npm run build` and `npm test` both pass, and CLAUDE.md reflects that.

---

### Concept 3: Settings precedence

There are four settings levels. Higher levels override lower levels.

| Level | File | Who sets it | Shared? |
|-------|------|-------------|---------|
| Managed (highest) | `/etc/claude-code/managed-settings.json` (Linux) | IT | Yes — all users |
| Project local | `.claude/settings.local.json` | Developer | No — this machine only |
| Project | `.claude/settings.json` | Team | Yes — commit to repo |
| User (lowest) | `~/.claude/settings.json` | Developer | No — this user only |

For lists (like `permissions.allow`), all levels merge together.
For single values (like `sandbox.enabled`), the highest level wins.

**Self-practice:** Check which settings files are active:
```
> /status
```
Look for "Setting sources" in the output.

**Time needed:** 10 minutes.

**Check: you can do it when** you can explain which file wins when two files disagree.

---

### Concept 4: Allow / ask / deny permission rules

Permission rules go in `.claude/settings.json` (project level) or managed settings (IT level).

Format: `Tool` or `Tool(specifier)`.

Evaluation order: deny → ask → allow. First match wins. Deny cannot be overridden.

| Rule | Meaning |
|------|---------|
| `Bash(npm run test *)` | Allow any `npm run test` command |
| `Bash(git push *)` | Ask before any `git push` |
| `Read(./.env)` | Deny reading `.env` |
| `Read(./secrets/**)` | Deny reading anything under `secrets/` |
| `Edit(//srv/prod/**)` | Deny editing any path under `/srv/prod/` (absolute path) |

> Note: `//` at the start of a path means the filesystem root. This is how you deny absolute paths.

See `examples/settings.json` for the full baseline.

**Self-practice:**
1. Open `.claude/settings.json` in the practice repo.
2. Add or confirm the deny rules for `.env` and `secrets/`.
3. Test: in a Claude Code session, ask Claude to read `.env`.
   Expected: Claude says the action is denied.

**Time needed:** 15 minutes.

**Check: you can do it when** a denied read of `.env` is blocked and the reason is shown.

---

### Concept 5: Sandbox

The sandbox limits what Claude's bash commands can do.
It prevents writes outside the project folder, and blocks network access except to approved domains.

The sandbox does NOT limit the Read, Edit, Write, WebFetch, or MCP tools. Those are controlled by permission rules.

Enable the sandbox in a session:
```
> /sandbox
```
Or add to `.claude/settings.json`:
```json
{
  "sandbox": {
    "enabled": true,
    "failIfUnavailable": true
  }
}
```

Platform notes:
- **macOS:** sandbox works out of the box (Seatbelt).
- **Linux:** install `bubblewrap` and `socat` first:
  ```bash
  sudo apt-get install bubblewrap socat
  ```
- **WSL2:** works.
- **WSL1:** does NOT work. Use WSL2.
- **Native Windows:** does NOT work. Use WSL2.

**Self-practice:**
1. Enable the sandbox: type `/sandbox` in a session.
2. Run `/status`. Look for "Sandbox: enabled".
3. Try to write a file outside the project folder:
   ```bash
   touch /tmp/test-outside-project.txt
   ```
   The sandbox may allow this (temp is usually allowed). Try a path outside both project and temp.

**Time needed:** 10 minutes.

**Check: you can do it when** `/status` shows the sandbox as enabled.

---

### Concept 6: Permission modes

You can change how Claude handles permission prompts.

| Mode | What it means |
|------|--------------|
| `default` (= `manual`) | Asks before each action it is not sure about |
| `acceptEdits` | Auto-approves file edits; asks for bash |
| `plan` | Shows a plan; asks before all actions |
| `auto` | Uses a classifier to decide (not recommended for production) |
| `dontAsk` | Never asks; runs everything in `allow` list |
| `bypassPermissions` | Skips all permission checks (dangerous) |

Switch mode: press Shift+Tab in a session, or start with:
```bash
claude --permission-mode plan
```

> `auto` and `bypassPermissions` cannot be set from project or local settings — only from CLI or managed settings. IT can disable `bypassPermissions` org-wide with `permissions.disableBypassPermissionsMode: "disable"` in managed settings.

**Self-practice:** Press Shift+Tab three times. Watch the mode change at the bottom of the screen.

**Time needed:** 5 minutes.

**Check: you can do it when** you can describe each mode in one sentence.

---

## 2. Prepare before the session

- [ ] Confirm the backend. Have login instructions ready for each attendee.
- [ ] Confirm that Module 1.5 is complete and managed settings are deployed.
- [ ] Reset the practice repo to its starting state (see `02-practice-lab-setup.md`).
- [ ] Run `npm test` in the practice repo. Confirm 4 tests pass.
- [ ] Confirm that `.env` exists with dummy values and that a deny rule blocks it.
- [ ] Install `bubblewrap` and `socat` on Linux attendee machines.
- [ ] Have `examples/settings.json` and `examples/CLAUDE.md.sample` ready to copy.
- [ ] Run `claude update` to get the latest version.

---

## 3. Run sheet

| Time | What to SAY | What to SHOW | Watch for |
|------|-------------|--------------|-----------|
| 0–10 | "Module 1.5 is done. IT has deployed managed settings. Today each team adds CLAUDE.md and permission rules to their own repo." Ask: any login problems from the pre-work? | Show the agenda. Confirm managed settings are live (ask IT). | Attendees not yet logged in — pair them with someone who is. |
| 10–30 | "Login shows your backend. /status shows your settings. CLAUDE.md tells Claude your rules. Deny rules protect production paths. The sandbox is a second layer." | Live demo in the practice repo: (1) run `claude`, then `/status` — name the backend; (2) run `/init` — read output, fix one wrong claim, run the build/test commands; (3) show `examples/settings.json` — explain one deny rule, test it by asking Claude to read `.env` — it must be blocked; (4) run `/sandbox` — show `/status` with sandbox on. | Login failures (see §6). `/init` commands wrong — always run them to verify. Deny rule not matching file path. Linux: `bubblewrap` and `socat` needed for sandbox. |
| 30–80 | "Now you do it. Work through Exercise 1, 2, and 3 in your team repo. I will walk around." | Lab instructions on screen (Section 4). | Teams without real build commands — help them find one. Deny rules that do not match actual paths. |
| 80–90 | "Share what you built. What was hard? What did you have to change?" | Each team shows their CLAUDE.md and one working command. Record wrong claims on the whiteboard. | |

---

## 4. Lab — as attendees see it

### Exercise 1: Log in and open the team repo

1. Open a terminal.
2. Navigate to your team's non-production repo:
   ```bash
   cd /path/to/your-repo
   ```
3. Log in to Claude Code:
   ```bash
   claude
   ```
   Follow the login prompts for your backend. [CONFIRM: backend]
4. Run:
   ```
   > /status
   ```
5. Ask a read-only question:
   ```
   > What files are in this folder?
   ```

**Done when:** `/status` shows the correct backend and your account. Claude answers the question.

### Exercise 2: Run /init and fix CLAUDE.md

1. In the Claude Code session, run:
   ```
   > /init
   ```
2. Read the generated `CLAUDE.md`.
3. Fix one wrong claim.
4. Add the real build command and test command for your repo.
5. Add at least 3 team conventions.
6. Run the commands to confirm they work:
   ```bash
   npm run build
   npm test
   ```

**Done when:** Both commands run and produce correct output. CLAUDE.md reflects that.

### Exercise 3: Write permission rules

1. Open `.claude/settings.json` (or create it if it does not exist).
2. Add allow rules for your build and test commands.
3. Add an ask rule for `git push`.
4. Add deny rules for `.env`, `.env.*`, and `secrets/`.
5. Save the file.
6. Test: in a Claude Code session, ask Claude to read `.env`:
   ```
   > Read the file .env
   ```
   Expected: Claude says the action is denied.
7. Confirm: ask Claude to run the build command. Expected: it runs without asking.

**Done when:** A deny of `.env` is blocked. The build command runs without a permission prompt.

---

## 5. Expected results

| Exercise | Expected result |
|----------|----------------|
| 1 | `/status` shows backend and account. Claude answers the read-only question. |
| 2 | `npm run build` and `npm test` both pass. CLAUDE.md is under 200 lines with real commands and 3+ conventions. |
| 3 | `Read(./.env)` is denied. `Bash(npm run build)` runs without a prompt. |

---

## 6. Common errors and fixes

| Symptom | Cause | Fix |
|---------|-------|-----|
| Login fails (Claude plan) | SSO not configured | Confirm Module 1.5 is complete. Check IT setup. |
| Login fails (Bedrock) | Model access form not submitted | Submit the Anthropic use-case form in the Bedrock console. Wait for approval. |
| Login fails (Vertex) | Model Garden access not approved | Request Claude access in Model Garden. Wait 24–48 hours. |
| `/status` shows wrong backend | Environment variables from another session | Unset conflicting variables: `unset CLAUDE_CODE_USE_BEDROCK CLAUDE_CODE_USE_VERTEX` |
| `/init` creates wrong commands | Claude guesses based on file names | Edit CLAUDE.md manually after `/init`. Always run the commands to verify. |
| Deny rule does not block | Rule path does not match actual path | Check the path. Use `Read(./.env)` for a file in the project root. |
| Sandbox not available | Missing `bubblewrap` or `socat` on Linux | `sudo apt-get install bubblewrap socat` |
| Settings JSON error | Comments or trailing commas | Remove comments and trailing commas. Validate: `python3 -m json.tool .claude/settings.json` |

---

## 7. How to check "done when"

| Exercise | Check |
|----------|-------|
| 1 | `/status` shows the correct backend. Claude answers without errors. |
| 2 | Run `npm run build` and `npm test` from the terminal. Both pass. |
| 3 | Ask Claude to read `.env`. Confirm "denied". Ask Claude to run the build. Confirm it runs without a prompt. |

---

## 8. Questions attendees will ask + answers

**Q: What if my repo does not have npm? Can I use a different build tool?**
A: Yes. Replace `npm run build` with your actual build command. The permission rules use the same tool name: `Bash(your-command *)`.

**Q: Can I add allow rules for all bash commands?**
A: You can, but it removes protection. Start with specific allow rules for the commands you know are safe.

**Q: What is the difference between `deny` and `sandbox`?**
A: Deny rules block specific tools and paths. The sandbox limits what bash commands can do (file writes outside the project, network access). They work together.

**Q: Can I commit the settings file to the repo?**
A: Yes. `.claude/settings.json` is designed to be committed. `.claude/settings.local.json` is for machine-local overrides and must not be committed (it is auto-excluded from git).

**Q: Does CLAUDE.md need to be secret?**
A: No. It is a plain text file that tells Claude how to work with the project. It is designed to be committed to the repo.

**Q: Can IT change our deny rules without telling us?**
A: Yes. Managed settings override project settings. IT can add deny rules at any time. This is by design — it protects the whole organisation.

---

## 9. The regulated control, explained simply

**What the law wants:**
POPIA and NCA require that production credentials and personal data are protected.
A developer must not accidentally expose a database password, API key, or customer record.

**How the lab enforces it:**
- The deny rules in `.claude/settings.json` block reads of `.env`, `.env.*`, and `secrets/`.
- The managed settings block from Module 1.5 applies the same rules to all users.
- `disableBypassPermissionsMode: "disable"` means no one can skip permissions, even by accident.

**What to say:**
"The deny rules we just wrote mean that Claude can never read your secrets or production credentials, even if someone asks it to. This is a technical control, not just a policy. The managed settings from IT add a second layer that you cannot override."

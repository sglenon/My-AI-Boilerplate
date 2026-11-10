# Prep Timeline — Instructor Guide

## 10-day self-study plan before T1

Work through this plan before the first session.
Do not skip a day. Each day builds on the day before.
Do not teach a session until every "Check" in that module passes.

---

### Day 1–2: Intro + T1 (Install, login, /init, settings, permissions, sandbox)

**Goal:** You can do everything in T1 yourself, without looking at notes.

**Steps:**

1. Install Claude Code.
   ```bash
   curl -fsSL https://claude.ai/install.sh | bash
   ```
   Expected: installer prints a success message.

2. Check the version.
   ```bash
   claude --version
   claude doctor
   ```
   Expected: version number and a summary of your environment.

3. Log in.
   [BACKEND: Claude plan | Bedrock | Vertex]
   - **Claude plan:** run `claude` in a folder. A browser tab opens. Sign in with SSO.
   - **Bedrock:** set environment variables, then run `claude`. See `92-claude-code-facts.md` §2.
   - **Vertex:** set environment variables, then run `claude`. See `92-claude-code-facts.md` §2.

4. Run a read-only command.
   ```
   > What files are in this folder?
   ```
   Expected: Claude lists the files. No errors.

5. Run `/init` in the practice repo (see `02-practice-lab-setup.md`).
   Expected: Claude creates or updates `CLAUDE.md`.

6. Read the generated `CLAUDE.md`. Fix any wrong claim. Add real build/test commands.

7. Create `.claude/settings.json` with the permission baseline from `examples/settings.json`.

8. Prove a deny rule works: ask Claude to read `.env`.
   Expected: Claude says the action is denied.

9. Enable the sandbox: run `/sandbox` in the session, or add sandbox config to settings.
   Expected: `/status` shows sandbox enabled.

10. Run `claude doctor` again to confirm everything is green.

**Time needed:** about 3 hours across 2 days.

**Check: you can do it when:**
- `claude --version` shows the installed version.
- Login works with the chosen backend.
- `/init` completes without error.
- A deny rule blocks a read of `.env`.
- Sandbox shows as enabled in `/status`.

---

### Day 3–4: T2 — daily loop on the practice repo

**Goal:** You can run the plan → code → review loop on a small change.

**Steps:**

1. Open the practice repo.
2. Ask Claude to explain one module. Find one wrong claim. Correct it.
3. Pick the planted bug. Plan the fix: press Shift+Tab until "plan mode on", or type `/plan fix the bug`.
4. Let Claude implement the fix. Run the tests.
   ```bash
   npm test
   ```
   Expected: tests pass.
5. Review the diff. Reject or revise one suggestion.
6. Use `/rewind` to undo a change and try again.
7. Use `/clear` to start a fresh session.
8. Use `/usage` to see the cost so far.

**Time needed:** about 2 hours across 2 days.

**Check: you can do it when:**
- You can explain the plan → code → review loop without notes.
- Tests pass after the fix.
- You can undo a change with `/rewind`.

---

### Day 5–6: T3 — skill, review subagent, block-secrets hook, one MCP server, plugin skeleton

**Goal:** You can build a skill, a subagent, and a hook. You can explain what an MCP server does.

**Steps:**

1. Create a simple skill. Use `examples/skills/pipeline-triage/SKILL.md` as a model.
   Save it as `.claude/skills/my-skill/SKILL.md`.
   Test it: type `/my-skill` in a session.

2. Create a security-checklist review subagent.
   Save it as `.claude/agents/security-reviewer.md`.
   Test it: ask Claude to use the security-reviewer subagent.

3. Add the block-secrets hook.
   - Copy `examples/hooks/block-secrets.sh` to `.claude/hooks/block-secrets.sh`.
   - Make it executable:
     ```bash
     chmod +x .claude/hooks/block-secrets.sh
     ```
   - Add the hook config to `.claude/settings.json` (see `examples/hooks/settings-hooks.json`).
   - Test it: ask Claude to run a command that touches a secret path.
     Expected: Claude says the action is blocked.

4. Connect one approved MCP server (read-only, non-production).
   ```bash
   claude mcp add --transport http my-server https://mcp.example.com/mcp
   ```
   Test it: ask Claude to use the server. Confirm it cannot write to off-limits sources.

5. Validate the example plugin skeleton:
   ```bash
   claude plugin validate ./examples/betterhome-marketplace/plugins/betterhome-plugin
   ```
   Expected: validation passes.

**Time needed:** about 3 hours across 2 days.

**Check: you can do it when:**
- `/my-skill` runs without error.
- The hook blocks a command that touches a secret path.
- `claude plugin validate` passes on the plugin skeleton.

---

### Day 7–8: T4 — headless, GitHub Action, OTel, plugin eval, go-live checklist

This is the hardest part. Give it extra time.

**Goal:** You can run Claude Code without a keyboard. You can read usage data. You can run an eval.

**Steps:**

1. Run Claude headless locally first.
   ```bash
   claude -p "List the files in this folder." --allowedTools "Bash(ls *)"
   ```
   Expected: Claude prints the file list and exits.

2. Add the GitHub Actions workflow.
   Copy `examples/ci/claude-review.yml` to `.github/workflows/claude-review.yml`.
   Set the secret `ANTHROPIC_API_KEY` in the repo settings.
   Open a test PR. Watch the action run.
   Expected: the action completes and posts output on the PR.

3. Enable OTel with a console exporter.
   ```bash
   export CLAUDE_CODE_ENABLE_TELEMETRY=1
   export OTEL_METRICS_EXPORTER=console
   export OTEL_METRIC_EXPORT_INTERVAL=1000
   claude
   ```
   Expected: usage metrics print to the console every second.

4. Run a plugin eval.
   ```bash
   claude plugin eval .
   ```
   Expected: each case runs and shows pass or fail.

5. Complete the go-live checklist (`examples/go-live-checklist.md`).
   Mark every gate as met or blocked. Assign an owner for blocked gates.

**Time needed:** about 4 hours across 2 days.

**Check: you can do it when:**
- Headless `claude -p` runs and exits cleanly.
- The GitHub Action runs on a PR.
- OTel metrics appear in the console.
- `claude plugin eval .` runs without error.
- The go-live checklist is complete.

---

### Day 9: Dry-run each run sheet aloud

**Goal:** You can deliver each session without reading notes.

**Steps:**

1. For each session module, read the run sheet aloud as if attendees are in the room.
2. Run every command in the run sheet. Confirm the expected output is correct.
3. Time yourself. Each section must fit the minutes in the run sheet.
4. Note anything that is unclear or missing.

**Time needed:** about 3 hours.

---

### Day 10: Buffer and open questions

**Goal:** Resolve any open questions before T1.

**Steps:**

1. List any fact you could not confirm. Send questions to Tessa.
2. Run `claude update` to get the latest version.
3. Check the official docs for any changes since the fact sheet was written (2026-11-06).
4. Confirm the backend with the team. Update the `[BACKEND: ...]` sections.
5. Rest.

---

## Per-session prep timeline

Use this for each session, not just T1.

### 1 week before

- [ ] Re-read the module file.
- [ ] Run all commands in "Learn it yourself first". Confirm they work.
- [ ] Check for Claude Code updates: `claude update`.
- [ ] Check the official docs for changes.
- [ ] Confirm the room setup (screen, terminal, internet access).
- [ ] Send the pre-session checklist to attendees (from the module's "Prepare before the session" section).

### 1 day before

- [ ] Re-run the full lab yourself. Time it.
- [ ] Reset the practice repo to its starting state (see `02-practice-lab-setup.md`).
- [ ] Check that the planted bug is still there.
- [ ] Run `claude doctor` to confirm your environment is healthy.
- [ ] Prepare the terminal: open the right folder, clear history, increase font size.

### 1 hour before

- [ ] Open the terminal and the practice repo.
- [ ] Log in to Claude Code. Confirm `/status` shows the right backend.
- [ ] Run one test command to confirm everything works.
- [ ] Close all other applications. Only the terminal and this guide should be open.
- [ ] Have the module file open on a second screen or printed.

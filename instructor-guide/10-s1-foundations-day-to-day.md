# Session 1 — Foundations & Day-to-day — Instructor Run Sheet

**Total length: 2 hours | Part A: 60 min | Part B: 60 min**

Student files: `01-foundations.md`, `02-s1-setup.md`, `03-s1-knowledge-base.md`, `04-s1-make-an-app.md`, `05-s1-day-to-day.md`
Lab: `11-lab-S1.md`
Prompts: `../students-module/prompts.html`

---

## Part A — Foundations (60 min)

**What attendees leave with:** Claude Code installed and running in a repo; a CLAUDE.md with real commands; a knowledge base of a whole repo.

### Minute-by-minute run sheet

| Min | What to SAY | What to SHOW | Watch for |
|-----|-------------|--------------|-----------|
| 0–5 | "This is a 2-session course. Each session has two 1-hour parts. Today: Part A is foundations, Part B is day-to-day dev work. Open prompts.html on your phone — every prompt you need is there." | Show `../students-module/prompts.html` on projector. Point to Session 1, Part A. | Attendees without phones — pair them up. |
| 5–15 | "Claude Code is not a chat window. It runs in your terminal. It reads your project files, writes code, and runs commands. The first file it reads is CLAUDE.md — that is how it knows your build command and your team conventions." | Live: open a terminal. Run `claude --version`. Run `claude`. Show the prompt. Type `What files are in this folder?`. | No install yet — keep going, they install in the exercise. |
| 15–25 | "The .claude folder is where your team's config lives. Skills are instructions for one repeating task. You invoke a skill by typing /skill-name." Show the EOD-updates skill: `cat ../study-and-documentation/eod-updates/SKILL.md`. "Plan mode shows what Claude will do before it does it. Use it for risky changes." | Demo: Shift+Tab to cycle modes until you see plan mode. Then type `/plan Add a function that formats a date.` Show the plan appears. Press Escape — no files changed. | Shift+Tab may not work in some terminals — show the `/plan` command as an alternative. |
| 25–30 | "Now let me run /init and show what it creates." | Live: `cd practice-repo && claude`. Type `/init`. Read one line of the generated CLAUDE.md aloud. Run the build command to prove it works. | `/init` commands may be wrong — always run them to verify. |
| 30–50 | "Exercise 1 — your turn. Install Claude Code if you have not already. Navigate to your repo or the practice repo. Log in. Run /init. Fix one wrong claim. Add permission rules. Test the deny rule on .env." | Show `11-lab-S1.md` Exercise 1 on screen. Walk the room. | Login fails — see §Troubleshooting. Settings JSON with comments — JSON does not allow them, validate with `python3 -m json.tool`. Deny rule not matching path — check exact path. |
| 50–60 | "Exercise 2 — knowledge base. Ask Claude to map the whole repo. This is an onboarding habit — run it whenever you join a new codebase. It also feeds context to agents." | Show `11-lab-S1.md` Exercise 2. Demo: type `/system-overview` or the plain-prompt alternative. Show the output file. Find one wrong claim and correct it aloud. | Skill not installed — use the plain-prompt alternative. Large repos may take 2–3 min — that is normal. |

**Talk total: 30 min | Hands-on: 30 min**

### Facilitation tips for quiet devs

- Do not wait for volunteers. After 2 minutes of silence, say: "Show me your terminal. What did Claude say?"
- Pair people up. Two people per terminal is fine — one types, one watches.
- If nobody finished, ask: "What did Claude get wrong? Name one file." That gets them talking.
- Use the whiteboard: write "Claude said X / Actual: Y" as a template. Ask pairs to fill it in.

### Fallback if demo fails

- If `/init` fails: paste the CLAUDE.md.sample content manually and explain each section.
- If login fails: use an already-logged-in demo session. Attendees login independently during the exercise.
- If `/system-overview` skill is not installed: use the plain prompt from `prompts.html` prompt 1.A.2b.

---

## Part B — Day-to-day Dev (60 min)

**What attendees leave with:** A calculator demo in three flavours (plain / plan mode / orchestration); one code review finding acted on; a commit in `git log`.

### Minute-by-minute run sheet

| Min | What to SAY | What to SHOW | Watch for |
|-----|-------------|--------------|-----------|
| 0–5 | "Part B is about the work you do every day — reviewing code, triaging a failed pipeline, committing. We start with a demo that shows three ways to give Claude the same task." | Set up 3 terminals side by side: `calc-plain`, `calc-plan`, `calc-orchestrate`. Show layout on screen. | 3 terminals may require wide screen — use a tiling window manager or tmux. |
| 5–15 | "Terminal 1 — plain prompt. No structure. Claude decides everything." Type: `Design a calculator app for me.` Let it run. "Terminal 2 — same task but in plan mode. Claude shows you what it will build before it builds it." Start: `claude --permission-mode plan`. Type same prompt. Read the plan aloud: "Notice what it says about structure." "Terminal 3 — orchestration. Claude uses sub-agents in parallel." Type the orchestration prompt. | All 3 terminals visible. Run simultaneously or stagger by 30 s. | Terminal 3 may take longer — that is expected. Have a fallback: pre-generated output to paste if network is slow. |
| 15–20 | "Now in each repo: ask Claude how to improve it." | Switch to each repo. Type: `Explore the calculator repo you just created. How can we improve it?` | Let attendees compare — do not answer for them. |
| 20–25 | "Now the daily loop. Make a change, review it, commit it. These are the three moves you will use every day." | In practice repo: make a 1-line change. Type `/review`. Read one finding aloud. Fix it. Type: `Look at my staged changes and create an appropriate commit.` Show the commit in `git log`. | `/review` with no diff — make sure a change is staged first. |
| 25–55 | "Exercise 3 — calculator demo. Exercise 4 — review and commit on your own repo." | Show `11-lab-S1.md` Exercises 3 and 4. Walk the room. Help with the 3-terminal setup. | Attendees running all 3 sequentially instead of in parallel — that is fine, just slower. Pipeline-triage skill not installed — skip or install it now. |
| 55–60 | "Let us share. What was different between the plain prompt and plan mode? What did the review find?" | Whiteboard: 3 columns (Plain / Plan / Orchestrate). Fill in observations from the room. | If nobody talks: "Show me your plan-mode output. Read one line of the plan." |

**Talk total: 25 min | Hands-on: 30 min | Debrief: 5 min**

### Facilitation tips for quiet devs

- The 3-terminal setup is visually engaging — it usually gets people talking.
- Ask a closed question: "Did your plan-mode version include tests? Terminal 1?" Show of hands.
- If the room is still quiet after the demo: "Write down one sentence about each approach. You have 90 seconds." Then ask pairs to share what they wrote.

### Fallback if demo fails

- If orchestration hangs: cancel and show pre-generated output. "This is what it looks like when it works."
- If `/pipeline-triage` is not installed: skip it and do the commit/PR flow instead.
- If `/review` returns no findings: add a deliberate bad line to the code first (e.g., `var x = 1;` in a TypeScript file).

---

## Questions attendees will ask

**Q: Is plan mode a separate product?**
A: No. It is a permission mode built into Claude Code. Press Shift+Tab or start with `claude --permission-mode plan`.

**Q: Does orchestration cost more?**
A: Yes — multiple agents make multiple API calls. Use `/usage` to see the cost. For small apps the difference is small.

**Q: What if Claude generates code I do not understand?**
A: That is a risk. Never merge code you have not read. Use `/review` and ask Claude to explain any line you do not understand before approving.

**Q: Can I use plan mode for every task?**
A: Yes. For risky tasks (touching auth, database, production paths) always use plan mode. For trivial changes it is optional.

**Q: Can Claude approve its own PR?**
A: No. A named human must review and approve. Claude can open the PR, but a human clicks Approve.

---

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `claude: command not found` | Restart terminal. Run `source ~/.bashrc` or `source ~/.zshrc`. |
| Login fails — Claude plan | SSO not configured. Check IT setup. |
| Login fails — Bedrock | Model access form not submitted. Submit in AWS Bedrock console. |
| Wrong backend in `/status` | Unset conflicting env vars: `unset CLAUDE_CODE_USE_BEDROCK CLAUDE_CODE_USE_VERTEX` |
| `/init` creates wrong commands | Edit CLAUDE.md manually. Always run commands to verify. |
| Deny rule does not block | Path does not match. `Read(./.env)` matches only `.env` in project root. |
| Sandbox not available on Linux | `sudo apt-get install bubblewrap socat` |
| Shift+Tab does not change mode | Use `/plan` command instead. |
| `/my-skill` returns "unknown command" | SKILL.md not in `.claude/skills/skill-name/SKILL.md`. Folder name must match `name` in frontmatter. |

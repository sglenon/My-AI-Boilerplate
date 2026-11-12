# 11 — Lab: T1 — Set It Up Properly

Work through the three exercises below. Use your team's non-production repo (or the practice repo if your team repo is not ready).

---

## Exercise 1 — Log in and open the team repo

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

**Done when:** `/status` shows the correct backend and your account. Claude answers the read-only question without errors.

---

## Exercise 2 — Run /init and fix CLAUDE.md

1. In the Claude Code session, run:
   ```
   > /init
   ```
2. Read the generated `CLAUDE.md`.
3. Find one claim that is wrong. Fix it.
4. Add the real build command and test command for your repo.
5. Add at least 3 team conventions.
6. Run the commands to confirm they work:
   ```bash
   npm run build
   npm test
   ```

**Done when:** Both commands run and produce correct output. CLAUDE.md is under 200 lines and reflects the real commands and at least 3 conventions.

---

## Exercise 3 — Write permission rules

1. Open `.claude/settings.json` (or create it if it does not exist).
2. Add allow rules for your build and test commands.
3. Add an ask rule for `git push`.
4. Add deny rules for `.env`, `.env.*`, and `secrets/`.
5. Save the file.
6. Test the deny rule inside a Claude Code session:
   ```
   > Read the file .env
   ```
7. Test the allow rule — ask Claude to run the build command. Confirm it runs without a permission prompt.

**Done when:** A denied read of `.env` is blocked. The build command runs without a permission prompt.

---

## Check yourself

- `/status` shows the correct backend and your account.
- `npm run build` and `npm test` both pass.
- CLAUDE.md is under 200 lines and contains real commands and at least 3 conventions.
- Ask Claude to read `.env`. Confirm you see a "denied" message.
- Ask Claude to run the build. Confirm it runs without a prompt.

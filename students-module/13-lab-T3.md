# 13 — Lab: T3 — Fit It to Your Stack

Work through the three exercises below. Use the practice repo.

---

## Exercise 1 — Build a skill

Pick one repeated task your team does. Good options:
- Pipeline triage (use `examples/skills/pipeline-triage/SKILL.md` as a starting point)
- Ticket to runbook
- Code review checklist for your stack

1. Create the skill folder:
   ```bash
   mkdir -p practice-repo/.claude/skills/my-skill
   ```

2. Write the SKILL.md. Use this minimal structure:
   ```yaml
   ---
   name: my-skill
   description: One sentence about when Claude should use this skill.
   allowed-tools: Read, Glob, Grep
   user-invocable: true
   argument-hint: "[what to pass as argument]"
   ---

   ## Step 1 — [action]

   [Instructions for step 1]

   ## Step 2 — [action]

   [Instructions for step 2]

   ## Output

   [Exact format for the output]
   ```

3. Test the skill on a real input:
   ```bash
   cd practice-repo
   claude
   ```
   ```
   > /my-skill [a real example input from your team]
   ```

4. Check the output. If it is wrong, fix the SKILL.md and test again.

**Done when:** The skill produces correct output on a real input from your team.

---

## Exercise 2 — Add a security-checklist review subagent and a blocking hook

**Part A: Review subagent**

1. Create the agents folder:
   ```bash
   mkdir -p practice-repo/.claude/agents
   ```

2. Copy the example security reviewer:
   ```bash
   cp examples/subagents/security-reviewer.md practice-repo/.claude/agents/
   ```

3. Invoke the subagent on `src/auth.js`:
   ```
   > Use the security-reviewer subagent to review src/auth.js
   ```

4. Read the findings. Act on at least one.

**Part B: Blocking hook**

1. Copy the hook script:
   ```bash
   mkdir -p practice-repo/.claude/hooks
   cp examples/hooks/block-secrets.sh practice-repo/.claude/hooks/
   chmod +x practice-repo/.claude/hooks/block-secrets.sh
   ```

2. Add the hook config to `.claude/settings.json`. Use `examples/hooks/settings-hooks.json` as the source. Merge it with your existing settings.

3. Test the block:
   ```
   > Read the .env file
   ```
   Expected: Claude is blocked. The message shows the blocked path.

4. Also test:
   ```
   > Run cat secrets/id_rsa
   ```
   Expected: blocked.

**Done when:** The subagent returns findings on `src/auth.js`. You acted on at least one finding. The hook blocks the `.env` read and shows the blocked path message.

---

## Exercise 3 — Connect one approved MCP server and confirm its scope

The IT team has approved one MCP server for this lab. [CONFIRM: server URL from IT]

1. Add the server at local scope (not committed):
   ```bash
   claude mcp add --transport http approved-server <URL-from-IT> --scope local
   ```

2. List all servers:
   ```bash
   claude mcp list
   ```

3. In a session, check what tools the server provides:
   ```
   > /mcp
   ```

4. Try a tool that reads data from the server. Confirm it works.

5. Try a tool that writes to an off-limits data source (the IT team has configured one to be blocked). Confirm it is refused.

6. Write a one-line scope note:
   ```
   Server: approved-server
   Can do: [list of read tools]
   Cannot do: [write tools blocked or not available]
   ```

**Done when:** You have a scope note showing what the server can and cannot do. The write-block is confirmed.

---

## Check yourself

- Exercise 1: SKILL.md has frontmatter with `name`, `description`, and `allowed-tools`. `/my-skill` produces correct output on a real input.
- Exercise 2: the security-reviewer subagent returns at least one finding. The hook blocks `.env`. You show the block message.
- Exercise 3: your scope note names the server, lists what it can do, and lists at least one thing it cannot do.

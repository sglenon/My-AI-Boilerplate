# 02 — S1 Setup: Install, Log In, and Configure

**Session 1, Part A — Exercise 1 content**

Lab exercises are in `11-lab-S1.md` (Exercise 1).

---

## Install Claude Code

### How

1. Open a terminal.
2. Run the installer:
   ```bash
   curl -fsSL https://claude.ai/install.sh | bash
   ```
   On Windows PowerShell:
   ```powershell
   irm https://claude.ai/install.ps1 | iex
   ```
   With npm (Node.js 22+ required; no sudo):
   ```bash
   npm install -g @anthropic-ai/claude-code
   ```
3. Restart the terminal after install. Or reload your shell:
   ```bash
   source ~/.bashrc   # Linux
   source ~/.zshrc    # macOS
   ```
4. Verify:
   ```bash
   claude --version
   claude doctor
   ```

### Expected output

`claude --version` prints a version number.
`claude doctor` shows all items green or OK.

---

## Log in

### How — Claude plan (Anthropic SSO)

[BACKEND: Claude plan]

1. Navigate to your project folder.
2. Run:
   ```bash
   claude
   ```
3. A browser tab opens. Choose **Continue with SSO**. Sign in with your company account.
4. After login the browser closes and Claude Code starts in the terminal.
5. Verify:
   ```bash
   claude auth status
   ```

### How — Amazon Bedrock

[BACKEND: Bedrock]

```bash
export CLAUDE_CODE_USE_BEDROCK=1
export AWS_REGION=us-east-1
export AWS_PROFILE=your-profile-name
aws sso login --profile=your-profile-name
claude
```

[CONFIRM: model IDs and AWS region for your environment]

### How — Google Vertex AI

[BACKEND: Vertex]

```bash
gcloud config set project YOUR-PROJECT-ID
gcloud auth application-default login
export CLAUDE_CODE_USE_VERTEX=1
export CLOUD_ML_REGION=global
export ANTHROPIC_VERTEX_PROJECT_ID=YOUR-PROJECT-ID
claude
```

### Expected output

`claude auth status` shows your logged-in account without errors.
Inside a session, `/status` shows the backend name and setting sources.

---

## Run /init and create CLAUDE.md

### What it does

`/init` reads your project and creates a starter `CLAUDE.md`.
It adds the build and test commands it finds and some guessed conventions.

If a `CLAUDE.md` already exists, `/init` suggests changes but does not overwrite it.

### How

1. Open Claude Code in your project:
   ```bash
   cd /path/to/your-repo
   claude
   ```
2. Run `/init`:
   ```
   > /init
   ```
3. Read the generated `CLAUDE.md`.
4. Fix any wrong command.
5. Add the real build and test commands.
6. Add at least 3 team conventions.
7. Run the commands to confirm they work:
   ```bash
   [CONFIRM: your build command]
   [CONFIRM: your test command]
   ```

### Expected output

Both build and test commands pass.
CLAUDE.md is under 200 lines and shows the real commands and conventions.

---

## Permission rules (allow, ask, deny)

### What they are

Permission rules go in `.claude/settings.json`.
Claude checks rules before it performs any action.

Evaluation order: **deny → ask → allow**. First match wins. Deny cannot be overridden.

| Rule | Meaning |
|------|---------|
| `Bash(npm run lint)` | Allow that exact command without asking |
| `Bash(git push *)` | Ask before any `git push` |
| `Read(./.env)` | Deny reading `.env` |
| `Read(./secrets/**)` | Deny reading anything under `secrets/` |
| `Edit(//srv/prod/**)` | Deny editing any absolute path under `/srv/prod/` |

Starter baseline:

```json
{
  "permissions": {
    "allow": [
      "Bash(npm run lint)",
      "Bash(npm run test *)",
      "Bash(npm run build)"
    ],
    "ask": [
      "Bash(git push *)"
    ],
    "deny": [
      "Read(./.env)",
      "Read(./.env.*)",
      "Read(./secrets/**)"
    ]
  }
}
```

[CONFIRM: adjust allow rules for your actual build/test commands]

### How to test

Inside a Claude Code session:
```
> Read the file .env
```
Expected: Claude says the action is denied.

```
> Run the build command
```
Expected: runs without a permission prompt.

---

## First read-only question

After login, always start with a read-only question to confirm Claude understands the project.

```
> What files are in this folder?
```

```
> Explain what [main module] does. Do not edit any files.
```

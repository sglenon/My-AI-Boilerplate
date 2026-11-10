# 01 — Foundations

---

## What Claude Code is

Claude Code is a command-line AI assistant.
You run it in a terminal.
You type a task in plain English.
Claude reads your project files, writes code, runs commands, and reports results.

**Claude Code is not:**
- A chat window in a browser.
- A plugin inside your code editor (though it can work alongside editors).
- An automated system that runs without you.

You are always in control.
Claude proposes changes.
You review and approve before anything is committed.

**One rule that applies in all sessions:**
Never paste customer data into a Claude Code prompt.
This includes names, ID numbers, policy numbers, loan amounts, or any personal information.
Use dummy data or describe the problem without real values.
This is a POPIA requirement. See `06-regulated-controls.md`.

---

## Terminal basics

The terminal is a window where you type commands and press Enter.
Claude Code runs in the terminal.

Open a terminal:
- macOS: press Cmd+Space, type `Terminal`, press Enter.
- Linux: press Ctrl+Alt+T or search for Terminal.
- Windows: open Windows Terminal or PowerShell. Use WSL2 for full Claude Code support.

Navigate to a folder:
```bash
cd /path/to/your-repo
```

List files:
```bash
ls
```

Go up one folder:
```bash
cd ..
```

Print the current folder:
```bash
pwd
```

---

## Install Claude Code

### What it is

Claude Code installs as a command-line tool named `claude`.

### Why it matters at BetterHome

Every developer must have Claude Code installed on their machine before the first session.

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
   With Homebrew (macOS, no auto-update):
   ```bash
   brew install --cask claude-code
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
   ```
5. Run the health check:
   ```bash
   claude doctor
   ```

### Expected output

`claude --version` prints a version number.
`claude doctor` prints a summary. All items are green or OK.

### Check yourself

You are done when `claude --version` prints a version number and `claude doctor` shows no errors.

---

## Log in

### What it is

Logging in links Claude Code to the BetterHome billing account.
Claude Code supports three backends (AI providers). You use whichever BetterHome has approved.

### Why it matters at BetterHome

You must use only the approved backend.
Using a personal account or the wrong backend is not permitted.

### How — Claude plan (Anthropic SSO)

[BACKEND: Claude plan]

1. Navigate to your project folder in the terminal.
2. Run:
   ```bash
   claude
   ```
3. A browser tab opens. Choose **Continue with SSO**.
4. Sign in with your company account.
5. After login the browser closes and Claude Code starts in the terminal.
6. Verify:
   ```bash
   claude auth status
   ```

### How — Amazon Bedrock

[BACKEND: Bedrock]

1. Set the required environment variables. Model IDs are examples — check the current model list.
   ```bash
   export CLAUDE_CODE_USE_BEDROCK=1
   export AWS_REGION=us-east-1
   export AWS_PROFILE=your-profile-name
   export ANTHROPIC_DEFAULT_OPUS_MODEL='us.anthropic.claude-opus-4-8'
   export ANTHROPIC_DEFAULT_SONNET_MODEL='us.anthropic.claude-sonnet-4-6'
   export ANTHROPIC_DEFAULT_HAIKU_MODEL='us.anthropic.claude-haiku-4-5-20251001-v1:0'
   ```
2. Log in with the AWS SSO profile:
   ```bash
   aws sso login --profile=your-profile-name
   ```
3. Run:
   ```bash
   claude
   ```
4. Verify:
   ```bash
   claude auth status
   ```

Differences on Bedrock: no `/logout` command inside a session; web search is not available; without model pins the `opus` alias uses the newest Opus model, which costs more.

### How — Google Vertex AI

[BACKEND: Vertex]

The official name for this service is Google Cloud Agent Platform (formerly Vertex AI).

1. Set the required environment variables:
   ```bash
   gcloud config set project YOUR-PROJECT-ID
   gcloud services enable aiplatform.googleapis.com
   gcloud auth application-default login
   export CLAUDE_CODE_USE_VERTEX=1
   export CLOUD_ML_REGION=global
   export ANTHROPIC_VERTEX_PROJECT_ID=YOUR-PROJECT-ID
   ```
2. Run:
   ```bash
   claude
   ```
3. Verify:
   ```bash
   claude auth status
   ```
   Or inside a session:
   ```
   > /status
   ```
   Expected: shows `API provider: Google Vertex AI`.

Differences on Vertex: no `/logout` command inside a session; tool search is on by default for newer models (set `ENABLE_TOOL_SEARCH=false` to disable).

### Expected output

`claude auth status` shows your logged-in account without errors.

### Check yourself

You are done when `claude auth status` shows your account name.

---

## Ask a read-only question

### What it is

After login, you type a question in Claude Code.
Claude reads files in the current folder and responds.

### Why it matters at BetterHome

Always start a session with a read-only question.
Confirm Claude understands the project before you ask it to change anything.

### How

1. Open Claude Code in the project folder:
   ```bash
   cd betterhome-practice
   claude
   ```
2. Ask a read-only question:
   ```
   > What files are in this folder?
   ```
3. Ask Claude to explain a file:
   ```
   > Explain what src/calculator.js does.
   ```

### Expected output

Claude prints a list of files or an explanation. No errors appear.

### Check yourself

You are done when Claude answers a question about a file without errors.

---

## What Claude does not do

- Claude does not store your code between sessions. Each session starts fresh.
- Claude does not make decisions for you. You review every suggestion.
- Claude does not replace developers. It helps developers work faster.
- Claude can be wrong about what a function does. Always verify its claims by reading the actual file.

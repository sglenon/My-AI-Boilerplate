# T4 — Scale it safely — Instructor Guide

## 0. At a glance

| Item | Detail |
|------|--------|
| Who | BetterHome IT and development team |
| Length | 90 minutes |
| What the team leaves with | CI job + cost/usage visibility + completed go-live checklist |
| The one regulated control | Agent go-live gates and per-team usage audit. Nothing goes into real work until the gates pass. |
| Backend-dependent parts | GitHub Actions auth (API key vs Bedrock OIDC vs Vertex OIDC); cost source for OTel. See Section 1.4. |

---

## 1. Learn it yourself first

Work through each concept below before the session. Allow 90–120 minutes total.

This section teaches headless mode from zero. Read each step carefully. Run the commands. Do not skip ahead.

---

### 1.1 What headless mode is

**What it is.**
Normal Claude Code is interactive — you type, Claude responds. Headless mode is different. You run one command. Claude does the work. Claude prints the result. The command exits. No chat window. No keyboard.

This is how you run Claude in a CI pipeline or in a script.

**The command.**

```bash
claude -p "Your task here"
```

`-p` means "print" — non-interactive. You can also write `--print`.

**Why BetterHome cares.**
CI runs on every pull request. You want Claude to review every PR automatically, not only when a developer remembers to ask. Headless mode makes that possible.

---

### 1.2 Step 1 — Run your first headless command

Do this on the practice repo. This command only reads files. It does not change anything.

```bash
cd practice-repo
claude -p "Summarize the purpose of this project in two sentences." \
  --allowedTools "Read,Grep,Glob"
```

Expected output (example):

```
This project is a home-loan application processing service. It handles loan applications, credit checks, and document storage for BetterHome.
```

The command prints the result and exits. The exit code is 0 on success.

Flags used:
- `-p` — headless mode
- `--allowedTools "Read,Grep,Glob"` — Claude can only read files. It cannot run Bash or edit files.

**Time needed:** 5 minutes.

**Check: you can do it when** the command prints a result and exits. No interactive window opens.

---

### 1.3 Step 2 — Read the JSON output and the cost

Add `--output-format json` to get structured output. Use `jq` to read it.

```bash
claude -p "Summarize the purpose of this project in two sentences." \
  --allowedTools "Read,Grep,Glob" \
  --output-format json | jq -r '.result'
```

Expected: same summary text, but now it comes from the JSON `result` field.

To read the cost:

```bash
claude -p "Summarize the purpose of this project in two sentences." \
  --allowedTools "Read,Grep,Glob" \
  --output-format json | jq -r '.total_cost_usd'
```

Expected output example:

```
0.0021
```

Verified JSON fields: `result`, `session_id`, `total_cost_usd`.
UNVERIFIED: other fields like `is_error`, `num_turns`, `usage` — confirm in docs before using.

**Time needed:** 10 minutes.

**Check: you can do it when** you can extract `.result` and `.total_cost_usd` from the JSON output.

---

### 1.4 Step 3 — Pipe a git diff to Claude

You can pipe text into `claude -p`. This is how the CI review workflow works — it sends the PR diff to Claude.

```bash
git diff main | claude -p "Review this diff for security issues and POPIA violations. List findings with file and line number." \
  --allowedTools "Read,Grep,Glob"
```

Expected: Claude reads the diff from stdin and returns a list of findings.

If the diff is empty:

```bash
git diff main | wc -c
```

Expected: a number greater than 0. If 0, make a small change first.

**Time needed:** 10 minutes.

**Check: you can do it when** you pipe a real diff and get a list of findings back.

---

### 1.5 Step 4 — Add safety flags

For automated use (not attended by a human), add these flags:

| Flag | What it does |
|------|-------------|
| `--max-turns 5` | Claude stops after 5 turns. Prevents infinite loops. |
| `--max-budget-usd 0.10` | Claude stops if the estimated cost exceeds $0.10. |
| `--permission-mode plan` | Claude describes actions but does not execute them. |
| `--bare` | Skips hooks, skills, plugins, MCP, memory, and CLAUDE.md. Use in CI. Needs `ANTHROPIC_API_KEY` or `apiKeyHelper`. |

Example with safety flags:

```bash
git diff main | claude -p "Review this diff for security issues." \
  --allowedTools "Read,Grep,Glob" \
  --max-turns 5 \
  --max-budget-usd 0.10 \
  --output-format json | jq -r '.result'
```

**Time needed:** 5 minutes.

**Check: you can do it when** you add `--max-turns 5` and confirm the command still works.

---

### 1.6 Step 5 — Run the same thing in GitHub Actions

You have now run Claude headless locally. The next step is to run it automatically on every PR.

[BACKEND: Claude plan | Bedrock | Vertex]

**Option A — Quick setup (Claude plan or any backend with the GitHub App).**

```bash
# In your project folder with git + gh configured
claude /install-github-app
```

This installs the Claude GitHub App, stores your secret, and opens a PR with a workflow file. Requirements: `gh auth login`, GitHub.com repo, admin access.

**Option B — Manual setup.**

1. Install the Claude GitHub App at `github.com/apps/claude`.
2. Add the secret to the repo:
   - **Claude plan:** secret name `ANTHROPIC_API_KEY`, value = your API key.
   - **Bedrock:** secret name `AWS_ROLE_TO_ASSUME`, value = IAM role ARN. No API key needed.
   - **Vertex:** secrets `GCP_WORKLOAD_IDENTITY_PROVIDER` and `GCP_SERVICE_ACCOUNT`. No API key needed.
3. Create `.github/workflows/claude-review.yml` — see `examples/ci/claude-review.yml`.

**The verified review workflow (Claude plan):**

```yaml
name: Code Review
on:
  pull_request:
    types: [opened, synchronize, ready_for_review, reopened]
jobs:
  review:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      pull-requests: read
      issues: read
      id-token: write
    steps:
      - uses: actions/checkout@v6
        with:
          fetch-depth: 1
      - uses: anthropics/claude-code-action@v1
        with:
          anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}
          plugin_marketplaces: "https://github.com/anthropics/claude-plugins-official.git"
          plugins: "code-review@claude-plugins-official"
          prompt: "/code-review:code-review --comment ${{ github.repository }}/pull/${{ github.event.pull_request.number }}"
          claude_args: '--allowedTools "mcp__github_inline_comment__create_inline_comment"'
```

**Bedrock OIDC alternative** (replace the `anthropic_api_key` step):

```yaml
    steps:
      - name: Configure AWS Credentials (OIDC)
        uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ secrets.AWS_ROLE_TO_ASSUME }}
          aws-region: us-west-2
      - uses: anthropics/claude-code-action@v1
        with:
          github_token: ${{ github.token }}
          use_bedrock: "true"
          claude_args: '--model us.anthropic.claude-sonnet-4-6'
```

**Vertex OIDC alternative:**

```yaml
    steps:
      - uses: google-github-actions/auth@v2
        with:
          workload_identity_provider: ${{ secrets.GCP_WORKLOAD_IDENTITY_PROVIDER }}
          service_account: ${{ secrets.GCP_SERVICE_ACCOUNT }}
      - uses: anthropics/claude-code-action@v1
        with:
          use_vertex: "true"
          claude_args: '--model claude-sonnet-5'
        env:
          ANTHROPIC_VERTEX_PROJECT_ID: ${{ vars.GCP_PROJECT_ID }}
          CLOUD_ML_REGION: global
```

**Public repo warning.** On public repos, anyone who writes the trigger phrase (`@claude`) in a comment starts the workflow. Credential steps run before a write-access check. Add a permission check at the start of the job to prevent this. Ask IT before enabling on public repos.

**Other CI providers.** The same `claude -p` command works in any CI system. Replace the GitHub Actions step with a shell step that runs:

```bash
git diff origin/main | claude -p "Review this diff." \
  --allowedTools "Read,Grep,Glob" \
  --output-format json | jq -r '.result'
```

**Time needed:** 20 minutes.

**Check: you can do it when** you open a real PR and see the CI review job run and post output.

---

### 1.7 OTel — usage and cost visibility

**What it is.**
OpenTelemetry (OTel) is a standard way to collect usage and cost data. Claude Code sends metrics — session count, tokens used, cost in USD — to a collector. You use those metrics to find the biggest cost driver and to report per-team usage.

**Why BetterHome cares.**
BetterHome pays for every session. IT needs to know which team spends the most. Per-team usage audit is the go-live gate.

**Step 1 — Start local with the console exporter.**

This writes metrics to your terminal. No collector needed. Good for first testing.

```bash
export CLAUDE_CODE_ENABLE_TELEMETRY=1
export OTEL_METRICS_EXPORTER=console
export OTEL_METRIC_EXPORT_INTERVAL=1000
claude
```

Expected: after Claude runs, your terminal shows metric lines. Example:

```
Metric: claude_code.cost.usage
  Value: 0.004200 USD
  Attributes: model=claude-sonnet-4-6, team.id=platform
```

**Step 2 — Tag metrics by team.**

Add `OTEL_RESOURCE_ATTRIBUTES` to tag every metric with the team name. No spaces. Comma-separated.

```bash
export OTEL_RESOURCE_ATTRIBUTES="department=engineering,team.id=platform,cost_center=eng-123"
```

**Step 3 — Send to an OTLP collector.**

When you have a collector (Grafana, Datadog, OpenTelemetry Collector):

```bash
export CLAUDE_CODE_ENABLE_TELEMETRY=1
export OTEL_METRICS_EXPORTER=otlp
export OTEL_LOGS_EXPORTER=otlp
export OTEL_EXPORTER_OTLP_PROTOCOL=grpc
export OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4317
export OTEL_EXPORTER_OTLP_HEADERS="Authorization=Bearer your-token"
export OTEL_RESOURCE_ATTRIBUTES="team.id=platform"
claude
```

**Key metrics to watch.**

| Metric | What it tells you |
|--------|------------------|
| `claude_code.cost.usage` | USD spent per session. Biggest cost driver = model with highest `claude_code.token.usage` |
| `claude_code.token.usage` | Tokens by type: input, output, cacheRead, cacheCreation. High input tokens = long context. |
| `claude_code.session.count` | Number of sessions per team. |
| `claude_code.lines_of_code.count` | Lines added/removed. Useful for productivity measure. |

Attributes on cost/token metrics: `model`, `query_source`, `skill.name`, `plugin.name`, `mcp_server.name`.

**Important:** Telemetry vars are ignored in project/local settings files. Set them in the shell, in user settings, or in managed settings. Do not put them in `.claude/settings.json`.

**Team/Enterprise analytics dashboard.**

[BACKEND: Claude plan | Bedrock | Vertex]

- **Claude plan:** `https://claude.ai/analytics/claude-code` (Owners and Admins only). Shows usage, leaderboard, CSV export. Contribution metrics need the GitHub app and a toggle at `https://claude.ai/admin-settings/claude-code`.
- **Console customers:** `https://platform.claude.com/claude-code`
- **Bedrock/Vertex:** use OTel metrics. No Anthropic-hosted dashboard. Set up your own in Grafana or similar.

**In session:**

```
/usage
```

Shows current session cost.

**Time needed:** 15 minutes.

**Check: you can do it when** you see `claude_code.cost.usage` in the console exporter output and can explain which team attribute to look for.

---

### 1.8 Evals — testing your skill

**What it is.**
An eval is a test of a skill or agent with known input and expected output. You write cases. Claude runs them 3 times each. You get a pass/fail score and a comparison against the baseline (Claude without the plugin). You need Claude Code v2.1.269 or later.

**Check your version:**

```bash
claude --version
```

Expected: a version number like `2.1.280`. If below `2.1.269`, update:

```bash
claude update
```

**Eval structure.**

```
evals/
└── pipeline-triage-case/
    ├── prompt.md
    └── graders/
        ├── criteria.md
        └── skill-fired.md
```

**prompt.md** — the input Claude receives. Use frontmatter to set limits.

```markdown
---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

A pipeline failed on branch feature/auth-fix. The run ID is 12345.
Triage the failure and produce the triage report.
```

**graders/criteria.md** — an LLM grader that checks the output quality.

```markdown
---
type: llm
---

PASS if the response includes: Run ID, Branch, Job, Step, Class, Error, Fix, Evidence — all fields populated.
FAIL if any field is missing, if the Fix says "investigate" instead of a concrete action, or if a secret value appears in the report.
```

**graders/skill-fired.md** — checks that the skill was actually used.

```markdown
---
type: tool_used
tool: Skill
input_match: '"skill"\s*:\s*"(?:[\w-]+:)?pipeline-triage"'
---
```

**Run the eval.**

```bash
# From the plugin folder
claude plugin validate ./betterhome-plugin
claude plugin eval init
claude plugin eval .
```

Expected output example:

```
Case: pipeline-triage-case
  Run 1: PASS
  Run 2: PASS
  Run 3: PASS
Score: 1.0 (baseline: 0.33)
Delta vs baseline: +0.67
```

A delta greater than 0 means the plugin helps. A delta of 0 or below means the plugin makes no difference.

```bash
# JSON output for CI
claude plugin eval . --json
```

UNVERIFIED: subagent grader (`tool: Agent` likely), CI YAML for plugin eval — confirm in docs.

**Time needed:** 20 minutes.

**Check: you can do it when** you run `claude plugin eval .` and see a score and a delta.

---

### 1.9 Go-live gates

**What they are.**
Before a Claude workflow goes into real use, five gates must pass. These are the go-live gates.

| Gate | What to check |
|------|--------------|
| Owner | A named person owns the workflow and is accountable for its output |
| Real outputs reviewed | The team has reviewed real (not test) outputs for accuracy |
| Checks built | Automated checks (hook, review subagent, eval) are running |
| Shadow test | The workflow ran on real work in parallel with the existing process, without replacing it |
| Gradual rollout | The workflow starts with one team or one use case; not all at once |

Plus POPIA-specific:

| Gate | What to check |
|------|--------------|
| POPIA data check | No PII enters Claude's context unless that is the explicit purpose and IT has approved it |
| Usage visibility | Per-team usage is visible to IT (OTel or dashboard) |

**Time needed:** 10 minutes (reading and filling the checklist).

**Check: you can do it when** every gate is marked Met or Blocked with an owner and evidence.

---

## 2. Prepare before the session

- [ ] The practice repo has a live PR you can demonstrate CI on. Or use a test branch.
- [ ] GitHub Actions is enabled on the practice repo. The secret is set.
- [ ] You have done every self-practice step above. You know what output to expect.
- [ ] `claude --version` is 2.1.269 or later on the demo machine.
- [ ] Projector and screen share ready.
- [ ] Know the OTel backend the team uses (console for demo; OTLP for production).
- [ ] IT has confirmed per-team resource attributes to use.
- [ ] The go-live checklist (`examples/go-live-checklist.md`) is printed or shared with participants.
- [ ] Know which backend is in use (Claude plan / Bedrock / Vertex). Know the correct auth method.

---

## 3. Run sheet

| Time | What to SAY | What to SHOW | Watch for |
|------|-------------|--------------|-----------|
| 0–10 | "Last week you built a team plugin. Today you run it in CI and prove it works." | T3 artifacts (plugin, hook block log, skill output). | Participants who did not finish the plugin — they can use the example plugin. |
| 10–30 | "Headless mode: one command, prints result, exits. No chat. This is what CI runs. Add JSON output, pipe a diff, add safety flags, then put it in GitHub Actions. OTel gives you usage numbers. Evals test your skill automatically. Go-live gates are your governance control." | (1) Live headless: `claude -p "Summarize this project." --allowedTools "Read,Grep,Glob"`. Show output. (2) JSON: `--output-format json \| jq -r '.result'`; show `.total_cost_usd`. (3) Pipe diff: `git diff main \| claude -p "Review for security issues." --allowedTools "Read,Grep,Glob"`. (4) Safety flags: `--max-turns 5 --max-budget-usd 0.10`. (5) Actions: show `examples/ci/claude-review.yml`, explain permissions, name Bedrock/Vertex alternatives. (6) OTel: `export CLAUDE_CODE_ENABLE_TELEMETRY=1; export OTEL_METRICS_EXPORTER=console; claude`; show metric output; name key metrics: cost.usage, token.usage, session.count. (7) Evals: `cd instructor-guide/examples/betterhome-marketplace/plugins/betterhome-plugin && claude plugin eval .`; show score and delta. (8) Go-live: show `go-live-checklist.md`; read each gate. | jq not installed — `apt-get install jq` or `brew install jq`. Empty diff — make a small change first. No metric output — wait 60 s (default interval). Version below 2.1.269 — run `claude update`. Questions about public repos — give the warning. --bare skips hooks/plugins; needs an API key. |
| 30–75 | "Now you do it. Work through Exercise 1, then 2, then 3." | Lab instructions on screen (Section 4). | Participants stuck on GitHub Actions auth — help them choose the right secret type for the backend. |
| 75–90 | "Show and tell: show your CI run link and your usage number. Then walk through the go-live checklist together. Any gate Blocked?" | Projector for each team's screen. Go through go-live-checklist.md gate by gate with the group. | Blocked gates — these are real issues to resolve before go-live. Do not mark them Met. |

---

## 4. Lab — as attendees see it

### Exercise 1 — Add a headless Claude Code review step to the PR pipeline

**Part A: Run headless locally first**

1. Go to the practice repo:
   ```bash
   cd practice-repo
   ```

2. Run a headless review of the current diff:
   ```bash
   git diff main | claude -p "Review this diff for security issues and POPIA violations. List each finding with file and line number." \
     --allowedTools "Read,Grep,Glob" \
     --max-turns 5 \
     --output-format json | jq -r '.result'
   ```

   Expected: a list of findings. If no findings, Claude says so.

3. Note the cost:
   ```bash
   git diff main | claude -p "Review this diff for security issues." \
     --allowedTools "Read,Grep,Glob" \
     --output-format json | jq '{result: .result, cost: .total_cost_usd}'
   ```

**Part B: Add to GitHub Actions**

1. Create the workflow file:
   ```bash
   mkdir -p .github/workflows
   cp instructor-guide/examples/ci/claude-review.yml .github/workflows/
   ```

2. Edit the file. Set the correct auth method for your backend:
   - **Claude plan:** `anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}`
   - **Bedrock:** use the OIDC block from the comments in the file.
   - **Vertex:** use the Vertex OIDC block from the comments in the file.

3. Add the secret to the GitHub repo (ask IT for the value):
   - Go to repo → Settings → Secrets and variables → Actions → New repository secret.

4. Create a test branch and open a PR:
   ```bash
   git checkout -b test/ci-review
   echo "# test" >> README.md
   git add README.md
   git commit -m "test: trigger CI review"
   git push origin test/ci-review
   gh pr create --title "Test CI review" --body "Testing headless Claude review in CI"
   ```

5. Watch the Actions tab. The review job should run and post output.

**Done when:** The CI review job runs on the test PR and posts output (or exits with result in logs).

---

### Exercise 2 — Enable usage export and run an eval

**Part A: Enable OTel usage export**

1. Set the console exporter in your shell:
   ```bash
   export CLAUDE_CODE_ENABLE_TELEMETRY=1
   export OTEL_METRICS_EXPORTER=console
   export OTEL_METRIC_EXPORT_INTERVAL=5000
   export OTEL_RESOURCE_ATTRIBUTES="team.id=your-team-name"
   ```

   Replace `your-team-name` with your team's name.

2. Run a short Claude session:
   ```bash
   cd practice-repo
   claude -p "Summarize this project." --allowedTools "Read"
   ```

3. Look for the metric output in the terminal. Find the cost figure:
   ```
   claude_code.cost.usage: X.XXXX USD
   ```

4. Write down the cost figure and the team.id attribute. This is your usage snapshot.

**Part B: Run an eval**

1. Check your Claude Code version:
   ```bash
   claude --version
   ```

   Must be 2.1.269 or later. If not: `claude update`.

2. Go to the plugin folder:
   ```bash
   cd instructor-guide/examples/betterhome-marketplace/plugins/betterhome-plugin
   ```

3. Validate the plugin:
   ```bash
   claude plugin validate .
   ```

4. Initialise the eval suite (first time only):
   ```bash
   claude plugin eval init
   ```

5. Run the evals:
   ```bash
   claude plugin eval .
   ```

   Expected output: score per case, and delta vs baseline.

6. Record the results:
   ```
   Case: pipeline-triage-case
   Score: X.X
   Delta vs baseline: +X.X
   ```

**Done when:** You have a usage figure with your team.id attribute AND an eval score with a delta.

---

### Exercise 3 — Complete the go-live checklist

Open `instructor-guide/examples/go-live-checklist.md`. Fill in every row for one workflow your team uses.

For each gate:
- Write what you checked as evidence.
- Name the owner (a real person's role, not "the team").
- Mark it Met or Blocked.

If a gate is Blocked, write what is needed to unblock it. Do not mark it Met until it is actually met.

When done, give the checklist to the instructor. This is your governance deliverable.

**Done when:** Every gate is marked Met or Blocked with an owner and evidence. No gate is left blank.

---

## 5. Expected results

| Exercise | Expected output |
|----------|----------------|
| 1 | CI workflow file + a live run link showing the review job ran |
| 2 | Usage snapshot (cost figure + team.id) + eval result (score + delta) |
| 3 | Completed go-live checklist — every gate has an owner, evidence, and Met/Blocked status |

---

## 6. Common errors and fixes

| Symptom | Cause | Fix |
|---------|-------|-----|
| `claude -p` opens an interactive window | Running without `-p` flag | Add `-p` before the prompt text |
| `jq: command not found` | jq not installed | `sudo apt-get install jq` (Linux) or `brew install jq` (macOS) |
| JSON output is empty | Claude ran but produced no result | Check exit code: `echo $?`. Non-zero = error. Run without `--output-format json` first. |
| CI job fails with authentication error | Secret not set or wrong name | Confirm secret name in repo settings matches the workflow YAML |
| CI job runs but posts no comment | Wrong permissions block | Add `pull-requests: write` and `issues: write` for the @claude workflow |
| `claude plugin eval` command not found | Claude Code too old | Run `claude update`; must be 2.1.269+ |
| Eval score is 0.0 | Skill not loaded or grader too strict | Run `claude plugin validate .` first; then read the grader — PASS condition may be too narrow |
| OTel metrics not appearing | Export interval not reached | Wait 60 seconds (default interval = 60000 ms). Or set `OTEL_METRIC_EXPORT_INTERVAL=5000`. |
| Telemetry vars not working from settings.json | Telemetry vars are ignored in project/local settings | Set them in the shell or in user settings (`~/.claude/settings.json`) |
| `--bare` flag not working | Needs ANTHROPIC_API_KEY | Set `export ANTHROPIC_API_KEY=your-key` before running with `--bare` |

---

## 7. How to check "done when"

| Exercise | Check |
|----------|-------|
| 1 | Open the GitHub Actions tab on the test PR. The review job must show green (or at least a completed run with output). Share the run URL. |
| 2 | (a) Read the usage snapshot — it must include a cost figure and the team.id attribute. (b) Read the eval output — it must include a score and a delta. If delta is negative, ask the participant what they will change in the skill. |
| 3 | Read every row of the checklist. No blank rows. Each Met gate needs evidence. Each Blocked gate needs a clear statement of what is needed. The Owner column must have a named role. |

---

## 8. Questions attendees will ask

**Q: What is the difference between headless mode and the daily loop?**
A: The daily loop is interactive — you chat with Claude. Headless mode is automated — a script or CI pipeline runs Claude without a human. The commands are the same (`claude -p`); there is no keyboard.

**Q: Why use --allowedTools in CI?**
A: In CI you do not want Claude to edit files or run arbitrary commands. `--allowedTools "Read,Grep,Glob"` means Claude can only read. This is safer and faster.

**Q: What is --bare?**
A: It skips hooks, skills, plugins, MCP, memory, and CLAUDE.md. Use it in simple CI tasks where you want a clean, predictable run. It needs an API key (`ANTHROPIC_API_KEY`), not an OAuth token.

**Q: Who sets the OTel team attribute?**
A: IT sets it in managed settings or tells each team which value to use. The value must be consistent — if one team uses `team.id=platform` and another uses `team.name=platform`, the dashboard groups them separately.

**Q: What if the eval score is below 1.0?**
A: Read the failing cases. Find out which grader failed. Fix the skill to handle the failing input. Run the eval again. A score of 1.0 means the skill passes all cases every time.

**Q: Can we skip the shadow test gate?**
A: No. The shadow test is there to catch mistakes before they affect real work. Run the workflow in parallel with the existing process for at least one week. Review the outputs. Only then mark the gate Met.

**Q: What counts as a "usage audit" for the go-live gate?**
A: IT must be able to see per-team usage in OTel or the dashboard. The audit means: once a month, IT reviews cost by team.id. If a team's cost spikes, IT investigates. The gate is Met when the OTel resource attribute is set and the dashboard shows the team's usage.

**Q: Does gradual rollout mean only one person uses it?**
A: Gradual rollout means one team or one use case first — not the whole organisation at once. If the first team finds problems, you fix them before the next team starts. The minimum is: start with one workflow, review results, then expand.

---

## 9. The regulated control, explained simply

**Control: Agent go-live gates and per-team usage audit. Nothing goes into real work until the gates pass.**

**What the law wants.**
FSCA and NCA require that automated systems that affect regulated processes — credit decisions, loan calculations, insurance — are tested and controlled before use. The person responsible for the outcome must be named. If the system makes a wrong decision, regulators want to know who approved it and what testing was done.

**How the lab enforces it.**

The go-live checklist is the enforcement mechanism. It has seven gates. Every gate must be Met before the workflow goes into real use.

The key gates for regulators:

1. **Owner** — a named person is accountable. Not "the team" — a specific role or person.
2. **Real outputs reviewed** — the team looked at actual outputs, not just test outputs. This is where you catch accuracy problems.
3. **Shadow test** — the workflow ran in parallel without replacing the existing process. This is the safety net before full rollout.
4. **POPIA data check** — no personal information enters Claude's context unless IT has approved that specific use.
5. **Usage visibility** — IT can see what each team spends and investigate cost spikes.

**What to say if asked.**
"The law does not say you cannot use AI. It says the system must be tested, the owner must be accountable, and the data must be protected. The go-live checklist proves that. The shadow test proves it works. The usage audit proves it is monitored. Without those gates, you cannot use Claude on regulated work — not because we say so, but because the law requires it."

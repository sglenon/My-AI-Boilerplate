# 14 — Lab: T4 — Scale It Safely

Work through the three exercises below.

---

## Exercise 1 — Add a headless Claude Code review step to the PR pipeline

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
   cp examples/ci/claude-review.yml .github/workflows/
   ```

2. Edit the file. Set the correct auth method for your backend:
   - **Claude plan:** `anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}`
   - **Bedrock:** uncomment the OIDC block in the file.
   - **Vertex:** uncomment the Vertex OIDC block in the file.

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

**Done when:** The CI review job runs on the test PR and posts output or exits with result in logs.

---

## Exercise 2 — Enable usage export and run an eval

**Part A: Enable OTel usage export**

1. Set the console exporter in your shell:
   ```bash
   export CLAUDE_CODE_ENABLE_TELEMETRY=1
   export OTEL_METRICS_EXPORTER=console
   export OTEL_METRIC_EXPORT_INTERVAL=5000
   export OTEL_RESOURCE_ATTRIBUTES="team.id=your-team-name"
   ```
   Replace `your-team-name` with your team's name. [CONFIRM: team attribute value from IT]

2. Run a short Claude session:
   ```bash
   cd practice-repo
   claude -p "Summarize this project." --allowedTools "Read"
   ```

3. Look for the metric output in the terminal. Find the cost figure:
   ```
   claude_code.cost.usage: X.XXXX USD
   ```

4. Write down the cost figure and the `team.id` attribute value. This is your usage snapshot.

**Part B: Run an eval**

1. Check your Claude Code version:
   ```bash
   claude --version
   ```
   Must be 2.1.269 or later. If not:
   ```bash
   claude update
   ```

2. Go to the plugin folder:
   ```bash
   cd examples/betterhome-marketplace/plugins/betterhome-plugin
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

**Done when:** You have a usage figure with your `team.id` attribute AND an eval score with a delta.

---

## Exercise 3 — Complete the go-live checklist

Open `examples/go-live-checklist.md`. Fill in every row for one workflow your team uses.

For each gate:
- Write what you checked as evidence.
- Name the owner by role (not "the team").
- Mark it Met or Blocked.

If a gate is Blocked, write what is needed to unblock it. Do not mark it Met until it is actually met.

**Done when:** Every gate is marked Met or Blocked with an owner and evidence. No gate is left blank.

---

## Check yourself

- Exercise 1: open the GitHub Actions tab on the test PR. The review job shows a completed run with output. Share the run URL.
- Exercise 2: your usage snapshot includes a cost figure and the `team.id` attribute. Your eval output includes a score and a delta.
- Exercise 3: every row of the checklist is filled in. No blank rows. Each Met gate has specific evidence. Each Blocked gate has a clear statement of what is needed.

---
name: pipeline-triage
description: Triage a failed CI/CD pipeline run. Gather logs with read-only commands, classify the failure type, and propose a minimal fix. Use after a pipeline fails and you need a fast root-cause summary and next action.
when_to_use: Use when the user mentions a pipeline failure, a failed CI run, a broken build, or asks why a PR check failed.
allowed-tools: Bash, Read, Glob, Grep
user-invocable: true
argument-hint: "[run-id or PR number — optional]"
---

## Step 1 — Identify the failed run

If `$ARGUMENTS` contains a run ID or PR number, use it. Otherwise, discover the
most recent failed run on the current branch:

```bash
gh run list --branch "$(git branch --show-current)" --status failure --limit 5
```

Select the most recent failed run. Note the run ID.

## Step 2 — Gather failed-job logs

Fetch only the failing jobs. Do not fetch passing jobs.

```bash
gh run view <run-id> --log-failed
```

If `--log-failed` is unavailable, list jobs and fetch only the failed ones:

```bash
gh run view <run-id>
gh run view <run-id> --job <job-id> --log
```

Read the output. Do not print the full log — extract only the first unique error
message, the failing step name, and the last 20 lines of the failed step output.

## Step 3 — Classify the failure

Assign exactly one failure class from the list below. Use the error message and
context to decide. If two classes apply, pick the one that is the direct cause.

| Class | Signals |
|-------|---------|
| `code` | Test assertion failed; compile/build error; import error; type error |
| `test` | Test infrastructure error (fixture missing, DB not seeded, port conflict) |
| `flaky` | Test passes locally; timeout; race condition; network call in test |
| `infra` | Runner OOM; disk full; image pull failure; runner offline |
| `config` | Missing env var; wrong secret name; misconfigured workflow step |
| `secrets` | Secret missing or expired; auth failure to external service |

For `secrets` class: report only the secret name or SSM parameter name — never
print the secret value. Example: `STRIPE_API_KEY missing or expired`.

## Step 4 — Propose minimal fix

State one concrete action that addresses the root cause. The fix must be specific
to the failure class:

- `code` — name the file and function; describe the fix in one sentence
- `test` — name the missing fixture or setup step
- `flaky` — name the test and suggest retry, mock, or isolation strategy
- `infra` — name the resource constraint and suggest a runner config change
- `config` — name the missing variable and where to set it (workflow file or env)
- `secrets` — name the secret and confirm with the team owner before rotating

## Step 5 — Produce triage report

Output the report in this exact format:

```
Run:      <run-id>
Branch:   <branch-name>
Job:      <job-name>
Step:     <step-name>

Class:    <failure-class>

Error:    <first unique error message, one line>

Fix:      <one-sentence concrete action>

Evidence: <file:line or log line that proves the classification>
```

## Verify

Output is correct when:
- Exactly one failure class is assigned.
- The Fix is a concrete action (not "investigate" or "check further").
- No secret values appear anywhere in the report — only secret names.
- The Evidence line cites a specific log line or file location.

# 06 — Regulated Controls

This file explains the one regulatory control taught in each session.
Each control is enforced in the lab — not just stated as a policy.

---

## T1 — Deny by default for production credentials and POPIA-sensitive paths

### What the law wants

POPIA (Protection of Personal Information Act) requires that personal data is protected from accidental access.
NCA (National Credit Act) requires that production systems — loan calculations, credit decisions — cannot be accessed carelessly.

A developer must not accidentally expose a database password, API key, or customer record.

### How it is enforced

**Deny rules in `.claude/settings.json`** block Claude from reading `.env`, `.env.*`, and `secrets/`.

```json
{
  "permissions": {
    "deny": [
      "Read(./.env)",
      "Read(./.env.*)",
      "Read(./secrets/**)",
      "Read(//srv/prod/**)",
      "Edit(//srv/prod/**)"
    ]
  }
}
```

**Managed settings (IT-deployed)** apply the same rules to all users on all machines.
The managed settings also include:
```json
{
  "permissions": {
    "disableBypassPermissionsMode": "disable"
  }
}
```
This means no one can skip permissions, even by accident.

**What you do in T1:**
1. Add deny rules to `.claude/settings.json` for your team's repo.
2. Test: ask Claude to read `.env`. Confirm it is blocked.
3. Confirm the managed settings are active with `/status`.

---

## T2 — A named person approves every merge. No auto-merge.

### What the law wants

NCA (National Credit Act) and FSCA (Financial Sector Conduct Authority) require that changes to regulated systems — loan calculations, credit decisions, insurance logic — are made and approved by accountable people.

If a system makes a wrong decision because of a code change, regulators want to know who approved that change.

### How it is enforced

**Claude opens PRs. A human approves them.**

Claude can run `gh pr create` and show the PR link.
A named person reviews the diff and clicks Approve in GitHub.
GitHub branch protection rules block auto-merge.

**What you do in T2:**
1. Use Claude to open a PR for your fix.
2. Review the diff yourself before approving.
3. Act on at least one finding from `/review` before the PR is submitted.

**GitHub branch protection (IT task):**
In the real repo, enable `Require a pull request before merging` and `Require approvals: 1`.
Disable `Allow auto-merge`.
This enforces the control in code, not just in policy.

---

## T3 — POPIA and secrets rules are enforced in code, not only in policy

### What the law wants

POPIA requires that personal information is processed safely.
FSCA requires that financial systems protect client data.
A policy that says "do not log PII" is not enough — the system must enforce it technically.

### How it is enforced

**Two enforcement points:**

**1. The blocking hook.**
When Claude tries to read `.env`, `secrets/`, or any path matching the production pattern, the hook exits with code 2 and blocks the action.
Claude cannot bypass this — the hook runs at the OS level before Claude sees the file.
See `examples/hooks/block-secrets.sh`.

**2. The security-reviewer subagent.**
When Claude makes a code change, the subagent checks the diff for:
- PII in log statements (POPIA requirement)
- Secrets, tokens, or passwords in source files
- Missing input validation
- Missing authorisation checks
- Production paths or connection strings in code

It reports findings before the PR is submitted.
See `examples/subagents/security-reviewer.md`.

**What you do in T3:**
1. Install the blocking hook and confirm it blocks `.env` reads.
2. Run the security-reviewer subagent on `src/auth.js`. Read its findings. Act on at least one.
3. Write a scope note for the connected MCP server.

---

## T4 — Agent go-live gates and per-team usage audit. Nothing goes into real use until the gates pass.

### What the law wants

FSCA and NCA require that automated systems affecting regulated processes — credit decisions, loan calculations, insurance — are tested and controlled before use.
The person responsible for the outcome must be named.
If the system makes a wrong decision, regulators want to know who approved it and what testing was done.

### How it is enforced

**The go-live checklist.** It has 7 gates. Every gate must be Met before the workflow goes into real use.

The key gates for regulators:

1. **Owner** — a named person is accountable. Not "the team" — a specific role.
2. **Real outputs reviewed** — the team looked at actual outputs, not just test outputs. This is where accuracy problems are caught.
3. **Shadow test** — the workflow ran in parallel without replacing the existing process. This is the safety net before full rollout.
4. **POPIA data check** — no personal information enters Claude's context unless IT has approved that specific use in writing.
5. **Usage visibility** — IT can see what each team spends and investigate cost spikes.

**What you do in T4:**
1. Run an eval on the team plugin. Record the score and delta.
2. Enable OTel telemetry with the `team.id` attribute. Confirm IT can see the usage figure.
3. Fill in the go-live checklist for one workflow. Mark every gate Met or Blocked with an owner and evidence.

**The go-live checklist is a governance document.** Submit it to IT for sign-off before full rollout.

---
name: ticket-runbook
description: Convert an IT support ticket into a step-by-step runbook draft.
  Use when you receive a support ticket, incident report, or ops request and
  need a structured runbook with commands, rollback, and verification steps.
---

## Step 1 — Extract ticket facts

Read the ticket text from `$ARGUMENTS` or the file path provided. Do not ask
the user for information that is not in the ticket. Extract:

- **Symptom:** What the user or system reported as wrong. Quote verbatim.
- **Environment:** Service name, region, host, version, or deployment target —
  whatever is stated in the ticket. If not stated, mark as `unknown`.
- **Impact:** Scope of the problem (number of users, services affected, error
  rate). If not stated, mark as `unknown`.
- **Ticket ID:** Copy the ID exactly as it appears in the ticket.

Do not invent facts. If a field is absent from the ticket, write `unknown` and
note that it must be confirmed before the runbook is executed.

## Step 2 — Draft runbook steps

Write numbered steps. Each step must:

1. Start with an action verb (`Check`, `Run`, `Verify`, `Restart`, `Update`).
2. Include the exact command or UI action needed, with parameter placeholders
   in `<angle-brackets>` for values that must be supplied by the operator.
3. End with a one-line verification: what the operator should see to confirm the
   step succeeded.

Do not include `sudo` unless the ticket explicitly states elevated access is
needed. Do not include secret values — use parameter names only
(`<DB_PASSWORD>`, `<API_KEY>`). Do not include PII from the ticket.

If a step requires information not in the ticket (a specific host name, a
secret, an internal URL), mark it with a `[CONFIRM: <what is needed>]` tag and
continue drafting.

## Step 3 — Write rollback steps

Provide rollback instructions for the most destructive step in the runbook
(the step most likely to cause additional impact if it fails). Format:

```
Rollback (if Step N fails):
1. <action>
2. <action>
Verify rollback: <what success looks like>
```

If no destructive step exists, write: `Rollback: no destructive steps in this
runbook.`

## Step 4 — Write escalation path

State who to contact if the runbook does not resolve the issue. Use role names,
not personal names. If the ticket does not name an escalation path, write:
`Escalation: not specified in ticket — confirm with team lead before executing.`

## Step 5 — Write verification step

State what the operator should verify after all steps complete to confirm the
incident is resolved. This must be a specific, observable outcome — not
"monitor for errors" but "confirm error rate drops below 1% over 5 minutes in
the monitoring dashboard for service <service-name>".

## Step 6 — Produce runbook

Output the runbook in this format:

```
# Runbook: <Ticket ID> — <one-line summary>

Symptom:    <verbatim symptom from ticket>
Environment: <service / host / region or "unknown">
Impact:     <scope or "unknown">

## Steps

1. <Action verb> ...
   Verify: <what success looks like>

2. <Action verb> ...
   Verify: <what success looks like>

[CONFIRM: <tag for missing info, if any>]

## Rollback

<rollback steps or "no destructive steps">

## Escalation

<role and channel or "not specified in ticket">

## Final Verification

<specific observable outcome confirming resolution>
```

## Verify

Output is correct when:
- All `unknown` and `[CONFIRM]` markers are present for absent information.
- No secret values appear in the runbook — only parameter placeholders.
- No PII from the ticket appears in the runbook.
- Each step has a Verify line.
- The Final Verification step is specific and observable.

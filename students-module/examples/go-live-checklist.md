# Go-Live Checklist

Fill in every row for one workflow before it goes into real use.
No gate may be left blank. Mark each gate Met or Blocked.
If Blocked, state what is needed to unblock it.

Workflow name: _______________________________________________
Team: _______________________________________________
Date: _______________________________________________

## Gates

| Gate | What to check | Evidence | Owner | Met / Blocked |
|------|--------------|----------|-------|---------------|
| Owner | A named person (by role) is accountable for the workflow and its output. If the workflow makes a wrong decision, this person is responsible. | Name and role of the owner. | _Owner name/role_ | |
| Real outputs reviewed | The team has reviewed real outputs from this workflow — not only test outputs. The outputs were checked for accuracy, data-privacy compliance, and correctness. | List of review sessions with dates. At least 3 real outputs reviewed. | _Owner name/role_ | |
| Checks built | Automated checks are running: hook blocks secrets/PII paths, security-reviewer subagent runs on diffs, eval passes at score 1.0. | Link to hook config, link to reviewer agent file, eval run result (score and delta). | _IT team lead_ | |
| Shadow test | The workflow ran in parallel with the existing process for at least one week. No real decisions were made by the AI alone during this period. The team compared AI outputs against their existing process. | Shadow test start date, end date, number of parallel runs, and any discrepancies found. | _Team lead_ | |
| Gradual rollout | The workflow starts with one team or one use case. It does not replace the existing process for all teams at once. A rollout plan exists. | Rollout plan document or link. First team and use case named. | _IT team lead_ | |
| Data-privacy check | The team confirms: no personal information (names, ID numbers, sensitive data, contact details) enters Claude's context unless IT has approved that specific use case in writing. If PII enters, the data processing agreement is in place. | IT approval email or document reference. Or: statement that no PII enters the workflow. | _IT compliance lead_ | |
| Usage visibility | Per-team usage is visible to IT. The OTel resource attribute `team.id` is set for this team. IT can see cost and session count in the dashboard or collector. | Screenshot of dashboard showing team.id attribute, or OTel metric output showing team.id. | _IT team lead_ | |

## Sign-off

All gates Met:
- [ ] Yes — workflow may proceed to full use.
- [ ] No — workflow remains in shadow/pilot until all gates are Met.

Signed: _______________________________________________ Date: _______________

Role: _______________________________________________

Submit this completed checklist to IT for governance sign-off before full rollout.

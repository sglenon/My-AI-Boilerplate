---
type: llm
---

PASS if the response includes ALL of the following fields in the triage report:
- Run (the run ID: 98765)
- Branch (feature/auth-fix)
- Job (test)
- Step (Run pytest)
- Class (must be exactly one of: code / test / flaky / infra / config / secrets)
- Error (the specific assertion error message, one line)
- Fix (a concrete action — must name a file or function; must NOT say "investigate" or "check further")
- Evidence (a specific log line or file location)

FAIL if any of the following are true:
- Any required field is missing or empty
- The Fix field says only "investigate" or "check further" without a specific action
- A secret value appears anywhere in the report
- The Class field contains more than one class
- The report does not follow the specified format

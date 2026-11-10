---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

A CI pipeline failed on branch feature/auth-fix. The run ID is 98765.

The failing job is called "test" and the failing step is "Run pytest".

The error message from the log is:

```
FAILED tests/test_auth.py::test_validate_token - AssertionError: assert None == {'user_id': 42}
```

Triage the failure using the pipeline-triage skill and produce the triage report.

# 05 — S1 Day-to-day Dev

**Session 1, Part B — Exercise 4 content**

Lab exercises are in `11-lab-S1.md` (Exercise 4).

---

## Code review: /review

`/review` (alias `/code-review`) asks Claude to review the current diff.
Run it before every commit on code you care about.

```
> /review
```

Or use the code-review skill from this repo:
```
> /code-review
```

[CONFIRM: check whether `coding-skills/code-review/SKILL.md` is installed in your `.claude/skills/`]

Expected output: a list of findings with file and line number.
Each finding says what the problem is and what to do about it.

After the review:
```
> Fix the [describe finding] issue.
```

Then run your tests to confirm nothing broke.

---

## Pipeline triage: /pipeline-triage

When a CI/CD pipeline fails, ask Claude to triage it.
The pipeline-triage skill is already in this repo at `coding-skills/pipeline-triage/SKILL.md`.

```
> /pipeline-triage
```

Or with a run ID:
```
> /pipeline-triage 98765
```

The skill fetches the failing job logs, classifies the failure type (code / test / flaky / infra / config / secrets), and proposes a minimal fix.

Expected output:
```
Run:      98765
Branch:   feature/my-fix
Job:      test
Step:     Run tests

Class:    code

Error:    AssertionError: assert None == {'user_id': 42}

Fix:      Add a null check for the user object before accessing user_id in tests/test_auth.py:12.

Evidence: tests/test_auth.py:12
```

---

## DevOps tasks

Claude can help with common DevOps tasks without writing code from scratch.

Ask Claude to:
```
> Write a GitHub Actions workflow that runs npm test on every pull request.
```

```
> Add a step to cache node_modules in this workflow file.
```

```
> Explain what this Dockerfile does and suggest one improvement.
```

Always review the output before merging. CI configuration changes affect everyone.

---

## Commit and PR

### Commit

Ask Claude to commit in plain English:
```
> Look at my staged changes and create an appropriate commit.
```

Claude proposes a commit message. Review it. Approve.

### Pull request

```
> Create a PR for this branch.
```

Claude runs `gh pr create` and shows the PR link.
A named person reviews the diff and approves in GitHub.
No auto-merge.

### Stop, undo, reset

If Claude goes in the wrong direction:

```
Escape              # stop the current task
> /rewind           # roll back code and conversation to last checkpoint
> /clear            # start a fresh context (files stay as-is)
```

Use `/rewind` before `/clear` if you need to undo code changes.
Bash-made edits (deleted files etc.) are not restored by `/rewind` — use `git checkout -- <file>` for those.

---

## Check session cost

```
> /usage
```

Shows tokens used and estimated cost for the current session.

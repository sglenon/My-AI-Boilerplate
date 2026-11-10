<project-context>
  <purpose>
    [1–2 sentence description of what this project does and who uses it.]
  </purpose>
  <stack>
    Language: [e.g. Python 3.11]
    Framework: [e.g. FastAPI 0.110]
    Key deps: [e.g. SQLAlchemy, Pydantic v2, pytest]
  </stack>
  <build>
    Install: [e.g. pip install -e .[dev]]
    Test:    [e.g. pytest -q]
    Lint:    [e.g. ruff check . && mypy src/]
  </build>
  <conventions>
    - [Convention 1] — found in: [file:line]
    - [Convention 2] — found in: [file:line]
    - [Convention 3] — found in: [file:line]
  </conventions>
  <do-not>
    - Hardcode secrets, API keys, tokens, or connection strings
    - Run database migrations without explicit human approval
    - Modify auth/authz logic without human review
    - Introduce new dependencies without approval
    - Paste customer data, PII, or production database contents into prompts
  </do-not>
</project-context>

---

# Global Coding Rules

[Paste global-coding-rules content here from:
 configurations/global-coding-rules/SKILL.md

 The global-coding-rules skill generates this block automatically.
 To regenerate, invoke the create-agents-md skill on this repository.]

---

<!-- Template notes (delete before use)

Purpose of each block:

  <project-context>
    Contains facts the agent cannot infer from code alone. The
    create-agents-md skill (study-and-documentation/create-agents-md/SKILL.md)
    discovers and fills this automatically; always verify commands run before
    committing.

  <purpose>
    2-sentence max. Anchors every session. Without this, the agent has no idea
    what the project does.

  <stack> and <build>
    Exact commands, not descriptions. If the command is wrong the agent will
    fabricate output. Run each command in a fresh terminal and confirm it passes
    before committing AGENTS.md.

  <conventions>
    Project-specific rules that differ from defaults. Source-cite each one
    (file:line) so they can be verified. At least 3 for LO3.

  <do-not>
    Hard stops. The agent reads these as absolute constraints, not suggestions.

Global Coding Rules section:
    The global coding rules template lives at:
    configurations/global-coding-rules/SKILL.md
    It includes simplicity-first, surgical-changes, change-tracking, testing
    policy, linting, and observability rules. The create-agents-md skill merges
    it automatically.

-->

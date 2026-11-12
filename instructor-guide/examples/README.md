# Examples

One example file per row. See the session column to know when you use each file.

Settings JSON files cannot hold comments. Source notes are in this README.

## Setup files

| File | Description | Session |
|------|-------------|---------|
| `settings.json` | Project allow/ask/deny permission baseline. Source: facts §4. | S1 Part A |
| `managed-settings.json` | Managed settings with MCP restrictions. Source: facts §3 + §11. Note: use `serverUrl`, not `serverName`, as a security control. | S1 Part A |
| `CLAUDE.md.sample` | Starter CLAUDE.md for the practice repo. Source: facts §6. Under 200 lines. | S1 Part A |

## Day-to-day and systems files

| File | Description | Session |
|------|-------------|---------|
| `hooks/block-secrets.sh` | Pre-tool hook that blocks reads/commands touching secret or production paths. Source: facts §10. | S2 Part B |
| `hooks/settings-hooks.json` | Hook configuration block to add to `.claude/settings.json`. Source: facts §10. | S2 Part B |
| `subagents/security-reviewer.md` | Security-checklist review subagent definition. Source: facts §9. | S2 Part B |
| `skills/pipeline-triage/SKILL.md` | Pipeline triage skill. Source: `coding-skills/pipeline-triage/SKILL.md`. | S1 Part B |
| `team-marketplace/` | Marketplace + plugin skeleton. Contains: `.claude-plugin/marketplace.json`, `plugins/team-plugin/` (skills, subagent, hook, plugin.json, evals). Source: facts §12. | S2 Part B |
| `ci/claude-review.yml` | GitHub Actions workflow for automated PR review. Source: facts §14. | S2 Part B |
| `ci/headless-review.sh` | Shell wrapper for headless `claude -p` review. Source: facts §13. | S2 Part B |
| `otel/otel-env.sample` | Sample environment variables for OpenTelemetry export. Source: facts §15. | Appendix |
| `go-live-checklist.md` | Go-live gates checklist for governance sign-off. | Appendix |

## Notes on JSON files

`settings.json` and `managed-settings.json` are strict JSON.
They cannot contain comments or trailing commas.
Validate with:

```bash
python3 -m json.tool examples/settings.json
python3 -m json.tool examples/managed-settings.json
```

## Note on plugin hook script path

`team-marketplace/plugins/team-plugin/hooks/hooks.json` uses `${CLAUDE_PROJECT_DIR}/.claude/hooks/block-secrets.sh`.
`${CLAUDE_PROJECT_DIR}` is documented. A plugin-relative path variable is UNVERIFIED — confirm in docs before shipping the script inside the plugin folder. For now, place `block-secrets.sh` in the project's `.claude/hooks/` folder.

## Marketplace layout (facts §12)

```
team-marketplace/
├── .claude-plugin/
│   └── marketplace.json        # source: ./plugins/team-plugin
└── plugins/
    └── team-plugin/
        ├── .claude-plugin/plugin.json
        ├── agents/security-reviewer.md
        ├── evals/pipeline-triage-case/
        │   ├── prompt.md
        │   └── graders/
        ├── hooks/hooks.json
        └── skills/pipeline-triage/SKILL.md
```

Run evals from the plugin root:
```bash
cd instructor-guide/examples/team-marketplace/plugins/team-plugin
claude plugin eval .
```

Prompt reference for students: `../students-module/prompts.html`

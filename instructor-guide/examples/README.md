# Examples

One example file per row. See the session column to know when you use each file.

Settings JSON files cannot hold comments. Source notes for JSON files are in this README.

## PART A examples (this worker)

| File | Description | Session |
|------|-------------|---------|
| `settings.json` | Project allow/ask/deny permission baseline. Source: facts §4. | T1 |
| `managed-settings.json` | Managed settings with MCP restrictions. Source: facts §3 + §11 (`allowedMcpServers`, `deniedMcpServers`, `allowManagedMcpServersOnly`). Note: use `serverUrl`, not `serverName`, as a security control. | Module 1.5 + T1 |
| `CLAUDE.md.sample` | Starter CLAUDE.md for the practice repo. Source: facts §6. Under 200 lines. | T1 |

## PART B examples (other worker)

| File | Description | Session |
|------|-------------|---------|
| `hooks/block-secrets.sh` | Pre-tool hook that blocks reads/commands touching secret or production paths. Source: facts §10. | T3 |
| `hooks/settings-hooks.json` | Hook configuration block to add to `.claude/settings.json`. Source: facts §10. | T3 |
| `subagents/security-reviewer.md` | Security-checklist review subagent definition. Source: facts §9. | T3 |
| `skills/pipeline-triage/SKILL.md` | Pipeline triage skill. Source: `coding-skills/pipeline-triage/SKILL.md`. | T3 |
| `betterhome-marketplace/` | Marketplace + plugin skeleton. Contains: `.claude-plugin/marketplace.json`, `plugins/betterhome-plugin/` (skills, subagent, hook, plugin.json, evals). Source: facts §12. | T3, T4 |
| `ci/claude-review.yml` | GitHub Actions workflow for automated PR review. Source: facts §14. | T4 |
| `ci/headless-review.sh` | Shell wrapper for headless `claude -p` review. Source: facts §13. | T4 |
| `otel/otel-env.sample` | Sample environment variables for OpenTelemetry export. Source: facts §15. | T4 |
| `go-live-checklist.md` | Go-live gates checklist for governance sign-off. | T4 |

## Notes on JSON files

`settings.json` and `managed-settings.json` are strict JSON.
They cannot contain comments or trailing commas.
If you get a parse error, check for those two issues first.
Validate with:

```bash
python3 -m json.tool examples/settings.json
python3 -m json.tool examples/managed-settings.json
```

## Note on plugin hook script path

`betterhome-marketplace/plugins/betterhome-plugin/hooks/hooks.json` uses `${CLAUDE_PROJECT_DIR}/.claude/hooks/block-secrets.sh`.
`${CLAUDE_PROJECT_DIR}` is documented. A plugin-relative path variable is UNVERIFIED — confirm in docs before shipping the script inside the plugin folder. For now, place `block-secrets.sh` in the project's `.claude/hooks/` folder.

## Marketplace layout (facts §12)

```
betterhome-marketplace/
├── .claude-plugin/
│   └── marketplace.json        # source: ./plugins/betterhome-plugin
└── plugins/
    └── betterhome-plugin/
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
cd instructor-guide/examples/betterhome-marketplace/plugins/betterhome-plugin
claude plugin eval .
```

# Examples — What Each File Is and Which File Uses It

One example file per row.

Settings JSON files are strict JSON. They cannot contain comments or trailing commas.
Validate with:

```bash
python3 -m json.tool examples/settings.json
python3 -m json.tool examples/managed-settings.json
```

## Files

| File | Purpose | Used in |
|------|---------|---------|
| `settings.json` | Project allow/ask/deny permission baseline | `02-s1-setup.md` |
| `managed-settings.json` | Managed settings with MCP restrictions. IT deploys for all users. | `02-s1-setup.md` |
| `CLAUDE.md.sample` | Starter CLAUDE.md for the practice repo | `02-s1-setup.md` |
| `hooks/block-secrets.sh` | Pre-tool hook that blocks reads and commands touching secret or production paths | `07-s2-mcps-connectors.md` |
| `hooks/settings-hooks.json` | Hook configuration block to merge into `.claude/settings.json` | `07-s2-mcps-connectors.md` |
| `subagents/security-reviewer.md` | Security-checklist review subagent definition | `08-s2-agents.md` |
| `skills/pipeline-triage/SKILL.md` | Pipeline triage skill | `05-s1-day-to-day.md` |
| `team-marketplace/` | Marketplace and plugin skeleton. Contains: `.claude-plugin/marketplace.json`, `plugins/team-plugin/` (skills, subagent, hook, plugin.json, evals) | `07-s2-mcps-connectors.md`, `08-s2-agents.md` |
| `ci/claude-review.yml` | GitHub Actions workflow for automated PR review | `08-s2-agents.md` |
| `ci/headless-review.sh` | Shell wrapper for headless `claude -p` review | `08-s2-agents.md` |
| `otel/otel-env.sample` | Sample environment variables for OpenTelemetry export | `appendix/05b-T4-otel-evals-golive.md` |
| `go-live-checklist.md` | Go-live gates checklist for governance sign-off | `appendix/05b-T4-otel-evals-golive.md` |

## Note on plugin hook script path

`team-marketplace/plugins/team-plugin/hooks/hooks.json` uses `${CLAUDE_PROJECT_DIR}/.claude/hooks/block-secrets.sh`.
`${CLAUDE_PROJECT_DIR}` is documented. A plugin-relative path variable is UNVERIFIED — confirm in docs before shipping the script inside the plugin folder. For now, place `block-secrets.sh` in the project's `.claude/hooks/` folder.

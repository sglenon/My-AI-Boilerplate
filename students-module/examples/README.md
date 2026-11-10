# Examples — What Each File Is and Which Module Uses It

One example file per row.

Settings JSON files are strict JSON. They cannot contain comments or trailing commas.
If you get a parse error, check for those two issues first.
Validate with:

```bash
python3 -m json.tool examples/settings.json
python3 -m json.tool examples/managed-settings.json
```

## Files

| File | Purpose | Used in |
|------|---------|---------|
| `settings.json` | Project allow/ask/deny permission baseline | 02-T1-set-it-up.md |
| `managed-settings.json` | Managed settings with MCP restrictions. IT deploys this for all users. | 02-T1-set-it-up.md |
| `CLAUDE.md.sample` | Starter CLAUDE.md for the practice repo | 02-T1-set-it-up.md |
| `hooks/block-secrets.sh` | Pre-tool hook that blocks reads and commands touching secret or production paths | 04-T3-fit-your-stack.md |
| `hooks/settings-hooks.json` | Hook configuration block to merge into `.claude/settings.json` | 04-T3-fit-your-stack.md |
| `subagents/security-reviewer.md` | Security-checklist review subagent definition | 04-T3-fit-your-stack.md |
| `skills/pipeline-triage/SKILL.md` | Pipeline triage skill | 04-T3-fit-your-stack.md |
| `betterhome-marketplace/` | Marketplace and plugin skeleton. Contains: `.claude-plugin/marketplace.json`, `plugins/betterhome-plugin/` (skills, subagent, hook, plugin.json, evals) | 04-T3-fit-your-stack.md, 05-T4-scale-safely.md |
| `ci/claude-review.yml` | GitHub Actions workflow for automated PR review | 05-T4-scale-safely.md |
| `ci/headless-review.sh` | Shell wrapper for headless `claude -p` review | 05-T4-scale-safely.md |
| `otel/otel-env.sample` | Sample environment variables for OpenTelemetry export | 05-T4-scale-safely.md |
| `go-live-checklist.md` | Go-live gates checklist for governance sign-off | 05-T4-scale-safely.md |

## Note on plugin hook script path

`betterhome-marketplace/plugins/betterhome-plugin/hooks/hooks.json` uses `${CLAUDE_PROJECT_DIR}/.claude/hooks/block-secrets.sh`.
`${CLAUDE_PROJECT_DIR}` is documented. A plugin-relative path variable is UNVERIFIED — confirm in docs before shipping the script inside the plugin folder. For now, place `block-secrets.sh` in the project's `.claude/hooks/` folder.

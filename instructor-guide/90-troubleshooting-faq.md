# Troubleshooting and FAQ — Instructor Guide

## Common errors across all sessions

| Symptom | Cause | Fix |
|---------|-------|-----|
| `claude: command not found` | PATH not updated after install | Restart terminal, or run `source ~/.bashrc` (Linux) / `source ~/.zshrc` (macOS) |
| Login fails — SSO (Claude plan) | SSO not configured in admin console | Complete Module 1.5. Check IdP assignment. |
| Login fails — Bedrock | Model access form not submitted | Submit the Anthropic use-case form in the AWS Bedrock console. Wait for approval. |
| Login fails — Vertex | Model Garden access not approved | Request Claude access in Vertex Model Garden. Wait 24–48 hours. |
| Wrong backend shown in `/status` | Conflicting environment variables | Unset: `unset CLAUDE_CODE_USE_BEDROCK CLAUDE_CODE_USE_VERTEX` |
| Settings JSON not loaded | File has comments or trailing commas | Remove all comments (`//` or `#`) and trailing commas. JSON does not allow them. Validate: `python3 -m json.tool .claude/settings.json` |
| Deny rule does not block | Rule path does not match actual file path | Check the exact path. `Read(./.env)` matches only `.env` in the project root. `Read(./.env.*)` matches `.env.local` etc. |
| Sandbox not available on Linux | `bubblewrap` or `socat` not installed | `sudo apt-get install bubblewrap socat` |
| Sandbox not available on Windows (native) | Native Windows not supported | Switch to WSL2. |
| Hook does not fire | Script not executable | `chmod +x .claude/hooks/block-secrets.sh` |
| Hook does not fire | `jq` not installed | `sudo apt-get install jq` (Linux) or `brew install jq` (macOS) |
| Hook does not fire | `"Read"` as matcher — UNVERIFIED | UNVERIFIED — confirm in docs. Use deny rules for files; hook as second check. |
| MCP server not approved | `allowManagedMcpServersOnly: true` in managed settings | Add the server URL to `allowedMcpServers` in managed settings. |
| Plugin installed but not downloaded for teammates | Plugin entry committed but install not run | Each teammate must run `claude plugin install <plugin>@<marketplace> --scope project` once. Committing the entry alone does not download the plugin. |
| GitHub Action secret missing | Secret not added to repo settings | Add `ANTHROPIC_API_KEY` (or `AWS_ROLE_TO_ASSUME` for Bedrock) to GitHub repo secrets. |
| OTel — nothing exported | Protocol not set | Set `OTEL_EXPORTER_OTLP_PROTOCOL=grpc` (or `http/protobuf`). No default. |
| OTel — nothing exported | Telemetry vars set in project settings | OTel vars are ignored in project/local settings. Set them in shell, user settings, or managed settings. |
| OTel — nothing exported | `CLAUDE_CODE_ENABLE_TELEMETRY` not set | Set `export CLAUDE_CODE_ENABLE_TELEMETRY=1` before running `claude`. |
| Bedrock model access denied | Use-case form not submitted | Submit the form once per AWS account in the Bedrock console. |
| Vertex model access denied | Model Garden approval pending | Wait 24–48 hours after requesting access. |
| `claude plugin validate` fails | Wrong plugin folder structure | Check that `.claude-plugin/plugin.json` exists inside the plugin folder. See facts §12 for the required structure. |
| Headless (`claude -p`) exits without output | No `--output-format` set | Add `--output-format text` or `--output-format json`. Default is text. |
| `claude -p` in CI — authentication error | Secret not set or wrong secret name | Check the GitHub secret name matches the action input (`anthropic_api_key` or `claude_code_oauth_token`). |

---

## Other CI providers

The worked example in this guide uses GitHub Actions. The same `claude -p` command works in any CI provider.

```bash
claude -p "Review this PR and post a summary." \
  --allowedTools "Read,Bash(gh pr diff *)" \
  --output-format text
```

Adapt this to your CI provider:
- Set the `ANTHROPIC_API_KEY` environment variable (or Bedrock/Vertex equivalent) as a CI secret.
- Call `claude -p` in a CI step.
- Capture the output and post it as a comment or artifact.

GitHub is the worked example. Any CI that can run a shell command and set environment variables works.

---

## Attendee Q&A

**Q: Is my code sent to Anthropic?**
A: Check the data terms for the backend we use with Tessa or legal. We cannot answer this for you.

**Q: Does Anthropic train on our code?**
A: Check the data terms for the backend we use with Tessa or legal. Do not assume either way.

**Q: Will Claude replace us?**
A: Claude Code is a tool. It helps developers work faster. It does not decide what to build, review its own work for correctness, or take responsibility for bugs. A person must still review every change.

**Q: Can Claude touch production?**
A: Not if the deny rules are set correctly. The deny rules block production paths. The managed settings enforce this for all users. Claude Code is for non-production work only until the go-live checklist is complete.

**Q: What if I make a mistake and Claude changes something it should not?**
A: Use `/rewind` to undo the last change. For git-managed code, use `git diff` to see what changed, and `git checkout -- <file>` to restore a file. The deny rules prevent the most dangerous actions.

**Q: Can Claude commit to the main branch?**
A: Only if you allow it. The example permission rules in this guide add `Bash(git push *)` to the `ask` list — Claude must ask you before pushing. You can deny `git push` entirely.

**Q: What is the difference between a skill and a subagent?**
A: A skill is a file with step-by-step instructions for one task. Claude uses it like a checklist. A subagent is a second Claude instance with its own tools and instructions. A subagent can run independently and report back.

**Q: What is a plugin?**
A: A plugin is a package of your team's skills, subagents, hooks, and settings in one folder. You install it once and all teammates can use it.

**Q: Does Claude learn from my project?**
A: Claude does not store your code between sessions. Each session starts fresh. CLAUDE.md and skills give Claude context at the start of each session.

**Q: Can I use Claude Code on my personal laptop?**
A: Use only the approved backend on approved machines. Check with IT and Tessa before using Claude Code outside the company environment.

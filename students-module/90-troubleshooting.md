# 90 — Troubleshooting and FAQ

---

## Common errors and fixes

| Symptom | Cause | Fix |
|---------|-------|-----|
| `claude: command not found` | PATH not updated after install | Restart terminal, or run `source ~/.bashrc` (Linux) / `source ~/.zshrc` (macOS) |
| `curl: command not found` | curl not installed | Install curl, or use the alternative install method from the docs |
| `claude doctor` shows red items | Missing dependencies | Follow the error message for each item |
| Login fails — Claude plan | SSO not configured | IT must complete the SSO setup. Check that your account is assigned to the Anthropic app in the IdP. |
| Login fails — Bedrock | Model access form not submitted | Submit the Anthropic use-case form in the AWS Bedrock console. Wait for approval. |
| Login fails — Vertex | Model Garden access not approved | Request Claude access in Vertex Model Garden. Wait 24–48 hours. |
| Login browser does not open | No default browser | Open the printed URL manually |
| Wrong backend shown in `/status` | Conflicting environment variables | Unset: `unset CLAUDE_CODE_USE_BEDROCK CLAUDE_CODE_USE_VERTEX` |
| Settings JSON not loaded | File has comments or trailing commas | Remove all comments (`//` or `#`) and trailing commas. JSON does not allow them. Validate: `python3 -m json.tool .claude/settings.json` |
| Deny rule does not block | Rule path does not match actual file path | Check the exact path. `Read(./.env)` matches only `.env` in the project root. `Read(./.env.*)` matches `.env.local` etc. |
| Sandbox not available on Linux | `bubblewrap` or `socat` not installed | `sudo apt-get install bubblewrap socat` |
| Sandbox not available on Windows (native) | Native Windows not supported | Switch to WSL2. |
| Shift+Tab does not change mode | Terminal captures the key | Use `/plan` command instead |
| Hook does not fire | Script not executable | `chmod +x .claude/hooks/block-secrets.sh` |
| Hook does not fire | `jq` not installed | `sudo apt-get install jq` (Linux) or `brew install jq` (macOS) |
| Hook `"Read"` matcher not working | UNVERIFIED behaviour | Use `permissions.deny` for file blocking; hook as a second check for Bash |
| `/my-skill` returns "unknown command" | SKILL.md not in the right folder | Check `.claude/skills/my-skill/SKILL.md` — the folder name must match the name in frontmatter |
| Skill loads but does not follow the steps | Description field too vague | Rewrite description: be specific about when to use it |
| Security reviewer edits a file | Wrong tools in frontmatter | Set `tools: Read, Glob, Grep` only. Remove Write, Edit, Bash |
| MCP server not approved | `allowManagedMcpServersOnly: true` in managed settings | Add the server URL to `allowedMcpServers` in managed settings. This is an IT task. |
| Plugin installed but not downloaded for teammates | Plugin entry committed but install not run | Each teammate must run `claude plugin install <plugin>@<marketplace>` once. Committing the entry alone does not download the plugin. |
| `claude plugin validate` fails | Wrong plugin folder structure | Check that `.claude-plugin/plugin.json` exists inside the plugin folder. `hooks/hooks.json` not `hooks/settings.json`. |
| `claude -p` opens an interactive window | Running without `-p` flag | Add `-p` before the prompt text |
| `jq: command not found` | jq not installed | `sudo apt-get install jq` (Linux) or `brew install jq` (macOS) |
| JSON output is empty | Claude ran but produced no result | Check exit code: `echo $?`. Non-zero = error. Run without `--output-format json` first. |
| GitHub Action secret missing | Secret not added to repo settings | Add `ANTHROPIC_API_KEY` (or `AWS_ROLE_TO_ASSUME` for Bedrock) to GitHub repo secrets. |
| CI job runs but posts no comment | Wrong permissions block | Add `pull-requests: write` and `issues: write` for the @claude workflow |
| `claude plugin eval` command not found | Claude Code too old | Run `claude update`; must be 2.1.269+ |
| Eval score is 0.0 | Skill not loaded or grader too strict | Run `claude plugin validate .` first; then read the grader — PASS condition may be too narrow |
| OTel — nothing exported | Protocol not set | Set `OTEL_EXPORTER_OTLP_PROTOCOL=grpc` (or `http/protobuf`). No default. |
| OTel — nothing exported | Telemetry vars set in project settings | OTel vars are ignored in project/local settings. Set them in shell, user settings, or managed settings. |
| OTel — nothing exported | `CLAUDE_CODE_ENABLE_TELEMETRY` not set | Set `export CLAUDE_CODE_ENABLE_TELEMETRY=1` before running `claude`. |
| OTel metrics not appearing | Export interval not reached | Wait 60 seconds (documented default interval = 60000 ms). Or set `OTEL_METRIC_EXPORT_INTERVAL=5000`. |
| `--bare` flag not working | Needs `ANTHROPIC_API_KEY` | Set `export ANTHROPIC_API_KEY=your-key` before running with `--bare` |
| `/init` creates wrong commands | Claude guesses based on file names | Edit CLAUDE.md manually after `/init`. Always run the commands to verify. |
| Claude loops on the same wrong fix | Context stuck | Type `/clear` to reset context. Re-state the goal. |
| `/rewind` does not restore a file | The file was changed by a Bash command, not by Claude directly | Use `git checkout -- <file>` to restore the file. |
| `/review` shows no findings | Context is empty or diff is empty | Run `/diff` first to confirm there are changes. |
| Bedrock model access denied | Use-case form not submitted | Submit the form once per AWS account in the Bedrock console. |
| Vertex model access denied | Model Garden approval pending | Wait 24–48 hours after requesting access. |

---

## Other CI providers

The worked example in this module uses GitHub Actions.
The same `claude -p` command works in any CI provider.

```bash
claude -p "Review this PR and post a summary." \
  --allowedTools "Read,Bash(gh pr diff *)" \
  --output-format text
```

Adapt this to your CI provider:
- Set the `ANTHROPIC_API_KEY` environment variable (or Bedrock/Vertex equivalent) as a CI secret.
- Call `claude -p` in a CI step.
- Capture the output and post it as a comment or artifact.

---

## FAQ

**Q: Is my code sent to Anthropic?**
Check the data terms for the backend we use with IT or legal. Do not assume either way.

**Q: Does Anthropic train on our code?**
Check the data terms for the backend we use with IT or legal. Do not assume either way.

**Q: Will Claude replace us?**
Claude Code is a tool. It helps developers work faster. It does not decide what to build, review its own work for correctness, or take responsibility for bugs. A person must still review every change.

**Q: Can Claude touch production?**
Not if the deny rules are set correctly. The deny rules block production paths. The managed settings enforce this for all users. Claude Code is for non-production work only until the go-live checklist is complete.

**Q: What if I make a mistake and Claude changes something it should not?**
Use `/rewind` to undo the last change. For git-managed code, use `git diff` to see what changed, and `git checkout -- <file>` to restore a file.

**Q: Can Claude commit to the main branch?**
Only if you allow it. The example permission rules add `Bash(git push *)` to the `ask` list — Claude must ask you before pushing. You can deny `git push` entirely.

**Q: What is the difference between a skill and a subagent?**
A skill is a file with step-by-step instructions for one task. Claude uses it like a checklist. A subagent is a second Claude instance with its own tools and instructions. A subagent can run independently and report back.

**Q: What is a plugin?**
A plugin is a package of your team's skills, subagents, hooks, and settings in one folder. You install it once and all teammates can use it.

**Q: Does Claude learn from my project?**
Claude does not store your code between sessions. Each session starts fresh. CLAUDE.md and skills give Claude context at the start of each session.

**Q: Can I use Claude Code on my personal laptop?**
Use only the approved backend on approved machines. Check with IT before using Claude Code outside the company environment.

**Q: Is "explore, plan, code, commit" a Claude command?**
No. It describes how to use the documented features in a good order. The commands are `/plan`, `/review`, and plain-language commit requests.
UNVERIFIED as a named workflow — confirm in docs.

**Q: What is the difference between /rewind and /clear?**
`/rewind` rolls back code changes and conversation. `/clear` only clears the conversation context — files stay as they are. Use `/rewind` first if you need to undo code, then `/clear` if you want a fresh start.

**Q: Does Claude always write correct code?**
No. Claude can be wrong about what a function does, and it can introduce bugs. That is why you verify claims and review before merge.

**Q: Can Claude approve its own PR?**
In a regulated team, this may be a compliance control. A named human must approve every merge. Claude can open the PR, but a human must review and click Approve.

**Q: What is the difference between headless mode and the daily loop?**
The daily loop is interactive — you chat with Claude. Headless mode is automated — a script or CI pipeline runs Claude without a human. The flag is `-p`; there is no keyboard.

**Q: Why use --allowedTools in CI?**
In CI you do not want Claude to edit files or run arbitrary commands. `--allowedTools "Read,Grep,Glob"` means Claude can only read. This is safer and faster.

**Q: What is --bare?**
It skips hooks, skills, plugins, MCP, memory, and CLAUDE.md. Use it in simple CI tasks where you want a clean, predictable run. It needs an API key (`ANTHROPIC_API_KEY`), not an OAuth token.

**Q: Who sets the OTel team attribute?**
IT sets it in managed settings or tells each team which value to use. The value must be consistent — if two teams use different attribute names, the dashboard groups them separately.

**Q: What if the eval score is below 1.0?**
Read the failing cases. Find out which grader failed. Fix the skill to handle the failing input. Run the eval again. A score of 1.0 means the skill passes all cases every time.

**Q: Can we skip the shadow test gate?**
No. The shadow test is there to catch mistakes before they affect real work. Run the workflow in parallel with the existing process for at least one week. Review the outputs. Only then mark the gate Met.

**Q: Does gradual rollout mean only one person uses it?**
Gradual rollout means one team or one use case first — not the whole organisation at once. The minimum is: start with one workflow, review results, then expand.

**Q: What is the difference between a skill and a CLAUDE.md instruction?**
CLAUDE.md gives Claude project context. A skill gives Claude step-by-step instructions for one specific task. CLAUDE.md is always loaded. A skill is loaded only when needed.

**Q: Does "Read" work as a hook matcher?**
UNVERIFIED. Use `permissions.deny` rules as the primary control for blocking file reads. Test the Read matcher in your environment with `/hooks` and the debug log before relying on it.

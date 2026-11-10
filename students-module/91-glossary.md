# 91 — Glossary

All terms used in this module and the BetterHome Claude Code curriculum.

---

| Term | Meaning |
|------|---------|
| Amazon Bedrock | AWS service that runs Claude inside the company's AWS account; billing goes through the AWS contract |
| Google Vertex AI | Google Cloud service (also called Google Cloud Agent Platform) that runs Claude inside the company's GCP project; billing goes through the Google Cloud contract |
| Claude plan | Buying Claude access directly from Anthropic (Team or Enterprise plan) |
| SSO | Single sign-on — log in with the normal company account; no separate password |
| Managed settings | JSON files deployed by IT that override all user and project settings; users cannot change them |
| Allow / ask / deny | Permission rules: do it automatically / ask the user first / never do it |
| Sandbox | A closed area where Claude's bash commands run without access to the rest of the machine or network |
| `CLAUDE.md` | A file in the project that tells Claude how to build, test, and follow team rules |
| Skill | A `SKILL.md` file with step-by-step instructions for one task |
| Subagent | A second Claude instance with its own job, tools, and instructions |
| Hook | A script that runs before or after a Claude action and can block it |
| MCP / connector | Model Context Protocol — a standard way to connect Claude to other systems (Jira, databases, Drive) |
| Plugin | One package of a team's skills, subagents, hooks, and settings |
| Headless | Running Claude Code without a person at the keyboard; triggered by a script or CI job using `claude -p` |
| `-p` | The `--print` flag for `claude`; enables headless (non-interactive) mode |
| CI / headless | Automatic checks on each code change; Claude runs there without a person at the keyboard |
| OpenTelemetry (OTel) | A standard way to collect usage and cost data |
| Eval | A test of an AI agent with known inputs and expected outputs |
| Go-live gates | Checks an agent must pass before real use: owner assigned, outputs reviewed, checks automated, shadow test done, gradual rollout planned, POPIA data check, usage visibility |
| POPIA / NCA / FSCA | South African data-protection law / National Credit Act / financial-sector regulator |
| UK GDPR / FCA | UK data-protection law / UK financial regulator (relevant if HLPartnership is in scope) |
| Plan mode | A permission mode where Claude shows a plan and waits for approval before making any changes; activate with Shift+Tab or `claude --permission-mode plan` |
| Permission modes | The six modes that control how Claude handles permission prompts: `default`, `acceptEdits`, `plan`, `auto`, `dontAsk`, `bypassPermissions`. `manual` is an alias of `default`. |
| Drop-ins | Extra managed settings files in `managed-settings.d/*.json` that merge alphabetically after the base managed settings file |
| MDM | Mobile device management — a system (like Jamf or Intune) that IT uses to push configuration to company machines |
| OIDC | OpenID Connect — a standard for federated identity; used by GitHub Actions to authenticate to AWS Bedrock or Google Vertex without storing a long-lived secret |
| IdP | Identity provider — the system that holds user accounts for SSO (examples: Entra ID, Okta, Google Workspace) |
| Model Garden | The Google Cloud interface where you request access to Claude models; access takes 24–48 hours to approve |
| Inference profile | An AWS Bedrock feature that lets you route requests to Claude models across regions |
| OTLP | OpenTelemetry Protocol — the wire format used to export metrics and logs to an OTel collector or backend |
| Exporter | The component that sends OTel data to a destination; Claude Code supports `otlp`, `prometheus`, `console`, and `none` |
| Resource attributes | Key-value pairs attached to all OTel metrics; used to tag data with team, cost centre, or department; set with `OTEL_RESOURCE_ATTRIBUTES="key=value,key2=value2"` |
| Marketplace | A Git repository that contains one or more Claude Code plugins; install with `claude plugin marketplace add <org/repo>` |
| Grader | A file in an eval suite that scores Claude's output; types include `llm` (uses an LLM to judge) and `tool_used` (checks that a specific tool was called) |
| Baseline / Δ | In evals, the baseline is Claude's score without the plugin; Δ (delta) is the improvement the plugin adds |
| Worktree | A git worktree — a separate working directory linked to the same repository; used in Claude Code to give a subagent an isolated copy of the repo |
| `${CLAUDE_PROJECT_DIR}` | Environment variable set by Claude Code; expands to the project root directory |
| `/init` | Claude Code command that reads the project and creates or suggests changes to `CLAUDE.md` |
| `/status` | Claude Code command that shows the current backend, setting sources, and permission mode |
| `/rewind` | Claude Code command that rolls back code changes and conversation to the last checkpoint; aliases: `/checkpoint`, `/undo` |
| `/compact` | Claude Code command that summarises the conversation to free context space |
| `/diff` | Claude Code command that shows the current diff of all changes Claude made in this session |
| `/review` | Claude Code command that asks Claude to review the current diff or branch; alias: `/code-review` |
| `/security-review` | Claude Code command that asks Claude to review for security issues |
| `/usage` | Claude Code command that shows the cost of the current session; alias: `/cost` |
| `/sandbox` | Claude Code command that opens the sandbox configuration panel |
| `/hooks` | Claude Code command that lists active hooks |
| `/mcp` | Claude Code command that lists connected MCP servers |
| `/agents` | Claude Code command that shows available subagents |
| `claude doctor` | Checks the Claude Code installation and environment |
| `claude update` | Updates Claude Code to the latest version |
| `claude auth status` | Shows the current logged-in account |
| `claude mcp list` | Lists configured MCP servers |
| `claude plugin validate` | Checks the plugin folder structure |
| `claude plugin eval` | Runs evals for a plugin |

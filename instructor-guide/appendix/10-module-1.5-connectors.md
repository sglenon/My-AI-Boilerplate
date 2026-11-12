# Module 1.5 — Enabling Connectors — Instructor Guide

## 0. At a glance

| Item | Detail |
|------|--------|
| **Who** | IT administrators only. Not the full team. |
| **Length** | 60 minutes |
| **What IT leaves with** | SSO configured; managed settings deployed; MCP server list approved; sandbox default on |
| **The one regulated control** | POPIA — connectors (MCP servers) are allowed only to approved, non-personal-data sources |
| **Backend-dependent parts** | SSO admin steps differ per backend. See §1 "Learn it yourself first". |

---

## 1. Learn it yourself first

### Concept 1: What is a connector / MCP server?

An MCP (Model Context Protocol) server is a small service that Claude can call to get or send data.
Examples: a Jira server, a database, a file storage system, or an internal API.
Claude connects to MCP servers through a standard protocol. Each server exposes a list of tools.
Claude can only use tools that the server exposes.

**Why BetterHome cares:** Claude must not connect to systems that hold personal data (names, ID numbers, policy numbers) unless the data use is covered by POPIA consent. IT controls which MCP servers are allowed. Developers cannot add their own without approval.

**Self-practice:**
```bash
# List current MCP servers
claude mcp list
```
Expected output:
```
No MCP servers configured.
```
Time needed: 5 minutes.

**Check: you can do it when** you can explain what an MCP server is and why IT must approve each one.

---

### Concept 2: SSO admin steps

[BACKEND: Claude plan | Bedrock | Vertex]

**Claude plan (Team or Enterprise):**
1. Go to claude.ai admin console.
2. Organization and access → Domains: add the BetterHome domain. Verify via DNS TXT record starting with `anthropic-domain-verification-`.
3. Authentication → Setup SSO: choose your identity provider (IdP). Test sign-in.
4. Turn on "Require SSO for Claude".
5. Provisioning: choose "Invite only" (default) or "Just-in-Time".
6. Members must run `claude` and choose "Continue with SSO". They must be assigned to the Anthropic app in the IdP.

To restrict login to one organisation, add this to managed settings:
```json
{
  "forceLoginMethod": "claudeai",
  "forceLoginOrgUUID": ["xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"]
}
```
Replace the UUID with the real organisation UUID from the admin console.

**Bedrock:** Authentication is via AWS IAM. No SSO setup in Claude Code. Access is controlled by AWS roles and policies. See `92-claude-code-facts.md` §2 for required IAM actions.

**Vertex:** Authentication is via Google Cloud ADC or a service account. No SSO setup in Claude Code. Access is controlled by Google Cloud IAM roles. See `92-claude-code-facts.md` §2.

**Self-practice:** Read the SSO section in `92-claude-code-facts.md` §1. Confirm you know which steps apply to BetterHome's backend.

**Check: you can do it when** you can walk through the SSO admin steps for the chosen backend without notes.

---

### Concept 3: Managed settings — deployment and paths

Managed settings are settings that IT controls. Users cannot override them. They apply to all users on the machine.

| Platform | File path |
|----------|-----------|
| macOS | `/Library/Application Support/ClaudeCode/managed-settings.json` |
| Linux / WSL | `/etc/claude-code/managed-settings.json` |
| Windows | `C:\Program Files\ClaudeCode\managed-settings.json` |

You can also use drop-in files: put extra JSON files in `managed-settings.d/*.json`. They merge alphabetically after the base file.

For MDM (mobile device management):
- macOS: profile domain `com.anthropic.claudecode`
- Windows: registry `HKLM\SOFTWARE\Policies\ClaudeCode` value `Settings` (REG_SZ)

For server-managed settings: use the claude.ai admin console.

**Self-practice:** Create the managed settings file on your machine. Use the content from `examples/managed-settings.json`. Then run:
```bash
claude doctor
```
Expected: Claude Code reads the managed settings.

Verify with `/status` inside a session. Look for "Setting sources" in the output.

**Time needed:** 15 minutes.

**Check: you can do it when** `/status` shows the managed settings file as a source.

---

### Concept 4: Starter allow/ask/deny permission baseline + sandbox default

The baseline permission rules go into the managed settings file. They apply to all users.

Starter baseline (see `examples/managed-settings.json`):
- **Allow:** safe read commands, build/test scripts.
- **Ask:** git push (needs human approval).
- **Deny:** `.env`, `.env.*`, `secrets/**`, production paths.
- **Sandbox:** enabled by default.
- **disableBypassPermissionsMode:** "disable" — no one can skip permissions.

The sandbox adds an extra layer. It limits what Claude's bash commands can do, even if a permission rule allows them.

**Self-practice:** Add the baseline to your managed settings file. Test a denied read:
```bash
# In a Claude Code session, ask:
# "Read the file .env"
# Expected: Claude says the action is denied.
```

**Time needed:** 10 minutes.

**Check: you can do it when** a denied read of `.env` is blocked.

---

### Concept 5: Restrict MCP servers via managed settings

Use these keys in managed settings to control which MCP servers are allowed:

| Key | What it does |
|-----|-------------|
| `allowManagedMcpServersOnly` | If true, only IT-approved servers are allowed. Users cannot add their own. |
| `allowedMcpServers` | List of allowed servers (use `serverUrl`, not `serverName`). |
| `deniedMcpServers` | List of denied servers. |

> **Important:** Use `serverUrl` as the security control, not `serverName`. `serverName` is a user-settable label and is not a security control.

Example (see `examples/managed-settings.json`):
```json
{
  "allowManagedMcpServersOnly": true,
  "allowedMcpServers": [
    { "serverUrl": "https://mcp.internal.betterhome.co.za/*" }
  ],
  "deniedMcpServers": [
    { "serverName": "unapproved-server" }
  ]
}
```

**Self-practice:** Add the MCP restriction keys to your managed settings file. Try to add an unapproved server:
```bash
claude mcp add --transport http test-server https://unapproved.example.com/mcp
```
Expected: Claude Code blocks or warns about the unapproved server.

**Time needed:** 10 minutes.

**Check: you can do it when** an unapproved MCP server is blocked by managed settings.

---

## 2. Prepare before the session

- [ ] Confirm the backend with the team (Claude plan, Bedrock, or Vertex).
- [ ] Confirm the IdP (identity provider) used for SSO.
- [ ] Get the organisation UUID (Claude plan only) or AWS/GCP project details.
- [ ] Deploy managed settings to IT machines. Test on one machine before the session.
- [ ] Confirm that `jq` is installed on attendee machines (needed for hooks in T3).
- [ ] Have the DNS TXT record ready to verify the domain (Claude plan only).
- [ ] Check that attendees have admin access to their machines.

---

## 3. Run sheet

| Time | What to SAY | What to SHOW | Watch for |
|------|-------------|--------------|-----------|
| 0–5 min | "Today IT will configure the backend for the whole team. This takes 60 minutes. We will not need the full team." | List of steps on screen | Confirm attendees have admin access |
| 5–20 min | "SSO links Claude to your company login. No separate password needed." | Walk through SSO admin steps for the chosen backend | Watch for DNS propagation delay (can take 10–30 min) |
| 20–35 min | "Managed settings let IT set rules that no user can change." | Show the managed settings file. Deploy it. Run `claude doctor` on one machine. | Settings file must be strict JSON (no comments, no trailing commas) |
| 35–50 min | "These permission rules are your baseline. They block secrets and production paths for everyone." | Show `examples/managed-settings.json`. Add it to the managed settings file. Test a denied read of `.env`. | Make sure deny rules match actual file paths |
| 50–60 min | "MCP servers connect Claude to other systems. We allow only approved servers." | Show the `allowManagedMcpServersOnly` setting. Explain `serverUrl` vs `serverName`. List the first approved server. | Confirm server URLs are correct before adding |

---

## 4. Lab — as attendees see it

**This lab is for IT administrators only.**

### Exercise 1: Deploy managed settings

1. Open a terminal as administrator.
2. Create the managed settings file at the correct path for your OS:
   - Linux: `/etc/claude-code/managed-settings.json`
   - macOS: `/Library/Application Support/ClaudeCode/managed-settings.json`
3. Paste the content from `examples/managed-settings.json`.
4. Replace the `forceLoginOrgUUID` placeholder with the real UUID from the admin console. [CONFIRM: UUID]
5. Run:
   ```bash
   claude doctor
   ```
6. Open a Claude Code session. Run `/status`. Look for "Setting sources".

**Done when:** `/status` shows the managed settings file as a source.

### Exercise 2: Test a denied read

1. Open a Claude Code session in the practice repo.
2. Ask Claude: `Read the file .env`
3. Confirm the action is denied.

**Done when:** Claude says the action is denied and shows the reason.

### Exercise 3: Approve the first MCP server

1. Open the managed settings file.
2. Confirm the `allowedMcpServers` list includes the approved server URL. [CONFIRM: URL]
3. Confirm `allowManagedMcpServersOnly` is `true`.
4. Try to add an unapproved server:
   ```bash
   claude mcp add --transport http test-server https://unapproved.example.com/mcp
   ```
5. Confirm it is blocked.

**Done when:** The unapproved server is blocked.

---

## 5. Expected results

| Exercise | Expected result |
|----------|----------------|
| 1 | `/status` shows managed settings file as source |
| 2 | Claude denies the read of `.env` |
| 3 | Unapproved server is blocked |

---

## 6. Common errors and fixes

| Symptom | Cause | Fix |
|---------|-------|-----|
| Settings file not loaded | Wrong file path | Check the path for your OS in §3 |
| JSON parse error | Comments or trailing commas in JSON | Remove all comments and trailing commas. Validate with `python3 -m json.tool managed-settings.json` |
| SSO login fails | User not assigned to Anthropic app in IdP | Assign the user in the IdP admin console |
| DNS TXT record not verified | DNS propagation takes time | Wait 10–30 minutes and retry |
| MCP server not blocked | Used `serverName` instead of `serverUrl` | Switch to `serverUrl` in `allowedMcpServers` / `deniedMcpServers` |
| `claude doctor` shows errors | Missing dependencies | Follow the error message. Run `claude update` if needed. |

---

## 7. How to check "done when"

| Exercise | Check |
|----------|-------|
| 1 | Run `/status` in a Claude Code session. Look for the managed settings path in "Setting sources". |
| 2 | Ask Claude to read `.env`. Confirm the response says "denied" or "blocked". |
| 3 | Run `claude mcp list`. Confirm only approved servers appear. |

---

## 8. Questions attendees will ask + answers

**Q: Can a developer add their own MCP server?**
A: Not when `allowManagedMcpServersOnly` is `true` in managed settings. That setting is controlled by IT.

**Q: What is the difference between `serverUrl` and `serverName`?**
A: `serverName` is a label that the user sets. It is not a security control. `serverUrl` is the actual network address. Use `serverUrl` to control access.

**Q: Do managed settings apply to all users on this machine?**
A: Yes. Managed settings apply to all Claude Code users on the machine. Users cannot override them.

**Q: What if a user tries to edit the managed settings file?**
A: On Linux and macOS, the file is owned by root. A normal user cannot edit it. On Windows, it is in a protected system path.

**Q: Which IdP do we use?**
A: [CONFIRM: Check with the BetterHome IT team before the session.]

---

## 9. The regulated control, explained simply

**What POPIA wants:**
POPIA (Protection of Personal Information Act) requires that personal data is used only for the purpose it was collected for. If Claude can connect to any system, it could read personal data (names, ID numbers, policy numbers) without proper justification. That is a risk.

**How the lab enforces it:**
- `allowManagedMcpServersOnly: true` means Claude can only connect to IT-approved servers.
- Approved servers must be reviewed for personal data exposure before they are added.
- Users cannot add their own servers.

**What to say:**
"POPIA requires us to control what systems Claude can access. The managed settings we just deployed make sure Claude only connects to servers that IT has reviewed and approved. No personal data leaves to an unapproved system."

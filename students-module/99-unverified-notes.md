# 99 — Unverified Notes

This file lists every item marked UNVERIFIED in this module.
Do not rely on these items without confirming them in the official docs first.

The fact sheet was verified against official docs fetched on 2026-11-06.
Run `claude update` and re-check these pages before using them in production.

---

## Full UNVERIFIED register

### 1. `"Read"` as a hook matcher value

**Location:** `07-s2-mcps-connectors.md` — Hooks section; `examples/hooks/block-secrets.sh`; `90-troubleshooting.md` FAQ.

**What is unverified:** Whether `"Read"` works as a `matcher` value in the hook config to intercept Read tool calls.

**What is verified:** The `permissions.deny` list in settings is the documented control for blocking file reads.

**What to do:** Test with `/hooks` and the debug log in your environment before relying on this. Use `permissions.deny` rules as the primary control.

---

### 2. Placement of `allowManagedHooksOnly`

**Location:** `92-claude-code-facts.md` §3 source note.

**What is unverified:** Where exactly `allowManagedHooksOnly` appears in the managed settings schema. The key name is verified; its placement and behaviour are not confirmed from a fetched doc page.

**What to do:** Check the official managed settings documentation before using this key.

---

### 3. JSON shape of `enabledPlugins` and `extraKnownMarketplaces`

**Location:** `07-s2-mcps-connectors.md` — Plugins section.

**What is unverified:** The exact JSON structure of `enabledPlugins` and `extraKnownMarketplaces` in settings files.

**What to do:** Check the official plugins documentation before using these keys.

---

### 4. Headless JSON output fields beyond the four verified ones

**Location:** `08-s2-agents.md` — headless section.

**Verified fields:** `result`, `session_id`, `total_cost_usd`, `structured_output` (with `--json-schema`).

**Unverified fields:** `is_error`, `num_turns`, `usage`, and any other fields in the headless JSON output.

**What to do:** Confirm in the official headless docs before parsing additional fields.

---

### 5. "Explore, plan, code, commit" as a named workflow

**Location:** `05-s1-day-to-day.md` — daily loop section.

**What is unverified:** The docs do not name this four-step sequence as one method. The documented features (plan mode, `/review`, plain-language commit) are verified. Using them in this order is a teaching construct.

**What to do:** Confirm whether this workflow is officially named and documented.

---

### 6. CI YAML for plugin eval

**Location:** `appendix/05b-T4-otel-evals-golive.md` — Evals section.

**What is unverified:** A CI YAML file for running `claude plugin eval` automatically is not confirmed from a fetched doc page. `claude plugin eval .` and `claude plugin eval . --json` as local commands are stated.

**What to do:** Check the official plugin evals documentation for a CI example before adding this to your workflow.

---

### 7. Subagent eval grader

**Location:** `appendix/05b-T4-otel-evals-golive.md` — Evals section.

**What is unverified:** The grader type for checking that a subagent was used is likely `tool: Agent`, but this is not confirmed.

**What to do:** Check the official plugin evals documentation for the subagent grader type.

---

### 8. General prompt-eval docs

**Location:** `appendix/05b-T4-otel-evals-golive.md` — Evals section.

**What is unverified:** Broader prompt-eval documentation beyond the plugin eval feature described in §16 of the fact sheet.

**What to do:** Check the official documentation for prompt-eval capabilities.

---

### 9. Plugin-relative hook path variable

**Location:** `examples/README.md`; `07-s2-mcps-connectors.md` — Hooks section.

**What is unverified:** Whether a plugin-relative path variable exists for use in `hooks/hooks.json` inside a plugin folder. `${CLAUDE_PROJECT_DIR}` is documented. A variable that resolves relative to the plugin folder is not confirmed.

**What to do:** For now, place `block-secrets.sh` in the project's `.claude/hooks/` folder and reference it via `${CLAUDE_PROJECT_DIR}/.claude/hooks/block-secrets.sh`.

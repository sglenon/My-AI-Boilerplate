# Claude Code Enablement — Student Module

**Fact date: 2026-11-06.** Run `claude update` before each session and re-check the official docs.

---

## Two sessions. Four parts. One hour each.

This curriculum runs as 2 sessions of 2 hours each.
Each session has 2 parts of about 1 hour each.
If your group runs the parts separately, each is a standalone 1-hour block.

| Session | Part | File | What you do |
|---------|------|------|-------------|
| **S1 — Foundations & Day-to-day** | A — Foundations | `01-foundations.md` + `02-s1-setup.md` + `03-s1-knowledge-base.md` | Install and log in; set up a repo with Claude; build a knowledge base |
| | B — Day-to-day dev | `04-s1-make-an-app.md` + `05-s1-day-to-day.md` | Calculator demo; code review; pipeline triage; commit and PR |
| **S2 — AI systems for work** | A — Admin | `06-s2-admin.md` | EOD updates; ticket maintenance; handover notes; build a skill |
| | B — Systems | `07-s2-mcps-connectors.md` + `08-s2-agents.md` | MCPs and connectors; build an MCP; create agents; headless |

---

## How to use this module

1. Read the file for each part before the session.
2. Use `prompts.md` (or open `prompts.html`) to find the exact prompt for each exercise.
3. Work in a non-production repository throughout. Never use production credentials or real customer data in prompts.
4. Use the lab file for your session during class:
   - Session 1 exercises → `11-lab-S1.md`
   - Session 2 exercises → `12-lab-S2.md`

---

## Reading order (learning path)

| Order | File | What you learn |
|-------|------|----------------|
| 1 | `01-foundations.md` | What Claude Code is; what CLAUDE.md and skills are |
| 2 | `02-s1-setup.md` | Install; log in; /init; settings; permission rules |
| 3 | `03-s1-knowledge-base.md` | Build a knowledge base of a whole repo |
| 4 | `04-s1-make-an-app.md` | Calculator demo: plain prompt vs plan mode vs orchestration |
| 5 | `05-s1-day-to-day.md` | Code review; pipeline triage; DevOps; commit; PR |
| 6 | `06-s2-admin.md` | EOD updates; ticket maintenance; handover; build a skill |
| 7 | `07-s2-mcps-connectors.md` | MCPs and connectors; build an MCP or API with Claude |
| 8 | `08-s2-agents.md` | Agents; Slack AI-news example; headless on Bedrock/cloud |
| — | `11-lab-S1.md` | Lab exercises for Session 1 |
| — | `12-lab-S2.md` | Lab exercises for Session 2 |
| — | `10-practice-repo.md` | Clone and verify the practice repo |
| — | `prompts.md` | Every prompt, grouped by session and part (canonical) |
| — | `prompts.html` | Same prompts as a self-contained phone-friendly page |
| — | `90-troubleshooting.md` | Common errors and FAQ |
| — | `91-glossary.md` | All terms defined |
| — | `92-cheat-sheet.md` | Commands, flags, paths at a glance |
| — | `99-unverified-notes.md` | Items marked UNVERIFIED — confirm in docs |

---

## Legend

### `[CONFIRM: ...]`

You need information not given in the exercise — for example, a tool stack name, a backend URL, or an internal system name. Ask your instructor to supply that value.

### `[BACKEND: Claude plan | Bedrock | Vertex]`

Some steps differ by AI backend. Your instructor will tell you which one to use.

### `UNVERIFIED`

A fact not confirmed in official docs at writing time. Do not rely on it without checking first. See `99-unverified-notes.md`.

---

## Run `claude update` before each session

Claude Code changes frequently. Run `claude update` before each session to stay current.

---

## Links to every file

- [01-foundations.md](01-foundations.md)
- [02-s1-setup.md](02-s1-setup.md)
- [03-s1-knowledge-base.md](03-s1-knowledge-base.md)
- [04-s1-make-an-app.md](04-s1-make-an-app.md)
- [05-s1-day-to-day.md](05-s1-day-to-day.md)
- [06-s2-admin.md](06-s2-admin.md)
- [07-s2-mcps-connectors.md](07-s2-mcps-connectors.md)
- [08-s2-agents.md](08-s2-agents.md)
- [10-practice-repo.md](10-practice-repo.md)
- [11-lab-S1.md](11-lab-S1.md)
- [12-lab-S2.md](12-lab-S2.md)
- [prompts.md](prompts.md)
- [prompts.html](prompts.html)
- [90-troubleshooting.md](90-troubleshooting.md)
- [91-glossary.md](91-glossary.md)
- [92-cheat-sheet.md](92-cheat-sheet.md)
- [99-unverified-notes.md](99-unverified-notes.md)
- [examples/README.md](examples/README.md)
- [appendix/README.md](appendix/README.md)

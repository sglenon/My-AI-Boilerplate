# BetterHome Claude Code Enablement — Student Module

**Fact date: 2026-11-06.** Run `claude update` and re-check the official docs before each session.

---

## How to use this module

This module teaches you to use Claude Code safely at BetterHome.
It follows four weekly sessions (T1–T4).
Read each file before the matching session.
Complete the lab file for each session during class.

You work in your team's non-production repository throughout all four sessions.
Each session builds on the previous one.

---

## Reading order (learning path)

| Order | File | What you learn |
|-------|------|----------------|
| 1 | `01-foundations.md` | What Claude Code is; install it; log in |
| 2 | `02-T1-set-it-up.md` | Settings files; permission rules; sandbox; CLAUDE.md |
| 3 | `03-T2-work-with-it.md` | Daily loop; plan mode; stop/undo; review before merge |
| 4a | `04a-T3-skills-subagents.md` | Skills; review subagent |
| 4b | `04b-T3-hooks-mcp-plugins.md` | Hooks; MCP; plugins |
| 5a | `05a-T4-headless-ci.md` | Headless mode; CI with GitHub Actions |
| 5b | `05b-T4-otel-evals-golive.md` | OpenTelemetry; evals; go-live gates |
| 6 | `06-regulated-controls.md` | POPIA, NCA, and FSCA controls enforced per session |
| 7 | `10-practice-repo.md` | Clone and verify the practice repository |
| — | `11-lab-T1.md` | Lab exercises for T1 |
| — | `12-lab-T2.md` | Lab exercises for T2 |
| — | `13-lab-T3.md` | Lab exercises for T3 |
| — | `14-lab-T4.md` | Lab exercises for T4 |
| — | `90-troubleshooting.md` | Common errors and FAQ |
| — | `91-glossary.md` | All terms defined |
| — | `92-cheat-sheet.md` | Commands, flags, and paths at a glance |
| — | `99-unverified-notes.md` | Items marked UNVERIFIED — confirm in docs |

---

## Legend

### `[BACKEND: Claude plan | Bedrock | Vertex]`

Some steps are different depending on which AI backend BetterHome uses.
The backend is one of:
- **Claude plan** — you log in with your company SSO account directly on claude.ai.
- **Amazon Bedrock** — Claude runs inside the BetterHome AWS account.
- **Google Vertex AI** — Claude runs inside the BetterHome Google Cloud project.

[CONFIRM: which backend BetterHome uses] before the first session.

### `UNVERIFIED`

This mark means a fact was not confirmed in official documentation at writing time.
Do not rely on a step marked UNVERIFIED without confirming it yourself first.
See `99-unverified-notes.md` for the full list.

### `[CONFIRM: ...]`

You need information not given in the exercise — for example, a server URL or backend name.
Ask your IT team or instructor to supply that value.

---

## Run `claude update` before each session

Claude Code changes frequently.
Commands, flags, and file paths can change between versions.
Run `claude update` before each session to get the latest version.
Re-check the official docs if anything in this module does not match.

---

## Links to every file

- [01-foundations.md](01-foundations.md)
- [02-T1-set-it-up.md](02-T1-set-it-up.md)
- [03-T2-work-with-it.md](03-T2-work-with-it.md)
- [04a-T3-skills-subagents.md](04a-T3-skills-subagents.md)
- [04b-T3-hooks-mcp-plugins.md](04b-T3-hooks-mcp-plugins.md)
- [05a-T4-headless-ci.md](05a-T4-headless-ci.md)
- [05b-T4-otel-evals-golive.md](05b-T4-otel-evals-golive.md)
- [06-regulated-controls.md](06-regulated-controls.md)
- [10-practice-repo.md](10-practice-repo.md)
- [11-lab-T1.md](11-lab-T1.md)
- [12-lab-T2.md](12-lab-T2.md)
- [13-lab-T3.md](13-lab-T3.md)
- [14-lab-T4.md](14-lab-T4.md)
- [90-troubleshooting.md](90-troubleshooting.md)
- [91-glossary.md](91-glossary.md)
- [92-cheat-sheet.md](92-cheat-sheet.md)
- [99-unverified-notes.md](99-unverified-notes.md)
- [examples/README.md](examples/README.md)

# Claude Code Enablement — Instructor Guide

## What this guide is

This guide helps you deliver the Claude Code enablement curriculum.
Two sessions of 2 hours each. Four parts of about 1 hour each.
Each part can also run as a standalone 1-hour block.

The guide has two layers:

1. **Learn it yourself first.** Each module file has self-practice steps.
   Work through them before you teach. Do not teach a session until every check in that section passes.
2. **Then teach it.** Each module file has a minute-by-minute run sheet and facilitation tips.

The student module lives in `../students-module/`.
The canonical prompt reference is `../students-module/prompts.html`.
Do not duplicate that file — link to it.

---

## How to use this guide

1. Read `01-prep-timeline.md`. Follow the self-study plan before Session 1.
2. Read each module file in order. Complete the self-practice steps.
3. Build or verify the practice repo using `02-practice-lab-setup.md`.
4. The day before each session: re-read the module, re-run the commands, check for updates.
5. Run `claude update` before each session.

---

## File list

### Setup and reference

| File | Contents |
|------|----------|
| `00-index.md` | This file |
| `01-prep-timeline.md` | Self-study plan; per-session prep checklist |
| `02-practice-lab-setup.md` | How to build the practice repo |
| `90-troubleshooting-faq.md` | Common errors; attendee Q&A |
| `91-glossary.md` | All terms |
| `92-claude-code-facts.md` | Verified fact sheet |

### Session run sheets

| File | Session | Total length |
|------|---------|-------------|
| `10-s1-foundations-day-to-day.md` | Session 1 — Foundations & Day-to-day | 2 hours (2 × 60 min parts) |
| `11-s2-systems.md` | Session 2 — AI Systems for Work | 2 hours (2 × 60 min parts) |

### Examples

| File | Used in |
|------|---------|
| `examples/settings.json` | S1 Part A — permission baseline |
| `examples/managed-settings.json` | S1 Part A — managed settings |
| `examples/CLAUDE.md.sample` | S1 Part A — starter CLAUDE.md |
| `examples/hooks/block-secrets.sh` | S2 Part B — blocking hook |
| `examples/hooks/settings-hooks.json` | S2 Part B — hook config |
| `examples/subagents/security-reviewer.md` | S2 Part B — review subagent |
| `examples/skills/pipeline-triage/SKILL.md` | S1 Part B — pipeline triage skill |
| `examples/team-marketplace/` | S2 Part B — marketplace and plugin skeleton |
| `examples/ci/claude-review.yml` | S2 Part B — GitHub Actions workflow |
| `examples/ci/headless-review.sh` | S2 Part B — headless shell wrapper |
| `examples/otel/otel-env.sample` | Appendix — OTel environment variables |
| `examples/go-live-checklist.md` | Appendix — governance checklist |
| `examples/README.md` | All — source notes for JSON files |

---

## Legend

### `[CONFIRM: ...]`

Instructor must supply the actual value before the session — backend URL, MCP server, internal system name, etc.

### `UNVERIFIED`

Fact not confirmed in official docs. Do not teach until confirmed. See `92-claude-code-facts.md`.

### `[BACKEND: Claude plan | Bedrock | Vertex]`

Steps differ by backend. Confirm which backend attendees use before each session.

---

## Check docs the day before each session; run `claude update`

Claude Code changes frequently. The fact sheet in `92-claude-code-facts.md` was verified on 2026-11-06.
Always check the official docs before teaching.

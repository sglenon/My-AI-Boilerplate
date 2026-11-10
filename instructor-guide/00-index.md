# BetterHome Claude Code Enablement — Instructor Guide

## What this guide is

This guide helps Lars teach the BetterHome team to use Claude Code safely.
It covers four weekly sessions (T1–T4) and two before-T1 modules (Module 1.5 and an optional intro).

The guide has two layers:

1. **Learn it yourself first.** Each module file has a "Learn it yourself" section.
   Work through it before you teach. Do not teach a session until every "Check" in that section passes.
2. **Then teach it.** Each module file has a run sheet and lab instructions.
   Use the lab instructions as handouts for attendees.

## How to use this guide

1. Read `01-prep-timeline.md`. Follow the 10-day self-study plan before T1.
2. Read each module file in order. Complete the self-practice steps.
3. Build the practice repo using `02-practice-lab-setup.md`.
4. The day before each session: re-read the module, re-run the commands, check for updates.
5. Run `claude update` to get the latest Claude Code version before each session.

> **Check docs again the day before each session; run `claude update`.**

## File list

### Setup and reference

| File | Contents |
|------|----------|
| `00-index.md` | This file. What the guide is, how to use it. |
| `01-prep-timeline.md` | 10-day self-study plan. Per-session prep (1 week, 1 day, 1 hour before). |
| `02-practice-lab-setup.md` | How to build the practice repo on GitHub. |
| `90-troubleshooting-faq.md` | Common errors across all sessions. Attendee Q&A. |
| `91-glossary.md` | All terms used in the curriculum and guide. |
| `92-claude-code-facts.md` | Verified fact sheet. Commands, flags, file paths, config keys. |

### Session modules

| File | Session | Length |
|------|---------|--------|
| `10-module-1.5-connectors.md` | Module 1.5 — Enabling connectors (IT only) | 60 min |
| `11-intro-claude-code.md` | Optional intro — Intro to Claude Code | 90 min |
| `20-T1-set-it-up.md` | T1 — Set it up properly | 90 min |
| `21-T2-work-with-it.md` | T2 — Work with it well | 90 min |
| `22-T3-fit-your-stack.md` | T3 — Fit it to your stack | 90 min |
| `23-T4-scale-safely.md` | T4 — Scale it safely | 90 min |

### Examples

| File | Used in |
|------|---------|
| `examples/settings.json` | T1 — permission baseline |
| `examples/managed-settings.json` | Module 1.5, T1 — managed settings with MCP restrictions |
| `examples/CLAUDE.md.sample` | T1 — starter CLAUDE.md for practice repo |
| `examples/hooks/block-secrets.sh` | T3 — blocking hook |
| `examples/hooks/settings-hooks.json` | T3 — hook config |
| `examples/subagents/security-reviewer.md` | T3 — review subagent |
| `examples/skills/pipeline-triage/SKILL.md` | T3 — pipeline triage skill |
| `examples/betterhome-marketplace/` | T3, T4 — marketplace + plugin skeleton (plugin.json, skill, subagent, hook, evals) |
| `examples/ci/claude-review.yml` | T4 — GitHub Actions workflow |
| `examples/ci/headless-review.sh` | T4 — headless shell wrapper |
| `examples/otel/otel-env.sample` | T4 — OTel environment variables |
| `examples/go-live-checklist.md` | T4 — governance go-live checklist |
| `examples/README.md` | All — source notes for JSON files |

## Legend

### `[BACKEND: Claude plan | Bedrock | Vertex]`

Some steps are different depending on which backend BetterHome uses.
This is not decided yet. The guide shows all three options.
Choose the right one when the backend is confirmed.

### `UNVERIFIED — confirm in docs`

This mark means the guide could not confirm a fact from official documentation at writing time.
Do not teach anything marked UNVERIFIED until you have confirmed it yourself.
Add confirmed facts to your own notes.

The source fact sheet (`92-claude-code-facts.md`) also uses `UNVERIFIED` marks.

### `[CONFIRM: ...]`

Used in lab exercises where the attendee needs information not given in the exercise (host names, ticket IDs, etc.).

## Check docs again the day before each session; run `claude update`

Claude Code changes frequently. Commands, flags, and file paths can change between versions.
The fact sheet in `92-claude-code-facts.md` was verified on 2026-11-06.
Always check the official docs before teaching.

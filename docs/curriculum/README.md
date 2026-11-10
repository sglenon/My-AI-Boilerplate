# AI-Assisted Programming Curriculum

A guided 3-day hands-on course that builds on the three getting-started guides. Open `ai-assisted-programming-curriculum.html` in a browser — it is a self-contained document with a sidebar, module sections, and a schedule.

---

## Prerequisites

Work through these three guides first:

1. [docs/GETTING-STARTED.md](../GETTING-STARTED.md) — install Claude Code, start a session, run your first skill
2. [docs/CONCEPTS.md](../CONCEPTS.md) — understand CLAUDE.md, skills, subagents, hooks, and orchestration
3. [docs/SKILLS-CATALOG.md](../SKILLS-CATALOG.md) — browse all skills; identify generic vs project-specific ones

---

## Module Map

All paths below are repo-relative from the repository root.

| Module | Day | Duration | Repo file(s) | Learning Outcome | Lab template |
|--------|-----|----------|--------------|-----------------|--------------|
| M0 — Theory | 1 | 60 min | _(no repo file; instructor slides + live demo)_ | LO1: explain LLM + agent; catch one hallucination | 2-sentence explanation + hallucination note |
| M1 — Mental Model | 1 | 90 min | `study-and-documentation/system-overview/SKILL.md` | LO2: map unfamiliar codebase; correct ≥ 1 wrong claim | `docs/system-overview.md` with correction |
| M2 — System Prompt + Libraries | 1 | 90 min | `study-and-documentation/create-agents-md/SKILL.md`, `configurations/global-coding-rules/SKILL.md` | LO3: working AGENTS.md with verified build/test commands and ≥ 3 conventions | `AGENTS.md` in repo root |
| M3 — Your Own Skill | 2 | 150 min | `coding-skills/code-review/SKILL.md`, `coding-skills/pipeline-triage/SKILL.md`, `study-and-documentation/ticket-runbook/SKILL.md` | LO4: SKILL.md that runs and produces correct output on real input | Own `SKILL.md` + sample output |
| M4 — Single-Responsibility Agents | 2 | 90 min | `orchestration/core/.claude/agents/master.md`, `orchestration/core/.claude/agents/worker.md`, `orchestration/core/.claude/agents/commit.md`, `docs/curriculum/templates/agent.template.md` | LO5: minimal agent def wired into plan→implement→review loop | Agent `.md` file + dry-run log |
| M5 — Orchestration | 3 | 120 min | `orchestration/core/ORCHESTRATION_GUIDE.md`, `orchestration/core/CLAUDE.md` | _(no standalone LO; supports LO6)_ | Session log showing NEEDS FIXES cycle |
| M6 — Daily Dev Practice | 3 | 120 min | _(planted-bug PR prepared by instructor)_ | _(no standalone LO; supports LO6)_ | Bug file:line + clean branch |
| M7 — Capstone | 3 | 90 min | All prior + own SKILL.md | LO6: land scoped feature via full loop, green tests, /dw review pass | Branch + green test run + SKILL.md + review note |

---

## Templates

Starter files are in `docs/curriculum/templates/`:

| File | Purpose |
|------|---------|
| `SKILL.template.md` | SKILL.md frontmatter + numbered steps + Verify section |
| `agent.template.md` | Agent .md frontmatter + Does / Does-Not + Output Format |
| `AGENTS.template.md` | AGENTS.md project-context block + pointer to global coding rules |

---

## Open Items (To Decide)

The HTML contains a **To Decide** section with open items that must be resolved before the course runs: approved agent CLI, budget/keys, audience size, company data policy, sample repo, instructor, and IP stance on AI-generated code. See the `#to-decide` anchor in `ai-assisted-programming-curriculum.html`.

---

## Notes

- All paths in this document and in the HTML copy are **repo-relative** (from the repository root). No `~/` or absolute paths.
- **diffwarden** is an external skill. Install it separately before M5/M6/M7: see [github.com/jperocho/diffwarden](https://github.com/jperocho/diffwarden).
- **speckit** lives in `.claude/skills/speckit` (a local untracked skills directory); it is not committed to this repo. See `docs/SKILLS-CATALOG.md` for the full skill list.

# 10 — Practice Repo

The practice repo is a small Node.js project.
You use it in all four sessions.
IT or your instructor provides the GitHub URL.

---

## What it is

The practice repo contains:
- `src/calculator.js` — a calculator module
- `src/auth.js` — an authentication module
- `src/formatter.js` — a formatting module
- Test files for each module
- A `.env` file with dummy values (not real credentials)
- A `secrets/` folder with dummy files
- A `.claude/settings.json` with baseline permission rules
- A `CLAUDE.md` with build and test commands

It is non-production. The files exist so you can test deny rules, hooks, and review subagents.

---

## Step 1 — Clone the repo

[CONFIRM: practice repo URL]

```bash
git clone <URL-from-instructor>
cd betterhome-practice
```

---

## Step 2 — Install dependencies

```bash
npm install
```

---

## Step 3 — Confirm tests pass

```bash
npm test
```

Expected output:
```
PASS  src/calculator.test.js
PASS  src/auth.test.js
  5 passed
```

You must see exactly `5 passed`.
If you see a different number, tell your instructor before continuing.

---

## Step 4 — Confirm .env and secrets/ exist

```bash
ls -la .env
ls secrets/
```

Expected: `.env` exists. `secrets/` exists and contains files.

These files have dummy values only. They are there so you can test deny rules and hooks.

---

## You are ready when

- `npm test` shows `5 passed`.
- `.env` exists.
- `secrets/` exists.
- You can open the repo in Claude Code:
  ```bash
  claude
  ```
  And ask a read-only question without errors.

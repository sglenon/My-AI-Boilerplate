# 10 — Practice Repo

The practice repo is a small Node.js project used in exercises where you need a repo with known bugs, dummy credentials, and working tests.

Your instructor provides the GitHub URL.

[CONFIRM: practice repo URL from instructor]

---

## What it contains

- `src/calculator.js` — a calculator module
- `src/auth.js` — an authentication module with a planted bug
- `src/formatter.js` — a formatting module
- Test files for each module
- A `.env` file with dummy values (not real credentials)
- A `secrets/` folder with dummy files
- A `.claude/settings.json` with baseline permission rules
- A `CLAUDE.md` with build and test commands

It is non-production. The files exist so you can test deny rules, hooks, and review subagents without touching real data.

---

## Clone and set up

```bash
git clone [CONFIRM: URL from instructor]
cd [repo-folder]
npm install
```

---

## Confirm tests pass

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

## Confirm .env and secrets/ exist

```bash
ls -la .env
ls secrets/
```

Expected: `.env` exists. `secrets/` exists and contains files.
These files have dummy values only. They are there so you can test deny rules.

---

## Confirm Claude can open it

```bash
claude
```
```
> What files are in this folder?
```

Expected: Claude lists the files without errors.

---

## You are ready when

- `npm test` shows `5 passed`.
- `.env` exists.
- `secrets/` exists.
- Claude can answer a read-only question about the repo.

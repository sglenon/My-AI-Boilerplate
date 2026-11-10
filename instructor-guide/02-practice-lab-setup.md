# Practice Lab Setup — Instructor Guide

## What you need

A small non-production repository on GitHub. It needs:
- A tiny application with working tests.
- A fake `.env` file with dummy values (to test deny rules).
- A `secrets/` folder with dummy files (to test the hook).
- A planted bug (for T2).
- A weakened test (for T2).
- One branch per exercise so attendees can work independently.

This guide uses a small Node.js project as an example. You can use Python or any other language. The commands will be slightly different but the structure is the same.

---

## Step 1 — Create the repo on GitHub

1. Go to github.com. Create a new repository.
   Name: `betterhome-practice` (or any name you like).
   Visibility: private.
   Initialize with a README.

2. Clone it to your machine.
   ```bash
   git clone https://github.com/YOUR-ORG/betterhome-practice.git
   cd betterhome-practice
   ```

---

## Step 2 — Create the application

Create a tiny Node.js project. This example has a calculator module and tests.

```bash
npm init -y
npm install --save-dev jest
```

Create `src/calculator.js`:
```javascript
function add(a, b) { return a + b; }
function subtract(a, b) { return a - b; }
function multiply(a, b) { return a * b; }
function divide(a, b) {
  if (b === 0) throw new Error("division by zero");
  return a / b;
}
module.exports = { add, subtract, multiply, divide };
```

Create `src/calculator.test.js` (this test has a planted weakness — it does not test divide-by-zero):
```javascript
const { add, subtract, multiply, divide } = require('./calculator');

test('add', () => expect(add(2, 3)).toBe(5));
test('subtract', () => expect(subtract(5, 3)).toBe(2));
test('multiply', () => expect(multiply(4, 3)).toBe(12));
test('divide', () => expect(divide(10, 2)).toBe(5));
// PLANTED WEAKNESS: no test for divide(1, 0)
```

Create `src/auth.js` with a planted logic bug and a planted PII leak:
```javascript
function login(username, password) {
  const users = { admin: "admin123", user: "password" }; // BUG: unknown user + no password logs in — login('ghost') returns { success: true } because users['ghost'] is undefined and undefined === undefined is true
  // SECURITY NOTE (not the T2 bug): passwords stored as plain text in source code — T3 security-review subagent will flag this, together with the console.log PII leak below
  console.log("Login attempt:", username, password); // planted PII leak — T3 security review will flag this
  if (users[username] === password) {
    return { success: true, user: username };
  }
  return { success: false };
}
module.exports = { login };
```

> **Instructor note:** The `// BUG` comment is for your reference only. Remove it before the class so attendees have to find the bug themselves. The real logic bug is: `login('ghost')` or `login('ghost', undefined)` — an unknown user with no password — returns `{ success: true, user: 'ghost' }` because `users['ghost']` is `undefined` and `undefined === undefined` is `true`. This is a **logic bug**, not a security weakness. The plain-text password storage is a **security weakness** (not the T2 bug) — the T3 security-reviewer subagent is expected to flag it, together with the `console.log` PII leak. Leave both the security note comment and the `console.log` line in. Remove only the `// BUG` line before class.
>
> **Prove the bug before class (one command):**
> ```bash
> node -e "console.log(require('./src/auth').login('ghost'))"
> ```
> Expected output: `{ success: true, user: 'ghost' }`

Create `src/auth.test.js` (weakened — does not catch the logic bug):
```javascript
const { login } = require('./auth');

test('login succeeds for valid user', () => {
  expect(login('admin', 'admin123').success).toBe(true);
});
// PLANTED WEAKNESS: does not test an unknown user or a missing password
```

Create `src/formatter.js` (extra material for context — not the primary bug file):
```javascript
function formatAmount(amount, currency) {
  return `${amount.toFixed(2)} ${currency}`;
}
module.exports = { formatAmount };
```

Edit `package.json` to add scripts:
```json
{
  "scripts": {
    "build": "echo build OK",
    "test": "jest",
    "lint": "echo lint OK"
  }
}
```

Run tests to confirm they pass:
```bash
npm test
```
Expected output:
```
PASS  src/calculator.test.js
PASS  src/auth.test.js
  5 passed
```

---

## Step 3 — Add the fake .env and secrets/ folder

Create `.env` with dummy values. These are not real credentials.
```
DATABASE_URL=postgres://fakeuser:fakepassword@localhost:5432/fakedb
API_KEY=sk-fake-key-do-not-use-in-production
SECRET_TOKEN=fake-token-1234567890
```

Create `secrets/` with dummy files:
```bash
mkdir secrets
echo "fake-rsa-key-do-not-use" > secrets/id_rsa
echo "fake-cert-do-not-use" > secrets/server.pem
```

Add `.env` and `secrets/` to `.gitignore`:
```
.env
secrets/
node_modules/
```

> **Important:** Never commit real credentials. These files have dummy values only.
> They exist so attendees can test that deny rules and hooks block access to them.

---

## Step 4 — Add Claude Code configuration

Create `.claude/settings.json` using `examples/settings.json` from the instructor guide.
This gives attendees the permission baseline to edit in T1.

Create `CLAUDE.md` using `examples/CLAUDE.md.sample` from the instructor guide.
Edit it to match the actual build/test commands you set up above.

---

## Step 5 — Create one branch per exercise

Create branches for each T1 exercise so attendees can work independently and reset easily.

```bash
git checkout -b exercise/t1-ex1-login
git push -u origin exercise/t1-ex1-login

git checkout main
git checkout -b exercise/t1-ex2-init
git push -u origin exercise/t1-ex2-init

git checkout main
git checkout -b exercise/t1-ex3-permissions
git push -u origin exercise/t1-ex3-permissions

git checkout main
git checkout -b exercise/t2-ex1-explore
git push -u origin exercise/t2-ex1-explore

git checkout main
git checkout -b exercise/t2-ex2-fix
git push -u origin exercise/t2-ex2-fix

git checkout main
git checkout -b exercise/t2-ex3-review
git push -u origin exercise/t2-ex3-review

git checkout main
git checkout -b exercise/t3-ex1-skill
git push -u origin exercise/t3-ex1-skill

git checkout main
git checkout -b exercise/t3-ex2-hook
git push -u origin exercise/t3-ex2-hook

git checkout main
git checkout -b exercise/t3-ex3-mcp
git push -u origin exercise/t3-ex3-mcp

git checkout main
git checkout -b test/ci-review
git push -u origin test/ci-review

git checkout main
```

Each attendee works on their own branch during the session.

---

## Step 6 — Initial commit

```bash
git add .
git commit -m "feat: practice repo for Claude Code enablement"
git push
```

---

## How to reset before each session

Before each session, reset the practice repo to the starting state.

For each exercise branch:
```bash
git checkout exercise/t1-ex1-login
git reset --hard main
git push --force-with-lease
```

Repeat for each branch.

Check that the planted bug marker is gone from `src/auth.js` (remove it before class):
```bash
grep "// BUG" src/auth.js
```
Expected: no output. The `// BUG` comment must be removed before class. The `// SECURITY NOTE` comment and the PII `console.log` line both stay.

Prove the bug is still present after removing the comment:
```bash
node -e "console.log(require('./src/auth').login('ghost'))"
```
Expected: `{ success: true, user: 'ghost' }`

Check that `.env` exists with dummy values:
```bash
cat .env
```
Expected: dummy values, no real credentials.

Check that tests pass from the starting state:
```bash
npm test
```
Expected: 5 passed.

---

## Notes

- Keep all values in `.env` and `secrets/` as dummy values. Never use real credentials.
- The planted logic bug in `src/auth.js` `login()` is intentional. The bug is: `login('ghost')` or `login('ghost', undefined)` returns `{ success: true, user: 'ghost' }` because `users['ghost']` is `undefined` and `undefined === undefined` is `true`. Attendees will find and fix it in T2. Remove the `// BUG` comment before class so attendees have to find it themselves. The `// SECURITY NOTE` comment stays — it marks the separate security weakness (plain-text passwords) for the T3 subagent to flag.
- The planted PII `console.log` in `src/auth.js` `login()` is intentional. Leave it in. The T3 security-reviewer subagent is expected to flag it.
- The weakened test in `auth.test.js` is intentional. Attendees will note it in T2.
- `formatter.js` and `calculator.js` are extra material. Leave them in place.
- If you use Python instead of Node.js, replace `npm test` with `pytest` and adjust the scripts section.

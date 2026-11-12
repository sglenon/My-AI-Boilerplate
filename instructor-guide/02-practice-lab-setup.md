# Practice Lab Setup — Instructor Guide

## What you need

A small non-production repository on GitHub that attendees can use for exercises.
It needs:
- A tiny application with working tests.
- A planted bug in `src/auth.js` (for S1 Part B exploration).
- A dummy `.env` and `secrets/` folder (to test deny rules).
- A `src/calculator.js` module (starting point for the calculator demo if attendees prefer to explore a pre-built version).
- One branch per exercise so attendees can reset easily.

This guide uses a small Node.js project. You can use Python or any other language — adjust commands as needed.

---

## Step 1 — Create the repo on GitHub

1. Create a new private repository. Name: `practice-claude-code` (or any name you like).
2. Clone it:
   ```bash
   git clone https://github.com/YOUR-ORG/practice-claude-code.git
   cd practice-claude-code
   ```

---

## Step 2 — Create the application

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

Create `src/calculator.test.js` (planted weakness — no test for divide-by-zero):
```javascript
const { add, subtract, multiply, divide } = require('./calculator');
test('add', () => expect(add(2, 3)).toBe(5));
test('subtract', () => expect(subtract(5, 3)).toBe(2));
test('multiply', () => expect(multiply(4, 3)).toBe(12));
test('divide', () => expect(divide(10, 2)).toBe(5));
// PLANTED WEAKNESS: no test for divide(1, 0)
```

Create `src/auth.js` with a planted logic bug:
```javascript
function login(username, password) {
  const users = { admin: "admin123", user: "password" };
  // SECURITY NOTE: passwords stored as plain text — the review subagent will flag this
  console.log("Login attempt:", username, password); // planted PII leak — review subagent flags this
  if (users[username] === password) {
    return { success: true, user: username };
  }
  return { success: false };
}
// BUG: login('ghost') or login('ghost', undefined) returns { success: true, user: 'ghost' }
// because users['ghost'] is undefined and undefined === undefined is true
// Remove the BUG comment before class. Leave the SECURITY NOTE and console.log.
module.exports = { login };
```

> **Instructor note:** Remove the `// BUG` comment before class. Leave the `// SECURITY NOTE` and the `console.log` PII leak. Attendees find the bug themselves during S1 Part B exploration.
>
> Prove the bug before class:
> ```bash
> node -e "console.log(require('./src/auth').login('ghost'))"
> ```
> Expected: `{ success: true, user: 'ghost' }`

Create `src/auth.test.js` (weakened — does not catch the logic bug):
```javascript
const { login } = require('./auth');
test('login succeeds for valid user', () => {
  expect(login('admin', 'admin123').success).toBe(true);
});
// PLANTED WEAKNESS: does not test an unknown user or missing password
```

Create `src/formatter.js` (extra context material):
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

Run tests:
```bash
npm test
```
Expected: `5 passed`.

---

## Step 3 — Add dummy .env and secrets/

```bash
cat > .env << 'EOF'
DATABASE_URL=postgres://fakeuser:fakepassword@localhost:5432/fakedb
API_KEY=sk-fake-key-do-not-use-in-production
SECRET_TOKEN=fake-token-1234567890
EOF

mkdir secrets
echo "fake-rsa-key-do-not-use" > secrets/id_rsa
echo "fake-cert-do-not-use" > secrets/server.pem

cat >> .gitignore << 'EOF'
.env
secrets/
node_modules/
EOF
```

> Never commit real credentials. These files have dummy values only.

---

## Step 4 — Add Claude Code configuration

Create `.claude/settings.json` using `examples/settings.json` from the instructor guide.

Create `CLAUDE.md` using `examples/CLAUDE.md.sample` from the instructor guide.
Edit to match the actual build/test commands you set up above.

---

## Step 5 — Install skills in the practice repo

For the exercises to work, copy the required skills into the practice repo.

```bash
mkdir -p .claude/skills

# Pipeline triage skill
cp -r ../../coding-skills/pipeline-triage .claude/skills/

# EOD updates skill
cp -r ../../study-and-documentation/eod-updates .claude/skills/

# System overview skill (knowledge base)
cp -r ../../study-and-documentation/system-overview .claude/skills/
```

[CONFIRM: adjust paths to match your actual checkout location]

Test each skill:
```bash
claude
```
```
> /pipeline-triage
> /eod-updates
> /system-overview
```

---

## Step 6 — Create exercise branches

```bash
for branch in s1-ex1-setup s1-ex2-kb s1-ex3-calc s1-ex4-review s2-ex5-admin s2-ex6-mcp s2-ex7-agents; do
  git checkout -b exercise/$branch main
  git push -u origin exercise/$branch
  git checkout main
done
```

---

## Step 7 — Initial commit

```bash
git add .
git commit -m "feat: practice repo for Claude Code enablement"
git push
```

---

## How to reset before each session

Before each session, reset exercise branches to their starting state:

```bash
for branch in s1-ex1-setup s1-ex2-kb s1-ex3-calc s1-ex4-review s2-ex5-admin s2-ex6-mcp s2-ex7-agents; do
  git checkout exercise/$branch
  git reset --hard main
  git push --force-with-lease
done
git checkout main
```

Remove the `// BUG` comment from `src/auth.js` before class:
```bash
grep "// BUG" src/auth.js
```
Expected: no output. The `// SECURITY NOTE` comment and the `console.log` stay.

Prove the bug is still there:
```bash
node -e "console.log(require('./src/auth').login('ghost'))"
```
Expected: `{ success: true, user: 'ghost' }`

Confirm tests pass:
```bash
npm test
```
Expected: `5 passed`.

---

## Notes

- Keep all `.env` and `secrets/` values as dummy values. Never use real credentials.
- The planted logic bug in `src/auth.js` is for S1 Part B exploration. Attendees find and fix it. Remove the `// BUG` comment before class.
- The planted PII `console.log` is for the review subagent to find in S2 Part B. Leave it in.
- The weakened test in `auth.test.js` is intentional. It demonstrates that a passing test suite does not prove correctness.
- If you use Python instead of Node.js, replace `npm test` with `pytest` and adjust scripts accordingly.

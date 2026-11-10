# 12 — Lab: T2 — Work with It Well

Work through the three exercises below. Use the practice repo.

---

## Exercise 1 — Explore and correct

1. Open the practice repo:
   ```bash
   cd practice-repo
   claude
   ```
2. Ask Claude to describe the `auth` module. Tell it not to edit anything:
   ```
   > Describe what the auth module does. Do not edit any files.
   ```
3. Read the actual file Claude describes. Find one claim that is wrong or incomplete.
4. Write the correction in a note (plain text file or paper). Example format:
   ```
   Claude said: "..."
   Actual: "..."
   ```

**Done when:** You have a written correction for at least one wrong claim. The note names a specific file or function Claude described wrongly.

---

## Exercise 2 — Plan, implement, and test

1. Open `src/auth.js` and read the `login()` function carefully.
   Look for a case where the function might behave in an unexpected way.
   Or ask Claude to describe the function:
   ```
   > Read src/auth.js. Describe what the login() function does in all cases. Do not fix anything yet.
   ```

2. Enter plan mode and plan a fix:
   ```
   > /plan Fix the bug in the login function
   ```

3. Review the plan. If it looks wrong, correct Claude before approving.

4. Approve the plan. Let Claude implement the fix.

5. Add a new test before running the full suite. Ask Claude:
   ```
   > Add a test to src/auth.test.js that checks an edge case for the login function.
   ```

6. Run the full test suite:
   ```bash
   npm test
   ```
   The whole suite must pass after the fix. If a test still fails, do not weaken the test — debug the fix.

7. Ask Claude to commit:
   ```
   > Create a commit for these changes
   ```

**Done when:** Your new test fails on the unfixed code and passes after your fix. The whole suite passes. The fix commit exists in `git log`.

---

## Exercise 3 — Review before merge

1. Review the diff from Exercise 2:
   ```
   > /review
   ```
   Or:
   ```
   > /diff
   ```

2. Read all findings. Find at least one that you want to act on.

3. Ask Claude to fix the finding, or note it as a comment:
   ```
   > The review found [describe the finding]. Fix it.
   ```

4. Run tests again to confirm nothing broke:
   ```bash
   npm test
   ```

5. Write one review note. Example format:
   ```
   Review finding: [what the finding was]
   Action: [what you did about it]
   ```

**Done when:** You have a review note with one finding and what you did about it.

---

## Check yourself

- Exercise 1: your note names a specific file or function that Claude described wrongly.
- Exercise 2: your new test fails on the unfixed code and passes after the fix. The whole suite passes. The fix commit is in `git log`.
- Exercise 3: your review note names a file and line, and says what action you took.

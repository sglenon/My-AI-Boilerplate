---
name: your-skill-name-in-kebab-case
description: What this skill does and when to invoke it. 1–2 sentences.
  The routing agent reads this to decide when to use the skill. Be precise.
---

## Step 1 — [Action verb + object]

[Concrete instruction. What to read, what to do, what to produce. 1–2 sentences.]

If `$ARGUMENTS` is provided, use it as [describe how arguments are consumed].

## Step 2 — [Action verb + object]

[Concrete instruction. Reference exact file paths, command names, or output
formats. Never invent commands or paths that do not exist in the target repo.]

## Step 3 — [Action verb + object]

[Concrete instruction. Keep each step to one responsibility.]

## Step 4 — Produce output

Format output as:

```
[FIELD1] — [value]
[FIELD2] — [value]
Fix: [one-sentence concrete action, not "investigate" or "check"]
```

## Verify

Output is correct when [specific, checkable condition — e.g., "every item in the
input appears in exactly one output group and each Fix is a concrete action"].

No secrets, API keys, tokens, passwords, or customer PII appear anywhere in the
skill steps or output.

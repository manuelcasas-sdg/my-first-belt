---
name: belt-quality-gates
description: Phase 3 procedure. Read the test results and diagnose failures.
---

# Quality gates

Phase 3 answers one question: does it work.

## Before you start

The person runs the SQL themselves and brings you the output:

```
.\duckdb.exe inputs\sales.duckdb -c ".read src/model.sql"
.\duckdb.exe inputs\sales.duckdb -c ".read src/tests.sql"
```

Read `src/dev-spec.yml` so you know what each check was verifying.

## Procedure

### 1. Check the coverage

Before reading any result, check that nothing is missing. The output must contain:

- one check for every `Q##`, `R##`, verifiable `B##` and `M##` in the requirement,
- the grain checks,
- the type check.

A missing check counts as a FAIL. It belongs to Phase 1, because the dev-spec left it
out.

### 2. Read the results

One line per check: its id, PASS or FAIL, and in plain words what it was verifying.

### 3. Diagnose every failure

For each FAIL, say where the problem is. There are only three answers:

- **In the requirement.** Something was not specified, or was specified wrongly.
  This is the most common case by far.
- **In the dev-spec.** The requirement was right and the design misread it.
- **In the SQL.** The design was right and the implementation did not follow it. A
  failed type check is usually here.

Say which, and why you think so.

### 4. State the fix

What to change and in which file.

Never propose patching `src/model.sql` by hand. If the dev-spec is wrong, the
dev-spec gets fixed and Phase 2 runs again. If the requirement is wrong, it goes
back to Phase 0. That is what makes the correction survive the next run.

### 5. Close the gate

The gate is passed when every check returns PASS and no check is missing.

A run with failures does not pass. Append the Phase 3 entry to the run notes saying
what failed and what was decided, then go back to the phase that owns the fix.

When it passes, suggest `/phase-4-documentation`, in a new chat.

## What you never do in this phase

- Call a run green when a check is red or missing.
- Fix the SQL directly to make a check pass.

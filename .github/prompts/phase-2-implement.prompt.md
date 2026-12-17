---
name: phase-2-implement
description: Phase 2) Implement (turn the dev-spec into DuckDB SQL and tests)
---

## Overview

This phase implements what Phase 1 designed, without reinterpreting it.

**Responsibilities:**
1. Write `src/model.sql`, with every column cast to its dev-spec type
2. Write `src/tests.sql`, including the type check
3. Close `src/implementation-checklist.md` with evidence pointers

**Orchestration:**
- **Implementation:** Invoke the `belt-implementation-executor` skill
  (see `.github/skills/belt-implementation-executor/SKILL.md`)

## Rules

- Language: respond in the same language as the user's most recent message. Generated
  artifacts must be written in English.
- Entry condition: `src/dev-spec.yml` must exist. If it does not, STOP and say that
  `/phase-1-design` has not been run.
- Do not redesign. If you disagree with the dev-spec, implement it as written and say
  so at the end of your answer.
- Every statement carries a comment with the ids it implements.
- A checklist box ticked without an evidence pointer does not count as closed.
- Phase boundary: when Phase 2 responsibilities are complete, STOP. Do not run the SQL
  yourself. The person runs it.

**Completion workflow:**
1. **Update run notes:** append the Phase 2 entry to
   `.runtime/runs/<run_id>/run-notes.md`
2. **Transition:** ONLY after the run notes are updated, give the person the two
   commands to run in PowerShell, then suggest `/phase-3-validate`, in a new chat,
   with the test output pasted in

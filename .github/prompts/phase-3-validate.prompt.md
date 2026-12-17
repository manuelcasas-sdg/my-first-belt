---
name: phase-3-validate
description: Phase 3) Validate (read the test results and diagnose failures)
---

## Overview

This phase answers one question: does it work.

**Responsibilities:**
1. Check that every id in the requirement has a check in the output
2. Read the output of `src/tests.sql`
3. Diagnose every failure and say which phase owns the fix

**Orchestration:**
- **Validation:** Invoke the `belt-quality-gates` skill
  (see `.github/skills/belt-quality-gates/SKILL.md`)

## Rules

- Language: respond in the same language as the user's most recent message. Generated
  artifacts must be written in English.
- Entry condition: the person must provide the output of the tests. Ask for it if it
  is not in the conversation.
- Never propose patching `src/model.sql` by hand to make a check pass. Fix the phase
  that owns the problem and run forward again.
- A run with any FAIL, or any missing check, does not pass the gate.
- Phase boundary: when Phase 3 responsibilities are complete, STOP.

**Completion workflow:**
1. **Update run notes:** append the Phase 3 entry to
   `.runtime/runs/<run_id>/run-notes.md`
2. **Transition:** ONLY if every check passed, suggest the next command:
   `/phase-4-documentation`, in a new chat

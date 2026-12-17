---
name: phase-1-design
description: Phase 1) Design (turn the validated requirement into a dev-spec and a checklist)
---

## Overview

This phase produces the design contract between the requirement and the implementation.

**Responsibilities:**
1. Decide the grain of every result table
2. Write `src/dev-spec.yml`
3. Write `src/implementation-checklist.md`

**Orchestration:**
- **Design:** Invoke the `belt-dev-spec-generator` skill
  (see `.github/skills/belt-dev-spec-generator/SKILL.md`)

## Rules

- Language: respond in the same language as the user's most recent message. Generated
  artifacts must be written in English.
- Entry condition: Phase 0 must show a passed gate in the run notes. If it does not,
  STOP and say so.
- Do not write SQL in this phase, not even as an example.
- Every column carries `implements`. A column that implements nothing does not go in.
- If the requirement left a decision open, STOP and ask. Do not decide it yourself.
- Phase boundary: when Phase 1 responsibilities are complete, STOP.

**Completion workflow:**
1. **Update run notes:** append the Phase 1 entry to
   `.runtime/runs/<run_id>/run-notes.md`
2. **Transition:** ONLY after the run notes are updated, suggest the next command:
   `/phase-2-implement`, in a new chat

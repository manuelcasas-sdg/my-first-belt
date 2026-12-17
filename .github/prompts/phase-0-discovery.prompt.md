---
name: phase-0-discovery
description: Phase 0) Discovery (validate the business requirements, scan source metadata, open the run)
---

## Overview

This phase orchestrates discovery intake following the approved workflow methodology.

**Responsibilities:**
1. Validate `inputs/business-requirements.md` against the schema
2. Scan the source metadata of `inputs/sales.duckdb`
3. Open the run context and prepare inputs for Phase 1 (Design)

**Orchestration:**
- **Discovery:** Invoke the `belt-discovery-intake` skill
  (see `.github/skills/belt-discovery-intake/SKILL.md`)

## Rules

- Language: respond in the same language as the user's most recent message. Generated
  artifacts must be written in English.
- You do not write the requirement. The person writes it. You validate it.
- Validate `inputs/business-requirements.md` only. `inputs/brief.md` is background.
- Critical blockers admit no waiver. If one fails, the gate is not passed, and you say
  which one and stop.
- Phase boundary: when Phase 0 responsibilities are complete, STOP. Do not proceed to
  Phase 1 unless the user explicitly asks to continue.
- Run-notes timestamps: never invent `YYYY-MM-DD HH:MM`. Obtain a real timestamp by
  executing a system command (UTC preferred).
- Off-path logging: capture deviations and waivers in
  `.runtime/runs/<run_id>/run-notes.md`.
- Do not design anything in this phase. No tables, no columns, no SQL.

**Completion workflow:**
1. **Update run notes:** log the discovery process and outcomes in
   `.runtime/runs/<run_id>/run-notes.md`
2. **Transition:** ONLY if the gate passed and the run notes are updated, suggest the
   next command: `/phase-1-design`, in a new chat

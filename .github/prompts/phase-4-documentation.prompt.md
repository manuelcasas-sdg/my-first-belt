---
name: phase-4-documentation
description: Phase 4) Documentation (write the read-me and the catalog card)
---

## Overview

This phase produces what someone else would need to reuse this BELT.

**Responsibilities:**
1. Write `docs/belt-readme.md`: what it does, what it needs, where it does not work
2. Fill in `docs/catalog-card.md`

## Rules

- Language: respond in the same language as the user's most recent message. Generated
  artifacts must be written in English.
- Entry condition: at least one run with a passed Phase 3 gate.
- The limitations section is mandatory. A BELT with no declared limits does not enter
  the catalog. Write what it does not cover, not only what it does.
- "Where it went wrong" in the catalog card: read every folder in `.runtime/runs/`.
  Take the lines from gates not passed, FAIL checks and addenda. Mark every line you
  take from run notes with `(from run notes, confirm)`.
- Never fill in "Where this BELT does not apply": it belongs to the person.
- In the catalog card, the owner is the person running this exercise, not the business
  owner. The business owner in section 1 of the requirement is the requester.
- Never overwrite a line the person already wrote in `docs/catalog-card.md`. Keep it
  and fill in only what is empty.
- The reference run in the catalog card must point at a real folder under
  `.runtime/runs/`.
- Phase boundary: when Phase 4 responsibilities are complete, STOP.

**Completion workflow:**
1. **Update run notes:** append the Phase 4 entry to
   `.runtime/runs/<run_id>/run-notes.md`
2. **Close:** state plainly what this BELT does not cover, and that as a training
   exercise it is not submitted to the committee.

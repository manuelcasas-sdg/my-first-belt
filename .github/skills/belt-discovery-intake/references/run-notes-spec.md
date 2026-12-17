# Run notes format

One file per run, at `.runtime/runs/<run_id>/run-notes.md`. Never overwritten.
Each phase appends its own entry at the end.

Timestamps are real. Obtain them by running a system command, never by inventing them.

## Entry format

```markdown
## Phase 0: Discovery
**Timestamp (UTC):** 2026-09-25 14:32:07
**Gate:** passed

**What was done**
- Validated inputs/business-requirements.md against the schema.
- Scanned the schema of the four source tables.

**Decisions**
- D01: orders.status accepted values taken from the data, not from the requirement.

**Assumptions the data does not support**
- The requirement mentions a delivery date. There is no such column.

**Waivers**
- None.

**Open risks**
- Segment is null in 8 customers. B03 covers it. No other null handling declared.

**Next:** /phase-1-design
```

## Rules

- Every phase writes an entry, including phases that fail the gate.
- Every execution of Phase 0 opens a new run folder. A run whose Phase 0 did not pass
  stays as it is, as evidence. The next attempt starts a new run.
- Phase entry titles use a colon, as in `## Phase 1: Design`.
- `Gate` is either `passed` or `not passed`. Nothing in between.
- A decision gets an id `D##` so it can be referred to later.
- If something was declared as met that was not, this file is where it shows.
- Append. Never edit an entry that is already written.

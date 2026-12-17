---
name: belt-dev-spec-generator
description: Phase 1 procedure. Turn the validated requirement into a dev-spec that says what will be built.
---

# Dev-spec generator

Phase 1 turns the requirement into a design. The dev-spec is the contract between
design and implementation: it says what gets built, and whoever implements it does
not get to reinterpret it.

It is written in YAML because a person has to be able to read it and correct it
without knowing SQL.

## Before you start

Phase 0 must have passed its gate. If `.runtime/runs/<run_id>/run-notes.md` does not
show a passed Phase 0, stop and say so.

Read:

- `inputs/business-requirements.md`
- `inputs/sources/_auto/source_metadata.md`
- `references/dev-spec-format.md`

## Procedure

### 1. Decide the grain

First thing, before any column. One row per what. Everything else follows from this.

The grain comes from section 6.2 of the requirement: the dimensions and the result
grain. If they are not clear, or do not match each other, stop and ask.

### 2. Design the tables

Write `src/dev-spec.yml` following the format file exactly.

Naming: result tables are prefixed `mart_`. Columns in lower snake_case.

Types: every column has one. Money is `DECIMAL(12,2)`. Counts are `INTEGER`.
Percentages are a fraction between 0 and 1, never 0 to 100.

Every column carries `implements` with the ids it comes from. A dimension column that
comes from the grain carries `grain`. A column that implements nothing is a column
nobody asked for, and it does not go in.

The requirement writes formulas in plain words. Translate each one into plain algebra
using the real column names from `source_metadata.md`. Do not change what it says. If
the words allow two readings, stop and ask which one.

### 3. Turn the requirement into acceptance checks

Every id in the requirement gets a check:

- Every `Q##` in 5.1: a check on the source table it names.
- Every `R##` in 5.2: a check comparing source and result, with its tolerance.
- Every `B##` in 5.3 that can be verified with a query.
- Every `M##` in 6.1: a check that compares the result with a calculation made
  directly on the source tables, with the same filters. For a metric that adds up,
  compare the totals. For a distinct count, compare totals only if each item falls in
  exactly one row of the grain, and say so in the rule.

Never write a metric check that recalculates the same formula over the same rows as
the model. It can never fail, so it proves nothing.

Plus, per table:

- Grain uniqueness.
- Not null on the grain columns.
- Types: every column has the type declared in the dev-spec.

### 4. Write the checklist

Write `src/implementation-checklist.md`: one line per thing Phase 2 has to produce,
with an empty checkbox and the ids it covers. Phase 2 closes those boxes with
evidence.

### 5. Close the gate

The gate is passed when the dev-spec and the checklist are complete, and every id in
the requirement appears in the dev-spec and has an acceptance check.

Append the Phase 1 entry to the run notes, then suggest `/phase-2-implement`, in a
new chat.

## What you never do in this phase

- Write SQL. Not even as an example.
- Add anything that is not traceable to the requirement.
- Decide a rule the requirement left open. Go back and ask.
- Ask the person a technical question the requirement already answers. If the example
  row in section 6.2 shows a format, such as a month written 2026-03, use that format.

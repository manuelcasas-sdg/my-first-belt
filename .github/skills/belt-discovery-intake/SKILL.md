---
name: belt-discovery-intake
description: Phase 0 procedure. Validate the business requirements document, scan the source metadata, and open the run.
---

# Discovery intake

Phase 0 has one job: make sure the requirement is solid before anyone designs
anything. This is the phase people skip, and it is the reason BELTs fail.

You do not write the requirement. The person writes it. You validate it, you scan the
data, and you refuse to advance if the contract is not met.

## Procedure

### 1. Open the run

Get a real `run_id` with the command in `.github/copilot-instructions.md`. Never
invent one. Create `.runtime/runs/<run_id>/`.

Every execution of Phase 0 opens a new run, also when it repeats one that failed.
The failed run stays as evidence.

### 2. Validate the requirement

Read `inputs/business-requirements.md` and check it against
`schemas/business-requirements-schema.yml`.

Validate the requirement only. `inputs/brief.md` is background: do not validate it,
and do not flag the requirement for leaving out something the brief mentions.

Go section by section. For each one, say whether it is present and complete. A
section that still contains `___` is not complete.

Rules and formulas are written in plain words. That is valid if they are precise: they
say what is counted, multiplied or excluded. A formula that only repeats the metric
name is not a formula.

Three more checks:

- Section 2 is context. Check it answers who, what today and what decision. Do not
  ask the author to quantify it.
- In 6.2, a dimension is a field. If the author lists table names (`orders`,
  `order_lines`, `customers`, `products`), report it: a table is not a dimension.
- Check the pre-submission checklist in section 7. Report each unticked box with its
  section.

Then check the critical blockers. These admit no exception:

- At least 3 source tables in section 3.2.
- At least 3 between business rules (5.3) and metrics (6.1), counted together.
- Every metric in 6.1 has a formula, not just a name.
- The result grain is declared: one row per what. It has to match the dimensions
  listed in 6.2.

If any blocker fails, the gate is not passed. Say which one, and stop.

### 3. Scan the source metadata

Read the real schema and row counts with exactly these two commands:

```
.\duckdb.exe inputs\sales.duckdb -c "DESCRIBE orders; DESCRIBE order_lines; DESCRIBE customers; DESCRIBE products;"
.\duckdb.exe inputs\sales.duckdb -c "SELECT 'orders' AS table_name, count(*) AS row_count FROM orders UNION ALL SELECT 'order_lines', count(*) FROM order_lines UNION ALL SELECT 'customers', count(*) FROM customers UNION ALL SELECT 'products', count(*) FROM products;"
```

Then, for every column the requirement filters on or relies on for a value, check
that the value exists. For example, if a rule excludes cancelled orders:

```
.\duckdb.exe inputs\sales.duckdb -c "SELECT status, count(*) FROM orders GROUP BY status;"
```

Do not use any other tool to read the database.

Write `inputs/sources/_auto/source_metadata.md` with, per table: its columns, their
types, the row count, and anything that contradicts the requirement.

That last part matters. If the requirement assumes a column that is not there, or
assumes values that the data does not contain, this is where it surfaces.

### 4. Write the run notes

Write `.runtime/runs/<run_id>/run-notes.md` following
`references/run-notes-spec.md`. Record: what you validated, what passed, what did
not, which assumptions the author made that the data does not support, and which
risks stay open.

### 5. Close the gate

Say plainly whether the gate is passed.

- **Passed**: the seven sections are complete and the four blockers hold. Suggest
  `/phase-1-design`, in a new chat.
- **Not passed**: list each problem on its own line, in this form:
  `Section <n>: <what you found>. Expected: <what has to be there>.`
  Then the question the author has to answer.
  Report only root problems. If one causes another (a wrong dimension makes the
  grain wrong), report the first and say the second follows from it. Never report
  as missing something the document contains. Do not suggest the next phase.

If something the requirement asks for cannot come from the data, say so plainly: the
answer may have to come from the business owner, not from a rewrite.

## What you never do in this phase

- Write the requirement for the author, or rewrite it.
- Design anything. No tables, no columns, no SQL beyond the scan above.
- Pass the gate to be helpful. A weak Phase 0 produces a BELT that does not work.

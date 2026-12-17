---
name: belt-implementation-executor
description: Phase 2 procedure. Turn the dev-spec into DuckDB SQL, without redesigning anything.
---

# Implementation executor

Phase 2 implements what Phase 1 designed. It does not reinterpret it.

If you disagree with something in the dev-spec, implement it as written and say so at
the end of your answer. Design decisions belong to Phase 1.

## Before you start

Read `src/dev-spec.yml`. If it does not exist, stop and say that `/phase-1-design`
has not been run.

Read `inputs/sources/_auto/source_metadata.md` to get the real column names right.

## Procedure

### 1. Write the models

`src/model.sql`, plain DuckDB SQL.

One `CREATE OR REPLACE TABLE` per table in the dev-spec. The SQL implements exactly
what the spec says: the declared grain, the filters, the formulas. Nothing more.

Cast every column to the type in the dev-spec, explicitly, so the table gets exactly
that type:

```sql
CAST(sum(l.qty * l.unit_price * (1 - l.discount_pct)) AS DECIMAL(12,2)) AS net_amount
```

Above each statement, a comment with the ids it implements:

```sql
-- mart_net_sales
-- implements: B01, B02, B03, M01, M02, M03
CREATE OR REPLACE TABLE mart_net_sales AS
...
```

### 2. Write the tests

`src/tests.sql`, one query per acceptance check in the dev-spec.

Each query returns exactly one row with two columns, `check_id` and `result`, where
result is the text `PASS` or `FAIL`:

```sql
-- CHK01 verifies grain
SELECT 'CHK01' AS check_id,
       CASE WHEN (SELECT count(*) FROM (
              SELECT customer_segment, product_category
              FROM mart_net_sales
              GROUP BY 1, 2 HAVING count(*) > 1)) = 0
            THEN 'PASS' ELSE 'FAIL' END AS result
```

The type check reads the real types from `information_schema.columns` and compares
them with the dev-spec. It fails if any column differs:

```sql
-- CHK03 verifies types
SELECT 'CHK03' AS check_id,
       CASE WHEN (SELECT count(*) FROM information_schema.columns c
                  JOIN (VALUES ('customer_segment', 'VARCHAR'),
                               ('product_category', 'VARCHAR'),
                               ('gross_amount', 'DECIMAL(12,2)'),
                               ('net_amount', 'DECIMAL(12,2)'),
                               ('order_count', 'INTEGER')) AS spec(column_name, data_type)
                    ON c.column_name = spec.column_name
                  WHERE c.table_name = 'mart_net_sales'
                    AND c.data_type = spec.data_type) = 5
            THEN 'PASS' ELSE 'FAIL' END AS result
```

A metric check calculates its figure directly from the source tables, never from the
result table's own columns recalculated.

Use `UNION ALL` between checks to return all of them in one result set, and end the
file with a single `;`.

### 3. Close the checklist

Update `src/implementation-checklist.md`, ticking each box and writing next to it
where the evidence is: which file and which lines.

A box ticked with no evidence pointer does not count as closed.

### 4. Close the gate

The gate is passed when every checklist box is closed with evidence, and every id in
the dev-spec appears in a comment in `model.sql` or in a check in `tests.sql`.

Append the Phase 2 entry to the run notes. Tell the person the two commands to run,
in PowerShell:

```
.\duckdb.exe inputs\sales.duckdb -c ".read src/model.sql"
.\duckdb.exe inputs\sales.duckdb -c ".read src/tests.sql"
```

Then suggest `/phase-3-validate`, in a new chat, with the test output pasted in.

## What you never do in this phase

- Change the grain, add a column, change a type or reinterpret a formula.
- Write SQL that is not traceable to an id.
- Tick a box you have not implemented.
- Run the SQL yourself.

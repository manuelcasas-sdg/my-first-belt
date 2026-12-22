# Monthly Net Sales by Country BELT

## Purpose

This BELT builds a repeatable monthly sales view for Laura Méndez, Commercial Director.
It produces net sales and order counts for each country and month from the local
`inputs/sales.duckdb` database.

It replaces a manual spreadsheet process with a result table that is generated and
checked against the documented business rules.

## Inputs

The BELT uses only these source tables:

- `orders`: `order_id`, `customer_id`, `order_date`, `status`
- `order_lines`: `order_id`, `line_number`, `qty`, `unit_price`, `discount_pct`
- `customers`: `customer_id`, `country`

The contract is `inputs/business-requirements.md`. Do not add fields or metrics that
are not in the contract.

## Output

The result table is `mart_net_sales`. One row exists for each country and month:

- `country`: country from `customers.country`
- `month`: month derived from `orders.order_date`, in `YYYY-MM` format
- `net_sales`: discounted line sales summed for non-cancelled orders
- `order_count`: distinct non-cancelled orders in the country and month

Cancelled orders are excluded from both metrics. Net sales are calculated for each
line as:

`qty * unit_price * (1 - discount_pct)`

The line values are summed to produce `net_sales`.

## Requirements

- Windows PowerShell
- The repository-local `duckdb.exe`
- `inputs/sales.duckdb`
- A completed business requirement
- The Phase 2 and Phase 3 deliverables:
  - `src/dev-spec.yml`
  - `src/implementation-checklist.md`
  - `src/model.sql`
  - `src/tests.sql`

## Run

Run the SQL model, then run the checks:

```powershell
.\duckdb.exe inputs\sales.duckdb -c ".read src/model.sql"
.\duckdb.exe inputs\sales.duckdb -c ".read src/tests.sql"
```

Every check returned by `src/tests.sql` must be `PASS`. The Phase 3 gate is based on
that test output.

## Design and validation

The implementation follows `src/dev-spec.yml`:

- Grain: one row per country and month
- Q01: order IDs are non-null and unique
- Q02: order-line quantities are greater than zero
- Q03: discount percentages are between 0 and 1
- R01: the summed order count reconciles exactly to non-cancelled source orders
- B01: net sales is never negative
- B02: cancelled orders contribute to neither metric
- M01: each non-cancelled order is counted once
- M02: net sales matches the direct line-level discounted-sales calculation

## Limitations

- This BELT reads only the local `inputs/sales.duckdb` file.
- It supports only the country and month dimensions declared by the contract.
- It does not include a sales-rep dimension because the source data has no sales-rep
  field.
- It does not add currencies, products, or other dimensions not declared in the
  requirement.
- It is a training exercise, not a production BELT.
- It has no deployment, scheduling, alerting, or refresh automation.

## Evidence

The passed Phase 3 run is recorded in
`.runtime/runs/20261222_164255/run-notes.md`. It covers CHK01 through CHK10.

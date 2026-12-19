# Monthly Net Sales by Country

## Purpose

This BELT produces a DuckDB table named `mart_net_sales` with net sales and order
counts grouped by country and month. It replaces the recurring spreadsheet work for
monthly sales reviews and helps identify sales trends and countries that need
attention.

The result contains one row per country and month. Cancelled orders are excluded
from both metrics.

## Required inputs

- DuckDB database: `inputs/sales.duckdb`
- Source tables:
  - `orders`
  - `order_lines`
  - `customers`
- Business contract: `inputs/business-requirements.md`
- Design contract: `src/dev-spec.yml`

The `products` table is not used.

## Output

The BELT creates or replaces `mart_net_sales` in `inputs/sales.duckdb`:

| Column | Type | Description |
|---|---|---|
| `country` | `VARCHAR` | Customer country |
| `month` | `VARCHAR` | Year and month in `YYYY-MM` format |
| `net_sales` | `DECIMAL(12,2)` | Sum of discounted order-line sales |
| `order_count` | `INTEGER` | Count of distinct non-cancelled orders |

Net sales for one order line are calculated as:

`qty * unit_price * (1 - discount_pct)`

The line values are summed for each country and month. An order counts once within
its country and month, even if it has multiple order lines.

## How to run

1. Confirm the requirement is complete in `inputs/business-requirements.md`.
2. Run `src/model.sql` to create `mart_net_sales`.
3. Run `src/tests.sql` and confirm that `CHK01` through `CHK11` return `PASS`.

`src/model.sql` and `src/tests.sql` are run by the person operating this training
exercise.

## Included validation

The acceptance checks cover:

- Unique country-and-month grain and no null grain values
- Declared result column types
- Source quality for order IDs, quantities and discount fractions
- Exact reconciliation of non-cancelled order counts
- Net sales and order count calculations
- Non-negative net sales
- Exclusion of cancelled orders

## Known limitations

- The declared grain is country and month only. A sales-rep breakdown is not
  included because the source requirement and design contract do not declare a
  sales-rep dimension.
- The result is local to `inputs/sales.duckdb`; no external system or scheduled
  refresh is provided.
- Cancelled orders are excluded according to `B02`.
- Products and product-level analysis are not included.
- The data is used as an exercise data set; this BELT is not production-mature.

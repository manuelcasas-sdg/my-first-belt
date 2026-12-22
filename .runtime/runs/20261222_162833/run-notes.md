# Phase 0 Run Notes

## Phase 0: Discovery
**Timestamp (UTC):** 2026-12-22 16:28:33
**Gate:** passed

**What was done**
- Validated inputs/business-requirements.md against the business-requirements schema.
- Confirmed that all seven sections are present and all pre-submission checklist boxes are ticked.
- Scanned the schema and row counts for orders, order_lines, customers, and products.
- Checked cancelled status values, countries, order-date range, quantity, discount, and unit-price values.

**Decisions**
- D01: The data supports `orders.status = 'cancelled'` as the exclusion value.
- D02: Month can be derived from `orders.order_date`.
- D03: The missing `Sales rep` field is recorded as an open risk and is not invented in source metadata.

**Assumptions the data does not support**
- The requirement assumes a sales-rep dimension, but the source tables contain no sales-rep column.

**Waivers**
- None.

**Open risks**
- The business owner must decide whether `Sales rep` is required, should be omitted, or comes from a source not included in this contract.
- The order-date range is 2025-01-01 through 2026-06-25.

**Next:** /phase-1-design

## Addendum: 2026-12-22 16:31:28

**Timestamp (UTC):** 2026-12-22 16:31:28
**Change:** Removed the sales-rep dimension from the business requirement after discovery confirmed that no sales-rep field exists in the scanned source tables.

**What changed**
- Section 2 notes that sales rep was left out.
- Section 6.2 now lists only Country and Month.
- The result grain is now one row per country and month.
- The example row no longer includes a sales-rep column.

**Evidence status**
- The original Phase 0 entry remains unchanged; this addendum records the subsequent contract correction.

## Phase 1: Design
**Timestamp (UTC):** 2026-12-22 16:37:47
**Gate:** passed

**What was done**
- Confirmed the result grain is one row per country and month.
- Wrote `src/dev-spec.yml` with the `mart_net_sales` table contract.
- Wrote `src/implementation-checklist.md` with one implementation item per required deliverable.
- Mapped all requirement ids to acceptance checks.

**Decisions**
- D04: `month` is a `VARCHAR` in `2026-03` format derived from `orders.order_date`.
- D05: `net_sales` is `DECIMAL(12,2)`.
- D06: `order_count` is `INTEGER`.
- D07: Orders with `status = 'cancelled'` are excluded from both metrics.

**Acceptance coverage**
- Grain uniqueness and grain null checks.
- Declared result types.
- Q01, Q02, Q03 source quality checks.
- R01 exact reconciliation.
- B01 and B02 business validation.
- M01 and M02 direct source validations.

**Next:** /phase-2-implement

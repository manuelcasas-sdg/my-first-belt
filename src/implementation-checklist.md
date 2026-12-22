# Implementation Checklist

- [x] Create `mart_net_sales` with grain one row per country and month [grain] - Evidence: [src/model.sql](src/model.sql#L1-L12), grain grouping at L12
- [x] Create `country` as `VARCHAR` from `customers.country` [grain] - Evidence: [src/model.sql](src/model.sql#L5)
- [x] Create `month` as `VARCHAR` derived from `orders.order_date` in `2026-03` format [grain] - Evidence: [src/model.sql](src/model.sql#L6)
- [x] Create `net_sales` as `DECIMAL(12,2)` using the line-level discounted-sales formula [B01, B02, M02] - Evidence: [src/model.sql](src/model.sql#L7)
- [x] Create `order_count` as `INTEGER` counting distinct non-cancelled orders [B02, M01] - Evidence: [src/model.sql](src/model.sql#L8)
- [x] Exclude every order whose status is `cancelled` from both metrics [B02] - Evidence: [src/model.sql](src/model.sql#L10)
- [x] Add source checks for unique non-null order ids [Q01] - Evidence: [src/tests.sql](src/tests.sql#L44-L56)
- [x] Add source checks for positive quantities [Q02] - Evidence: [src/tests.sql](src/tests.sql#L58-L62)
- [x] Add source checks for discounts from 0 to 1 [Q03] - Evidence: [src/tests.sql](src/tests.sql#L65-L70)
- [x] Reconcile the summed `order_count` exactly against the source count of non-cancelled orders [R01] - Evidence: [src/tests.sql](src/tests.sql#L73-L81)
- [x] Verify grain uniqueness and non-null grain columns [grain] - Evidence: [src/tests.sql](src/tests.sql#L1-L18)
- [x] Verify every result column has the declared type [types] - Evidence: [src/tests.sql](src/tests.sql#L20-L42)
- [x] Verify `net_sales` is never negative [B01] - Evidence: [src/tests.sql](src/tests.sql#L107-L112)
- [x] Verify result metrics against direct source calculations for M01 and M02 [M01, M02] - Evidence: [src/tests.sql](src/tests.sql#L73-L105), [src/tests.sql](src/tests.sql#L114-L143)

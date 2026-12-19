# Implementation Checklist

- [x] Create the `mart_net_sales` table with grain country and month. Covers [grain] - Evidence: `src/model.sql` lines 1-16
- [x] Join `orders`, `order_lines`, and `customers` without using `products`. Covers [B02, M01, M02] - Evidence: `src/model.sql` lines 4-10
- [x] Exclude orders whose status is `cancelled` from both metrics. Covers [B02] - Evidence: `src/model.sql` line 11
- [x] Produce `country` from `customers.country` and never return a null country. Covers [grain] - Evidence: `src/model.sql` line 5
- [x] Produce `month` from `orders.order_date` as `YYYY-MM` and never return a null month. Covers [grain] - Evidence: `src/model.sql` line 6
- [x] Calculate `net_sales` as the sum of quantity times unit price times (1 minus discount) for each order line, rounded to two decimals. Covers [B01, M02] - Evidence: `src/model.sql` lines 7-13
- [x] Calculate `order_count` as the count of distinct orders. Covers [M01] - Evidence: `src/model.sql` line 14
- [x] Implement checks for source quality, reconciliation, grain, types, and business rules. Covers [Q01, Q02, Q03, R01, B01, B02] - Evidence: `src/tests.sql` lines 1-191

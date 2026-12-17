# Dev-spec format

`src/dev-spec.yml` always has this shape. Nothing else.

```yaml
belt: my-first-belt
requirement: inputs/business-requirements.md
run_id: 20260925_143200
generated: 2026-09-25

tables:
  - name: mart_net_sales
    layer: marts
    materialization: table
    grain: [customer_segment, product_category]
    description: Net sales by customer segment and product category.
    implements: [B01, B02, B03, M01, M02, M03]
    sources:
      - orders
      - order_lines
      - customers
      - products
    filters:
      - id: B02
        rule: exclude orders with status 'cancelled'
    columns:
      - name: customer_segment
        type: VARCHAR
        source: customers.segment
        implements: [grain, B03]
        note: null is mapped to 'unknown'
      - name: product_category
        type: VARCHAR
        source: products.category
        implements: [grain]
      - name: gross_amount
        type: DECIMAL(12,2)
        implements: [M01]
        formula: sum(order_lines.qty * order_lines.unit_price)
      - name: net_amount
        type: DECIMAL(12,2)
        implements: [M02]
        formula: sum(order_lines.qty * order_lines.unit_price * (1 - order_lines.discount_pct))
      - name: order_count
        type: INTEGER
        implements: [M03]
        formula: count(distinct orders.order_id)
    acceptance_checks:
      - id: CHK01
        verifies: [grain]
        rule: the pair (customer_segment, product_category) is unique
      - id: CHK02
        verifies: [grain]
        rule: customer_segment and product_category are never null
      - id: CHK03
        verifies: [types]
        rule: every column has the type declared above
      - id: CHK04
        verifies: [Q01]
        rule: in orders, order_id is never null and never repeated
      - id: CHK05
        verifies: [Q02]
        rule: in order_lines, qty is greater than 0
      - id: CHK06
        verifies: [Q03]
        rule: in order_lines, discount_pct is between 0 and 1
      - id: CHK07
        verifies: [R01, M01]
        rule: >
          sum(gross_amount) equals sum(qty * unit_price) over the source lines of
          non-cancelled orders, with a difference of at most 0.01 per result row
      - id: CHK08
        verifies: [M02]
        rule: >
          sum(net_amount) equals sum(qty * unit_price * (1 - discount_pct)) over the
          source lines of non-cancelled orders, with a difference of at most 0.01 per
          result row
      - id: CHK09
        verifies: [M03]
        rule: >
          not compared as a total, because one order can fall in several categories.
          In every row, order_count is between 1 and the number of non-cancelled orders
      - id: CHK10
        verifies: [B01]
        rule: net_amount <= gross_amount in every row
      - id: CHK11
        verifies: [B02]
        rule: no cancelled order contributes to any figure
      - id: CHK12
        verifies: [B03]
        rule: customer_segment is never null
```

## Rules of the format

- `grain` is a list of columns. Always present, always first after the name.
- `implements` links the element to the ids in the requirement. This is what makes
  the whole thing traceable. A table and every column carry it. Dimension columns
  that form the grain carry `grain`.
- Every column has a `type`. Phase 2 has to produce exactly that type, and a check
  verifies it.
- `formula` is plain algebra, not SQL. It says what to calculate, not how.
- Every `Q##`, `R##`, verifiable `B##` and `M##` from the requirement appears in
  `acceptance_checks`.
- A metric check compares against a calculation made directly on the source tables.
  Never against the model's own formula over the same rows.
- When a result column is rounded to 2 decimals, a comparison of totals allows a
  difference of 0.01 per result row.
- Check ids are `CHK01`, `CHK02`, and each one states which ids it verifies.
- No SQL anywhere in this file.

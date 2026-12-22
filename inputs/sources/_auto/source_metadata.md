# Source Metadata

## orders

- Row count: 2000
- `order_id`: integer
- `customer_id`: integer
- `order_date`: date
- `status`: varchar

Status values found:
- cancelled: 262 rows
- completed: 988 rows
- pending: 243 rows
- shipped: 507 rows

## order_lines

- Row count: 5931
- `order_id`: integer
- `line_number`: integer
- `product_id`: integer
- `qty`: integer
- `unit_price`: decimal
- `discount_pct`: decimal

Value checks:
- Rows with `qty <= 0`: 0
- Rows with `discount_pct` outside 0 to 1: 0
- Rows with a null `unit_price`: 0

## customers

- Row count: 200
- `customer_id`: integer
- `customer_name`: varchar
- `segment`: varchar
- `country`: varchar

Country values found:
- France: 40 customers
- Germany: 15 customers
- Italy: 34 customers
- Portugal: 27 customers
- Spain: 84 customers

## products

- Row count: 50
- `product_id`: integer
- `product_name`: varchar
- `category`: varchar
- `brand`: varchar

This table is not listed by the requirement's source tables.

## Requirement contradictions

- The requirement's order-date month dimension can be derived from `orders.order_date`; data ranges from 2025-01-01 to 2026-06-25.
- The requirement excludes cancelled orders by `orders.status`; that value exists in the data.

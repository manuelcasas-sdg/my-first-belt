# Auto Source Metadata

## orders

- Row count: 2000
- Columns:
  - `order_id`: integer
  - `customer_id`: integer
  - `order_date`: date
  - `status`: varchar

## order_lines

- Row count: 5931
- Columns:
  - `order_id`: integer
  - `line_number`: integer
  - `product_id`: integer
  - `qty`: integer
  - `unit_price`: decimal
  - `discount_pct`: decimal

## customers

- Row count: 200
- Columns:
  - `customer_id`: integer
  - `customer_name`: varchar
  - `segment`: varchar
  - `country`: varchar

## products

- Row count: 50
- Columns:
  - `product_id`: integer
  - `product_name`: varchar
  - `category`: varchar
  - `brand`: varchar

## Requirement value checks

- `orders.status` contains `cancelled`, `completed`, `pending`, and `shipped`; the cancelled value required by B02 exists.
- `customers.country` contains France, Germany, Italy, Portugal, and Spain.
- `orders.order_date` has values from 2025-01-01 through 2026-06-25 and no null values.
- No source column or required value contradicted the business requirement.

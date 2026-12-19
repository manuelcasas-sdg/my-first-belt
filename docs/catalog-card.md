# BELT Catalog Card

## Identity

- BELT name: Monthly net sales by country
- Owner (the person who built and runs this BELT): The person running this exercise
- Requester (who asked for it): Laura Méndez, Commercial Director
- Domain: Commercial sales reporting
- Technology profile: DuckDB, local
- Status: training exercise
- Last updated: 2026-12-18

## What it automates

- Manual process replaced: Pulling monthly net sales and order counts by country into a spreadsheet
- Who benefits: Laura Méndez, Commercial Director
- When to use it: When reviewing monthly country sales trends in the local sales database

## Inputs and outputs

- Inputs required: `inputs/sales.duckdb`, including `orders`, `order_lines`, and `customers`
- Output produced: `mart_net_sales` table with country, month, net_sales, and order_count
- Prerequisites: DuckDB; a complete business requirements contract; permission to run `src/model.sql` and `src/tests.sql`

## Where this BELT does not apply

Cases you would not use it for. Be specific. This section is mandatory, and you
write it.

-

## How to run it

1. Write the requirement in `inputs/business-requirements.md`
2. `/phase-0-discovery` to validate it
3. `/phase-1-design` to write the dev-spec
4. `/phase-2-implement` to generate the SQL
5. Run `src/model.sql` and `src/tests.sql`
6. `/phase-3-validate` with the test output
7. `/phase-4-documentation` to document it

## Quality and evidence

- Checks passed: CHK01-CHK11, with every check PASS
- Reference run: `.runtime/runs/20261218_113532`
- Where it went wrong: No failed gates or FAIL checks were recorded in the run folders.

## Limitations

- Known limitations: Country-and-month grain only; no sales-rep breakdown; cancelled orders excluded; products and external scheduling not covered; local DuckDB exercise data only
- Maturity: training exercise, not for production

## Note

This card is filled in as a learning exercise. This BELT is not submitted to the
committee and does not enter the catalog.

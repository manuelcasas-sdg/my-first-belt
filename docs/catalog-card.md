# BELT Catalog Card

## Identity

- BELT name: Monthly net sales by country
- Owner (the person who built and runs this BELT): manuel.casas
- Requester (who asked for it): Laura Méndez, Commercial Director
- Domain: Commercial sales reporting
- Technology profile: DuckDB, local
- Status: training exercise
- Last updated: 2026-12-22

## What it automates

- Manual process replaced: Replaces manually pulling monthly sales numbers into a spreadsheet
- Who benefits: Laura Méndez and the commercial team reviewing sales trends
- When to use it: When reviewing net sales and order counts by country and month

## Inputs and outputs

- Inputs required: `orders`, `order_lines`, and `customers` in `inputs/sales.duckdb`
- Output produced: `mart_net_sales`, with country, month, net_sales, and order_count
- Prerequisites: The completed business requirement and the local DuckDB executable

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

- Checks passed: CHK01, CHK02, CHK03, CHK04, CHK05, CHK06, CHK07, CHK08, CHK09, CHK10
- Reference run: `.runtime/runs/20261222_164255`
- Where it went wrong: The sales-rep dimension in the original request could not be implemented because the source tables contain no sales-rep field; it was removed from the requirement (from run notes, confirm)

## Limitations

- Known limitations: Local-file data only; country and month dimensions only; no sales-rep dimension; no scheduling or production deployment
- Maturity: training exercise, not for production

## Note

This card is filled in as a learning exercise. This BELT is not submitted to the
committee and does not enter the catalog.

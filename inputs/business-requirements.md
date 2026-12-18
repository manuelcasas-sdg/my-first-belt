# Business Requirements Document
## My First BELT: Laura's request

Read `brief.md` first. That is the request you are solving.

Each section is marked with what you have to do:

- **[GIVEN]** already filled in for you. Read it, do not change it.
- **[COMPLETE]** partly filled in. Replace every `___` following the hint.
- **[WRITE]** empty. You write it, from what Laura asks for.

The technical parts, like which tables there are and how they join, are given. What you
write is the business part: what Laura needs, the rules, and how each figure is
calculated.

Write in plain words, the way you would explain it to Laura. You do not need SQL. Be
precise, not technical: "orders with status cancelled" is precise, "the bad orders" is
not.

---

## 1 PROJECT BASICS: [GIVEN]

*What this answers: what the project is and who it is for.*

| Field | Value |
|---|---|
| **Project Name** | Monthly net sales by country |
| **Business Owner** | Laura Méndez, Commercial Director |
| **Target Database** | `inputs/sales.duckdb` |

---

## 2 BUSINESS CONTEXT: [WRITE]

Laura Méndez, Commercial Director, reviews monthly sales but currently does not know
which countries are growing and which are not. She asks someone to pull the numbers
into a spreadsheet, which takes a couple of days, instead of seeing the trend directly.
She needs net sales and order counts by country and month to identify sales trends and
decide where attention is needed. She would also like to see the figures by sales rep
if possible.

---

## 3 DATA SOURCES: [GIVEN]

*What this answers: where the data comes from, which tables, their keys and how they join.*

### 3.1 Source systems

| Source ID | Database | Connection |
|---|---|---|
| SRC_01 | `sales.duckdb` | Local file. The BELT reads the source tables and writes its result table in the same file |

### 3.2 Source tables

Only the three tables this request needs. `products` is not used: Laura does not ask
for anything about products.

| Source ID | Table Name | Business Description | Primary Key(s) | Required Fields |
|---|---|---|---|---|
| SRC_01 | `orders` | Sales orders and their status | `order_id` | `order_id`, `customer_id`, `order_date`, `status` |
| SRC_01 | `order_lines` | Product detail within each order | `order_id`, `line_number` | `order_id`, `qty`, `unit_price`, `discount_pct` |
| SRC_01 | `customers` | Customer master data | `customer_id` | `customer_id`, `country` |

### 3.3 Table relationships

1:N means one row on the left matches many on the right: one order has several lines, and each line belongs to one order.

| Parent Table | Parent Key | Child Table | Child Key | Type | Business Rule |
|---|---|---|---|---|---|
| `orders` | `order_id` | `order_lines` | `order_id` | 1:N | An order contains several lines |
| `customers` | `customer_id` | `orders` | `customer_id` | 1:N | A customer can place several orders |

---

## 4 SENSITIVE DATA: [GIVEN]

*What this answers: what has to be protected.*

None. All data in this exercise is invented.

| Source ID | Table | Field | PII Type | Masking Strategy |
|---|---|---|---|---|
| none | none | none | None | none |

---

## 5 DATA QUALITY RULES

*What this answers: whether the figures can be trusted. The data arrives in good shape (5.1), nothing gets lost on the way (5.2), and it is counted the way the business decided (5.3).*

### 5.1 Source data quality checks: [GIVEN]

Checks that the data arrives in good shape. If one fails, the data is broken.

| Check ID | Table | Business Rule | How to check it |
|---|---|---|---|
| Q01 | `orders` | Every order has an id, and no id appears twice | Order id is never empty and never repeated |
| Q02 | `order_lines` | Quantity must be positive | Quantity is greater than zero in every line |
| Q03 | `order_lines` | Discount must be a fraction | Discount is between 0 and 1 in every line (0.25 means 25%) |

### 5.2 Data reconciliation requirements: [GIVEN]

Checks that nothing gets lost or duplicated between the source and the result.

| Rule ID | Reconciliation Check | Source | Target | Tolerance |
|---|---|---|---|---|
| R01 | Order count | Number of orders whose status is not cancelled | Sum of `order_count` in the result | 0 |

### 5.3 Business logic validation rules: [COMPLETE]

Decisions about how to count. The data is fine: this is what Laura decided.

B01 is done as an example. Add B02 from Laura's message.

Hint: she says something should not count. Which orders, and how do you recognise them
in the data? Look at the order statuses you found in step 2 of the README.

**B01**
- Business rule: Net sales are never negative
- How to check it: Net sales is zero or more in every row of the result
- Action on fail: Fail

**B02**
- Business rule: Orders with status cancelled are excluded from both metrics
- How to check it: No cancelled order contributes to net_sales or order_count
- Action on fail: Fail

---

## 6 BUSINESS METRICS

*What this answers: what is calculated, with which formula, and broken down by what.*

### 6.1 Metrics catalog: [COMPLETE]

A metric with a name and no formula is not a metric. Everyone assumes a different one.

M01 is done as an example. Add M02.

Hint for M02: net sales is what the customer pays after the discount. Each order line
has a quantity, a unit price and a discount. The discount is a fraction: 0.25 means
25%. Say how you calculate it for one line, and how you get from the lines to the
total.

The business definition says what it is in a few words. Do not repeat the metric name.

**M01**
- Metric name: Order count
- Business definition: How many orders there are
- Formula: Count each order once, even when it has several lines

**M02**
- Metric name: Net sales
- Business definition: Sales after discounts
- Formula: For each order line, quantity times unit price times (1 minus the discount). Then add up all the lines

### 6.2 Required analysis dimensions: [COMPLETE]

A dimension is what you break the figures down by: the "by" in "net sales by ...".
It is a field, like a date or a place, not a table. In the example, "by segment and
category" gives `Customer segment` and `Product category`, not `customers` and
`products`.

Hint: list every dimension Laura asks for in her message. All of them, one per line,
even one you are not sure the data has. Phase 0 checks that.

**Dimensions**
- Country
- Month
- Sales rep

**Result grain:** one row per country, month and sales rep
(Use the same dimensions you listed above.)

Both metrics, M01 and M02, are broken down by every dimension above.

**Expected columns:** one per dimension, plus `net_sales` and `order_count`.

**Example row:** country: Country A, month: 2026-03, sales_rep: Sales Rep A, net_sales: 1250.00, order_count: 4
(One row with invented numbers, just to show the shape. Each column and its value, in
the order of Expected columns, like `column: value, column: value`. Write a month as
2026-03.)

---

## 7 SUCCESS CRITERIA & CHECKLIST

*What this answers: what you check before running Phase 0, and what the BELT checks in Phase 3.*

### Pre-submission checklist: [COMPLETE]

Tick each box when that section is done: change `[ ]` to `[x]`. Then run
`/phase-0-discovery`. Phase 0 does not pass while a box is unticked.

- [x] **Section 1**: project basics completed
- [x] **Section 2**: business context explained
- [x] **Section 3**: source tables and relationships documented
- [x] **Section 4**: sensitive data stated
- [x] **Section 5.1**: source quality rules
- [x] **Section 5.2**: reconciliation rule
- [x] **Section 5.3**: B02 added
- [x] **Section 6.1**: M02 added with its formula
- [x] **Section 6.2**: dimensions, grain and example row filled in

### Project success criteria: [GIVEN]

Do not tick these by hand. The BELT checks them in Phase 3.

- [ ] All source tables in 3.2 are used
- [ ] 100% of the quality rules in 5.1 pass
- [ ] Reconciliation R01 is exact
- [ ] 100% of the business rules in 5.3 pass
- [ ] Both metrics in 6.1 are calculated and validated
- [ ] The declared grain holds in the result table

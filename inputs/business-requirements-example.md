# Business Requirements Document
## My First BELT: worked example

This is the filled-in example. Read it to see what is expected, then write your own in
`business-requirements.md`. Do not copy this one: pick a different question.

---

## 1 PROJECT BASICS

*What this answers: what the project is and who it is for.*

| Field | Value |
|---|---|
| **Project Name** | Net sales by segment and category |
| **Business Owner** | Commercial team |
| **Target Database** | `inputs/sales.duckdb` |

---

## 2 BUSINESS CONTEXT

*What this answers: why it is done, the business problem and the decision it supports.*

### What business problem does this project solve?

The commercial team reviews performance every month and cannot tell which customer
segments buy which product categories. Today they export everything to a spreadsheet
and pivot it by hand, which takes hours and produces a different number every time.

They need one table they can read directly, with net sales broken down by segment and
category, so the monthly review starts from an agreed figure instead of a debate.

---

## 3 DATA SOURCES

*What this answers: where the data comes from, which tables, their keys and how they join.*

### 3.1 Source systems

| Source ID | Database | Connection |
|---|---|---|
| SRC_01 | `sales.duckdb` | Local file. The BELT reads the source tables and writes its result table in the same file |

### 3.2 Source tables

| Source ID | Table Name | Business Description | Primary Key(s) | Required Fields |
|---|---|---|---|---|
| SRC_01 | `orders` | Sales orders and their status | `order_id` | `order_id`, `customer_id`, `order_date`, `status` |
| SRC_01 | `order_lines` | Product detail within each order | `order_id`, `line_number` | `order_id`, `line_number`, `product_id`, `qty`, `unit_price`, `discount_pct` |
| SRC_01 | `customers` | Customer master data | `customer_id` | `customer_id`, `segment`, `country` |
| SRC_01 | `products` | Product catalog | `product_id` | `product_id`, `category`, `brand` |

### 3.3 Table relationships

1:N means one row on the left matches many on the right: one order has several lines, and each line belongs to one order.

| Parent Table | Parent Key | Child Table | Child Key | Type | Business Rule |
|---|---|---|---|---|---|
| `orders` | `order_id` | `order_lines` | `order_id` | 1:N | An order contains several lines |
| `customers` | `customer_id` | `orders` | `customer_id` | 1:N | A customer can place several orders |
| `products` | `product_id` | `order_lines` | `product_id` | 1:N | A product can appear in several lines |

---

## 4 SENSITIVE DATA

*What this answers: what has to be protected.*

None. All data in this exercise is invented and contains no personal or client
information.

| Source ID | Table | Field | PII Type | Masking Strategy |
|---|---|---|---|---|
| none | none | none | None | none |

---

## 5 DATA QUALITY RULES

*What this answers: whether the figures can be trusted. The data arrives in good shape (5.1), nothing gets lost on the way (5.2), and it is counted the way the business decided (5.3).*

### 5.1 Source data quality checks

| Check ID | Table | Business Rule | How to check it |
|---|---|---|---|
| Q01 | `orders` | Every order has an id, and no id appears twice | Order id is never empty and never repeated |
| Q02 | `order_lines` | Quantity must be positive | Quantity is greater than zero in every line |
| Q03 | `order_lines` | Discount must be a fraction | Discount is between 0 and 1 in every line (0.25 means 25%) |

### 5.2 Data reconciliation requirements

| Rule ID | Reconciliation Check | Source | Target | Tolerance |
|---|---|---|---|---|
| R01 | Gross amount total | Quantity times unit price, added up over the lines of orders that are not cancelled | Sum of `gross_amount` in the result | 0 |

### 5.3 Business logic validation rules

**B01**
- Business rule: Net amount never exceeds gross amount
- How to check it: In every row of the result, net amount is less than or equal to gross amount
- Action on fail: Fail

**B02**
- Business rule: Cancelled orders are excluded from every metric
- How to check it: No order with status cancelled contributes to any figure
- Action on fail: Fail

**B03**
- Business rule: A customer with no segment is reported as `unknown`
- How to check it: The segment column in the result is never empty
- Action on fail: Fail

---

## 6 BUSINESS METRICS

*What this answers: what is calculated, with which formula, and broken down by what.*

### 6.1 Metrics catalog

**M01**
- Metric name: Gross amount
- Business definition: Total sales before discounts
- Formula: For each line, quantity times unit price. Then add up all the lines

**M02**
- Metric name: Net amount
- Business definition: Sales after discounts
- Formula: For each line, quantity times unit price times (1 minus the discount). Then add up all the lines

**M03**
- Metric name: Order count
- Business definition: How many orders there are
- Formula: Count each order once, even when it has several lines

### 6.2 Required analysis dimensions

**Dimensions**
- Customer segment
- Product category

**Result grain:** one row per customer segment and product category

All three metrics are broken down by both dimensions.

**Expected columns:** `customer_segment`, `product_category`, `gross_amount`,
`net_amount`, `order_count`.

**Example row:** customer_segment: Retail, product_category: Beverages, gross_amount: 218449.80, net_amount: 197770.97, order_count: 298

---

## 7 SUCCESS CRITERIA & CHECKLIST

*What this answers: what you check before running Phase 0, and what the BELT checks in Phase 3.*

### Pre-submission checklist

- [x] **Section 1**: project basics completed
- [x] **Section 2**: business context explained, problem and solution
- [x] **Section 3.1**: at least 1 source system defined
- [x] **Section 3.2**: at least 3 source tables with PKs and required fields
- [x] **Section 3.3**: table relationships documented
- [x] **Section 4**: sensitive data identified, or stated as None
- [x] **Section 5.1**: at least 2 source quality rules
- [x] **Section 5.3**: at least 1 business logic rule
- [x] **Section 6.1**: at least 1 metric with a formula
- [x] **Section 6.2**: result grain declared

### Project success criteria

- [ ] All source tables in 3.2 are used
- [ ] All relationships in 3.3 are implemented
- [ ] 100% of the quality rules in 5.1 pass
- [ ] Reconciliation in 5.2 is within tolerance
- [ ] 100% of the business rules in 5.3 pass
- [ ] All metrics in 6.1 are calculable and validated
- [ ] The declared grain holds in the result table

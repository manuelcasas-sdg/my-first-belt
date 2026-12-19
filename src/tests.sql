WITH
result_reconciliation AS (
    SELECT COALESCE(SUM(order_count), 0) AS result_count
    FROM mart_net_sales
),
source_reconciliation AS (
    SELECT COUNT(*) AS source_count
    FROM orders
    WHERE status <> 'cancelled'
),
source_counts AS (
    SELECT
        c.country,
        strftime(o.order_date, '%Y-%m') AS month,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM orders o
    JOIN customers c
      ON c.customer_id = o.customer_id
    WHERE o.status <> 'cancelled'
    GROUP BY c.country, strftime(o.order_date, '%Y-%m')
),
count_mismatches AS (
    SELECT r.country, r.month
    FROM mart_net_sales r
    FULL OUTER JOIN source_counts s
      ON r.country = s.country
     AND r.month = s.month
    WHERE r.country IS NULL
       OR s.country IS NULL
       OR r.order_count <> s.order_count
),
invalid_orders AS (
    SELECT o.order_id
    FROM orders o
    JOIN customers c
      ON c.customer_id = o.customer_id
    WHERE o.status <> 'cancelled'
      AND (c.country IS NULL OR o.order_date IS NULL)
    GROUP BY o.order_id
    HAVING COUNT(DISTINCT c.country) <> 1
),
source_sales AS (
    SELECT
        c.country,
        strftime(o.order_date, '%Y-%m') AS month,
        ROUND(SUM(l.qty * l.unit_price * (1 - l.discount_pct)), 2) AS net_sales
    FROM orders o
    JOIN order_lines l
      ON l.order_id = o.order_id
    JOIN customers c
      ON c.customer_id = o.customer_id
    WHERE o.status <> 'cancelled'
    GROUP BY c.country, strftime(o.order_date, '%Y-%m')
),
sales_mismatches AS (
    SELECT r.country, r.month
    FROM mart_net_sales r
    FULL OUTER JOIN source_sales s
      ON r.country = s.country
     AND r.month = s.month
    WHERE r.country IS NULL
       OR s.country IS NULL
       OR ABS(r.net_sales - COALESCE(s.net_sales, 0)) > 0.01
),
expected_sales AS (
    SELECT
        c.country,
        strftime(o.order_date, '%Y-%m') AS month,
        CAST(ROUND(SUM(l.qty * l.unit_price * (1 - l.discount_pct)), 2) AS DECIMAL(12,2)) AS net_sales,
        CAST(COUNT(DISTINCT o.order_id) AS INTEGER) AS order_count
    FROM orders o
    JOIN order_lines l
      ON l.order_id = o.order_id
    JOIN customers c
      ON c.customer_id = o.customer_id
    WHERE o.status <> 'cancelled'
    GROUP BY c.country, strftime(o.order_date, '%Y-%m')
)
-- CHK01 verifies grain
SELECT 'CHK01' AS check_id,
       CASE WHEN (SELECT COUNT(*)
                  FROM (
                      SELECT country, month
                      FROM mart_net_sales
                      GROUP BY country, month
                      HAVING COUNT(*) > 1
                  )) = 0
            THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
-- CHK02 verifies grain
SELECT 'CHK02' AS check_id,
       CASE WHEN NOT EXISTS (
                  SELECT 1
                  FROM mart_net_sales
                  WHERE country IS NULL OR month IS NULL
              )
            THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
-- CHK03 verifies types
SELECT 'CHK03' AS check_id,
       CASE WHEN (
                  SELECT COUNT(*)
                  FROM information_schema.columns c
                  JOIN (VALUES
                      ('country', 'VARCHAR'),
                      ('month', 'VARCHAR'),
                      ('net_sales', 'DECIMAL(12,2)'),
                      ('order_count', 'INTEGER')
                  ) AS spec(column_name, data_type)
                    ON c.column_name = spec.column_name
                   AND c.data_type = spec.data_type
                  WHERE c.table_name = 'mart_net_sales'
                    AND c.table_schema = 'main'
              ) = 4
                AND (
                  SELECT COUNT(*)
                  FROM information_schema.columns
                  WHERE table_name = 'mart_net_sales'
                    AND table_schema = 'main'
              ) = 4
            THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
-- CHK04 verifies Q01
SELECT 'CHK04' AS check_id,
       CASE WHEN (
                  SELECT COUNT(*) = COUNT(order_id)
                         AND COUNT(DISTINCT order_id) = COUNT(*)
                  FROM orders
              )
            THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
-- CHK05 verifies Q02
SELECT 'CHK05' AS check_id,
       CASE WHEN NOT EXISTS (
                  SELECT 1
                  FROM order_lines
                  WHERE qty IS NULL OR qty <= 0
              )
            THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
-- CHK06 verifies Q03
SELECT 'CHK06' AS check_id,
       CASE WHEN NOT EXISTS (
                  SELECT 1
                  FROM order_lines
                  WHERE discount_pct IS NULL
                     OR discount_pct < 0
                     OR discount_pct > 1
              )
            THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
-- CHK07 verifies R01
SELECT 'CHK07' AS check_id,
       CASE WHEN (SELECT result_count - source_count
                  FROM result_reconciliation, source_reconciliation) = 0
            THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
-- CHK08 verifies M01
SELECT 'CHK08' AS check_id,
       CASE WHEN (SELECT COUNT(*) FROM count_mismatches) = 0
             AND (SELECT COUNT(*) FROM invalid_orders) = 0
            THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
-- CHK09 verifies M02
SELECT 'CHK09' AS check_id,
       CASE WHEN (SELECT COUNT(*) FROM sales_mismatches) = 0
            THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
-- CHK10 verifies B01
SELECT 'CHK10' AS check_id,
       CASE WHEN NOT EXISTS (
                  SELECT 1
                  FROM mart_net_sales
                  WHERE net_sales < 0
              )
            THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
-- CHK11 verifies B02
SELECT 'CHK11' AS check_id,
       CASE WHEN NOT EXISTS (
                  SELECT 1
                  FROM mart_net_sales r
                  FULL OUTER JOIN expected_sales e
                    ON r.country = e.country
                   AND r.month = e.month
                  WHERE r.country IS NULL
                     OR e.country IS NULL
                     OR r.net_sales <> e.net_sales
                     OR r.order_count <> e.order_count
              )
            THEN 'PASS' ELSE 'FAIL' END AS result;

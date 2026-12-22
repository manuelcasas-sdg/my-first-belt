-- CHK01 verifies grain uniqueness
SELECT 'CHK01' AS check_id,
       CASE WHEN (SELECT COUNT(*) FROM (
           SELECT country, month
           FROM mart_net_sales
           GROUP BY country, month
           HAVING COUNT(*) > 1
       )) = 0 THEN 'PASS' ELSE 'FAIL' END AS result

UNION ALL

-- CHK02 verifies grain values are never null
SELECT 'CHK02' AS check_id,
       CASE WHEN (SELECT COUNT(*) FROM mart_net_sales
                  WHERE country IS NULL OR month IS NULL) = 0
            THEN 'PASS' ELSE 'FAIL' END AS result

UNION ALL

-- CHK03 verifies every declared column type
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
       ) = 4
       AND (
           SELECT COUNT(*)
           FROM information_schema.columns
           WHERE table_name = 'mart_net_sales'
       ) = 4
       THEN 'PASS' ELSE 'FAIL' END AS result

UNION ALL

-- CHK04 verifies Q01: order ids are never null or repeated
SELECT 'CHK04' AS check_id,
       CASE WHEN (SELECT COUNT(*) FROM orders WHERE order_id IS NULL) = 0
            AND (SELECT COUNT(*) FROM (
                SELECT order_id
                FROM orders
                WHERE order_id IS NOT NULL
                GROUP BY order_id
                HAVING COUNT(*) > 1
            )) = 0
            THEN 'PASS' ELSE 'FAIL' END AS result

UNION ALL

-- CHK05 verifies Q02: quantities are greater than zero
SELECT 'CHK05' AS check_id,
       CASE WHEN (SELECT COUNT(*) FROM order_lines WHERE qty IS NULL OR qty <= 0) = 0
            THEN 'PASS' ELSE 'FAIL' END AS result

UNION ALL

-- CHK06 verifies Q03: discounts are between zero and one
SELECT 'CHK06' AS check_id,
       CASE WHEN (SELECT COUNT(*) FROM order_lines
                  WHERE discount_pct IS NULL OR discount_pct < 0 OR discount_pct > 1) = 0
            THEN 'PASS' ELSE 'FAIL' END AS result

UNION ALL

-- CHK07 verifies R01 and M01: reconciles distinct non-cancelled orders
SELECT 'CHK07' AS check_id,
       CASE WHEN COALESCE((SELECT SUM(order_count) FROM mart_net_sales), 0)
                 = (SELECT COUNT(DISTINCT order_id)
                    FROM orders
                    WHERE status <> 'cancelled')
            THEN 'PASS' ELSE 'FAIL' END AS result

UNION ALL

-- CHK08 verifies M02: every result net sales value equals direct source calculation
SELECT 'CHK08' AS check_id,
       CASE WHEN (SELECT COUNT(*) FROM (
           WITH direct AS (
               SELECT CAST(c.country AS VARCHAR) AS country,
                      CAST(strftime(o.order_date, '%Y-%m') AS VARCHAR) AS month,
                      CAST(SUM(l.qty * l.unit_price * (1 - l.discount_pct)) AS DECIMAL(12,2)) AS net_sales
               FROM orders o
               JOIN order_lines l ON l.order_id = o.order_id
               JOIN customers c ON c.customer_id = o.customer_id
               WHERE o.status <> 'cancelled'
               GROUP BY c.country, strftime(o.order_date, '%Y-%m')
           )
           SELECT r.country, r.month
           FROM mart_net_sales r
           FULL OUTER JOIN direct d
             ON r.country = d.country AND r.month = d.month
           WHERE r.country IS DISTINCT FROM d.country
              OR r.month IS DISTINCT FROM d.month
              OR ABS(COALESCE(r.net_sales, 0) - COALESCE(d.net_sales, 0)) > 0.01
       )) = 0 THEN 'PASS' ELSE 'FAIL' END AS result

UNION ALL

-- CHK09 verifies B01: net sales is never negative
SELECT 'CHK09' AS check_id,
       CASE WHEN (SELECT COUNT(*) FROM mart_net_sales WHERE net_sales < 0) = 0
            THEN 'PASS' ELSE 'FAIL' END AS result

UNION ALL

-- CHK10 verifies B02: cancelled orders contribute to neither metric
SELECT 'CHK10' AS check_id,
       CASE WHEN (SELECT COUNT(*) FROM (
           WITH direct AS (
               SELECT CAST(c.country AS VARCHAR) AS country,
                      CAST(strftime(o.order_date, '%Y-%m') AS VARCHAR) AS month,
                      CAST(SUM(l.qty * l.unit_price * (1 - l.discount_pct)) AS DECIMAL(12,2)) AS net_sales,
                      CAST(COUNT(DISTINCT o.order_id) AS INTEGER) AS order_count
               FROM orders o
               JOIN order_lines l ON l.order_id = o.order_id
               JOIN customers c ON c.customer_id = o.customer_id
               WHERE o.status <> 'cancelled'
               GROUP BY c.country, strftime(o.order_date, '%Y-%m')
           )
           SELECT r.country, r.month
           FROM mart_net_sales r
           FULL OUTER JOIN direct d
             ON r.country = d.country AND r.month = d.month
           WHERE r.country IS DISTINCT FROM d.country
              OR r.month IS DISTINCT FROM d.month
              OR ABS(COALESCE(r.net_sales, 0) - COALESCE(d.net_sales, 0)) > 0.01
              OR COALESCE(r.order_count, 0) <> COALESCE(d.order_count, 0)
       )) = 0 THEN 'PASS' ELSE 'FAIL' END AS result;

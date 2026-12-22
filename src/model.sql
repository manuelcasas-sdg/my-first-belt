-- mart_net_sales
-- implements: B01, B02, M01, M02
CREATE OR REPLACE TABLE mart_net_sales AS
SELECT
    CAST(c.country AS VARCHAR) AS country,
    CAST(strftime(o.order_date, '%Y-%m') AS VARCHAR) AS month,
    CAST(SUM(l.qty * l.unit_price * (1 - l.discount_pct)) AS DECIMAL(12,2)) AS net_sales,
    CAST(COUNT(DISTINCT o.order_id) AS INTEGER) AS order_count
FROM orders o
JOIN order_lines l ON l.order_id = o.order_id
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status <> 'cancelled'
GROUP BY c.country, strftime(o.order_date, '%Y-%m');

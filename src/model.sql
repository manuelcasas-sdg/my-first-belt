-- mart_net_sales
-- implements: B01, B02, M01, M02, grain
CREATE OR REPLACE TABLE mart_net_sales AS
SELECT
    CAST(customers.country AS VARCHAR) AS country,
    CAST(strftime(orders.order_date, '%Y-%m') AS VARCHAR) AS month,
    CAST(
        ROUND(
            SUM(order_lines.qty * order_lines.unit_price * (1 - order_lines.discount_pct)),
            2
        ) AS DECIMAL(12,2)
    ) AS net_sales,
    CAST(COUNT(DISTINCT orders.order_id) AS INTEGER) AS order_count
FROM orders
JOIN order_lines
    ON order_lines.order_id = orders.order_id
JOIN customers
    ON customers.customer_id = orders.customer_id
WHERE orders.status <> 'cancelled'
GROUP BY customers.country, strftime(orders.order_date, '%Y-%m');

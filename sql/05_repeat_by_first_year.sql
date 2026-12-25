-- Repeat customers by year of first purchase (full period, not time-adjusted)
WITH o AS (
    SELECT CustomerKey,
           COUNT(DISTINCT OrderNumber) AS orders,
           MIN(OrderDate) AS first_date
    FROM sales
    GROUP BY CustomerKey
)
SELECT substr(first_date, 1, 4) AS first_year,
       COUNT(*) AS customers,
       SUM(orders > 1) AS repeat_customers,
       ROUND(SUM(orders > 1) * 100.0 / COUNT(*), 1) AS repeat_pct,
       ROUND(AVG(orders), 2) AS avg_orders
FROM o
GROUP BY first_year
ORDER BY first_year;

-- Fair cohort comparison: repeat purchase within 180 days of first purchase
WITH f AS (
    SELECT CustomerKey, MIN(OrderDate) AS first_date
    FROM sales
    GROUP BY CustomerKey
),
r AS (
    SELECT f.CustomerKey, f.first_date,
           MAX(CASE WHEN s.OrderDate > f.first_date
                     AND s.OrderDate <= date(f.first_date, '+180 days')
                    THEN 1 ELSE 0 END) AS repeat180
    FROM f
    JOIN sales s ON s.CustomerKey = f.CustomerKey
    GROUP BY f.CustomerKey, f.first_date
)
SELECT substr(first_date, 1, 4) AS first_year,
       COUNT(*) AS customers,
       SUM(repeat180) AS repeaters_180d,
       ROUND(SUM(repeat180) * 100.0 / COUNT(*), 1) AS repeat_180d_pct
FROM r
WHERE first_date <= '2021-12-31'
GROUP BY first_year
ORDER BY first_year;

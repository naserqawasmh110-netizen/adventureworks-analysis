WITH c AS (
    SELECT CustomerKey, SUM(Revenue) AS revenue
    FROM sales
    GROUP BY CustomerKey
),
t AS (
    SELECT revenue, NTILE(10) OVER (ORDER BY revenue DESC) AS decile
    FROM c
)
SELECT decile,
       COUNT(*) AS customers,
       ROUND(SUM(revenue)) AS revenue,
       ROUND(SUM(revenue) * 100.0 / (SELECT SUM(revenue) FROM c), 1) AS share_pct
FROM t
GROUP BY decile
ORDER BY decile;

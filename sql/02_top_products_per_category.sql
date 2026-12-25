-- Top 3 products by profit within each category
WITH p AS (
    SELECT CategoryName, ProductName, SUM(Profit) AS profit,
           RANK() OVER (PARTITION BY CategoryName ORDER BY SUM(Profit) DESC) AS rnk
    FROM sales
    GROUP BY CategoryName, ProductName
)
SELECT CategoryName, rnk, ProductName, ROUND(profit) AS profit
FROM p
WHERE rnk <= 3
ORDER BY CategoryName, rnk;

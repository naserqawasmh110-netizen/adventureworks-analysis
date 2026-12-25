-- Monthly revenue, profit and month-over-month growth
WITH m AS (
    SELECT OrderMonth,
           SUM(Revenue) AS revenue,
           SUM(Profit)  AS profit
    FROM sales
    GROUP BY OrderMonth
)
SELECT OrderMonth,
       ROUND(revenue) AS revenue,
       ROUND(profit)  AS profit,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY OrderMonth)) * 100.0
             / LAG(revenue) OVER (ORDER BY OrderMonth), 1) AS mom_growth_pct
FROM m
ORDER BY OrderMonth;

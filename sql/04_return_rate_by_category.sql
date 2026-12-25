WITH s AS (SELECT CategoryName, SUM(OrderQuantity) AS sold FROM sales GROUP BY CategoryName),
     r AS (SELECT CategoryName, SUM(ReturnQuantity) AS returned FROM returns GROUP BY CategoryName)
SELECT s.CategoryName, s.sold, r.returned,
       ROUND(r.returned * 100.0 / s.sold, 1) AS return_rate_pct
FROM s JOIN r USING (CategoryName);

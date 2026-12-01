SELECT TOP 2*
FROM dbo.[location] --dimesion

SELECT TOP 2*
FROM dbo.orders --fact

SELECT TOP 2*
FROM dbo.[product] --dimesion

SELECT TOP 2*
FROM dbo.review --dimension

SELECT TOP 2*
FROM dbo.shipper --dimension

--1. Calculating the number of reviews and the average rating for each month
SELECT [month], COUNT(review_id) AS num_review, ROUND(AVG(CAST(score AS DECIMAL)),2) AS avg_rating /* CAST(AVG(CAST(score AS DECIMAL)) AS DECIMAL(10,2))*/
FROM dbo.orders as ord
LEFT JOIN dbo.review as rev ON ord.order_id = rev.order_id
GROUP BY [month]
ORDER BY 1

SELECT FORMAT(purchase_time, 'yyyy-MM') AS [month], COUNT(review_id) AS num_review, AVG(score) AS avg_rating
FROM dbo.orders as ord
LEFT JOIN dbo.review as rev ON ord.order_id = rev.order_id
GROUP BY FORMAT(purchase_time, 'yyyy-MM')
ORDER BY 1

SELECT YEAR(purchase_time) AS [year], COUNT(review_id) AS num_review, ROUND(AVG(CAST(score AS DECIMAL)),2) AS avg_rating /* CAST(AVG(CAST(score AS DECIMAL)) AS DECIMAL(10,2))*/
FROM dbo.orders AS ord
LEFT JOIN dbo.review AS rev ON ord.order_id = rev.order_id
LEFT JOIN dbo.[product] AS pro ON pro.product_id = ord.product_id
GROUP BY YEAR(purchase_time)
ORDER BY 3 ASC

SELECT category, COUNT(review_id) AS num_review, ROUND(AVG(CAST(score AS DECIMAL)),2) AS avg_rating /* CAST(AVG(CAST(score AS DECIMAL)) AS DECIMAL(10,2))*/
FROM dbo.orders AS ord
LEFT JOIN dbo.review AS rev ON ord.order_id = rev.order_id
LEFT JOIN dbo.[product] AS pro ON pro.product_id = ord.product_id
GROUP BY category
ORDER BY 3 ASC

--2. What are the reasons why customers are not satisfied with delivery services?
SELECT DISTINCT [description]
FROM dbo.review;

--Over time, which errors and responses fluctuate?
WITH table_data AS (
SELECT ord.order_id , month, description, score,
       CASE WHEN score BETWEEN 1 AND 5 THEN 'bad'
            WHEN score BETWEEN 6 AND 7 THEN 'normal'
            ELSE 'good'
       END AS [description_gr]
FROM dbo.orders AS ord 
LEFT JOIN dbo.review AS rev ON ord.order_id = rev.order_id
)
SELECT month, description_gr, COUNT(order_id) AS num_ords
FROM table_data
GROUP BY month, description_gr
ORDER BY 1, 2

SELECT [description], COUNT(ord.order_id) AS num_ords
FROM dbo.orders AS ord
LEFT JOIN dbo.review AS rev ON ord.order_id = rev.order_id
WHERE [description] IS NOT NULL
GROUP BY [description]
ORDER BY 2 DESC

SELECT category, [description], COUNT(ord.order_id) AS num_ords
FROM dbo.orders AS ord
LEFT JOIN dbo.review AS rev ON ord.order_id = rev.order_id
LEFT JOIN dbo.product AS pro ON ord.product_id = pro.product_id
WHERE description LIKE '%Giao hàng%'
GROUP BY category, [description]
ORDER BY 1


--3. Which area has the lowest rating?
SELECT economic_region, CAST(AVG(CAST(score AS DECIMAL)) AS DECIMAL(10,2)) AS rating
FROM dbo.orders AS [ord]
LEFT JOIN dbo.[location] AS [loc] ON ord.location_id = loc.location_id
LEFT JOIN dbo.review AS rev ON ord.order_id = rev.order_id
GROUP BY economic_region
ORDER BY 2 ASC

SELECT province, CAST(AVG(CAST(score AS DECIMAL)) AS DECIMAL(10,2)) AS rating
FROM dbo.orders AS [ord]
LEFT JOIN dbo.[location] AS [loc] ON ord.location_id = loc.location_id
LEFT JOIN dbo.review AS rev ON ord.order_id = rev.order_id
GROUP BY province


SELECT YEAR(purchase_time) AS [year], province, CAST(AVG(CAST(score AS DECIMAL)) AS DECIMAL(10,2)) AS rating
FROM dbo.orders AS [ord]
LEFT JOIN dbo.[location] AS [loc] ON ord.location_id = loc.location_id
LEFT JOIN dbo.review AS rev ON ord.order_id = rev.order_id
WHERE YEAR(purchase_time) = 2022
GROUP BY YEAR(purchase_time), province
ORDER BY 3 DESC

--4. Which region has the highest rate of late deliveries?
WITH table_data AS (
SELECT economic_region, ord.order_id, [status]
FROM dbo.orders AS [ord]
LEFT JOIN dbo.location AS loc ON loc.location_id = ord.location_id
),
table_total AS (
SELECT economic_region, COUNT(order_id) AS total_ords
FROM table_data
GROUP BY economic_region
),
table_late AS (
SELECT economic_region, COUNT(order_id) AS late_ords
FROM table_data
WHERE [status] = 'late'
GROUP BY economic_region
),
table_joined AS (
SELECT t.economic_region, t.total_ords, l.late_ords
FROM table_total AS t
LEFT JOIN table_late AS l ON t.economic_region = l.economic_region
)
SELECT *, FORMAT(CAST(late_ords AS DECIMAL) / total_ords, 'p') AS pct
FROM table_joined;

WITH table_data AS (
SELECT province, ord.order_id, [status]
FROM dbo.orders AS [ord]
LEFT JOIN dbo.location AS loc ON loc.location_id = ord.location_id
),
table_total AS (
SELECT province, COUNT(order_id) AS total_ords
FROM table_data
GROUP BY province
),
table_late AS (
SELECT province, COUNT(order_id) AS late_ords
FROM table_data
WHERE [status] = 'late'
GROUP BY province
),
table_joined AS (
SELECT t.province, t.total_ords, l.late_ords
FROM table_total AS t
LEFT JOIN table_late AS l ON t.province = l.province
)
SELECT *, FORMAT(CAST(late_ords AS DECIMAL) / total_ords, 'p') AS pct
FROM table_joined

-- Exporting dataset to create a dashboard
SELECT ord.*, province, economic_region, product_name, category, 
       review_id, score, [description], [name] AS shipper_name, exp_year
FROM dbo.orders AS [ord]
LEFT JOIN dbo.[location] AS loc ON loc.location_id = ord.location_id
LEFT JOIN dbo.[product] AS pro ON pro.product_id = ord.product_id
LEFT JOIN dbo.review AS rev ON rev.order_id = ord.order_id
LEFT JOIN dbo.shipper AS ship ON ship.shipper_id = ord.shipper_id

SELECT *
FROM dbo.customer

SELECT *
FROM dbo.order_history

SELECT *
FROM dbo.order_item

-- Be DA in Supply Chain Optimization Department.
-- How to evaluate delivery performance to gain insight into the situation in different areas?

-- 1. Indicating how many order statuses (order_status) are recorded?
-- Providing a detailed list of these statuses.
SELECT order_status, COUNT(order_id) AS num_ord
FROM dbo.order_history
GROUP BY order_status
ORDER BY 2 DESC
/*SELECT DISTINCT order_status*/

-- 2. What is the proportion of order count by order status, given the success rate of completed transactions?
WITH table_data AS (
SELECT order_status, COUNT(order_id) AS num_ord
FROM dbo.order_history
GROUP BY order_status
),
table_sum AS (
SELECT *, SUM(num_ord) OVER () AS total_ord
FROM table_data
)
SELECT *, FORMAT(CAST(num_ord AS DECIMAL) / total_ord, 'p') AS pct
FROM table_sum;
/* With approximately 98% of orders are delivered successfully, indicating that most orders follow a stable and on-time 
delivery process; however, around 2% still involve issues that need to be resolved. */

-- 3. Is there a significant difference in the successful delivery rate across states (customer_state)?
WITH table_data AS (
SELECT customer_state, COUNT(order_id) AS num_ord 
FROM dbo.order_history AS ord_hist 
LEFT JOIN dbo.customer AS cus ON ord_hist.customer_id = cus.customer_id
WHERE order_status = 'delivered'
GROUP BY customer_state
),
table_sum AS ( 
SELECT customer_state, COUNT(order_id) AS total_ord
FROM dbo.order_history AS ord_hist 
LEFT JOIN dbo.customer AS cus ON ord_hist.customer_id = cus.customer_id
GROUP BY customer_state
)
SELECT [data].customer_state,
       [data].num_ord,
       [sum].total_ord,
       FORMAT(CAST([data].num_ord AS DECIMAL) / [sum].total_ord, 'p') AS pct
FROM table_data AS [data]
JOIN table_sum AS [sum] ON [data].customer_state = [sum].customer_state

/* Almost all states show no significant difference (with rates consistently at 95% or higher), excepting RP ~89% */
/* Note: total_ord has to follow state*/

--4. When observed over time, are there any anomalies in the successful delivery rate?
SELECT YEAR(estimated_delivery_time) AS [year], COUNT(order_id) AS num_order
FROM dbo.order_history
WHERE order_status = 'delivered'
GROUP BY YEAR(estimated_delivery_time);

--
WITH table_data AS (
SELECT YEAR(estimated_delivery_time) AS [year], MONTH(estimated_delivery_time) AS [month], COUNT(order_id) AS num_ord
FROM dbo.order_history
WHERE order_status = 'delivered'
GROUP BY YEAR(estimated_delivery_time), MONTH(estimated_delivery_time) 
),
table_sum AS (
SELECT *, SUM(num_ord) OVER (PARTITION BY [year]) AS total_ord
FROM table_data
)
SELECT *, FORMAT(CAST(num_ord AS DECIMAL)/ total_ord, 'p') AS pct
FROM table_sum
/* Can add more a time column to create a chart in excel,
We can use CONCAST() or CONVERT(varchar(7), estimated_delivery_time) AS [time_month]*/
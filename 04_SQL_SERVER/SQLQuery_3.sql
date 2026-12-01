SELECT * FROM SalesLT.Customer -- 847 rows
SELECT * FROM SalesLT.SalesOrderHeader -- 32 rows

-- Lesson 1: Creating an invoice report
SELECT head.CustomerID, CompanyName, SalesOrderID, TotalDue 
FROM SalesLT.SalesOrderHeader AS head
LEFT JOIN SalesLT.Customer AS cus 
ON head.CustomerID = cus.CustomerID

SELECT head.CustomerID, CompanyName, SalesOrderID, TotalDue 
FROM SalesLT.SalesOrderHeader AS head
INNER JOIN SalesLT.Customer AS cus 
ON head.CustomerID = cus.CustomerID

SELECT * FROM SalesLT.CustomerAddress -- 417 rows
SELECT * FROM SalesLT.Address -- 450 rows
-- Lesson 2:
SELECT head.CustomerID, cus_add.AddressID, SalesOrderID, AddressType, AddressLine1, City, Stateprovince, CountryRegion, PostalCode
FROM SalesLT.SalesOrderHeader AS head
LEFT JOIN SalesLT.CustomerAddress AS cus_add
ON head.CustomerID = cus_add.CustomerID
LEFT JOIN SalesLT.Address AS addr
ON cus_add.AddressID = addr.AddressID
WHERE AddressType = 'Main Office'

SELECT * FROM SalesLT.SalesOrderDetail --542 rows
SELECT * FROM SalesLT.Product --295 rows
SELECT * FROM SalesLT.ProductCategory -- 41 rows
SELECT * FROM SalesLT.ProductModel --128 rows
-- Lesson 3: Product list
SELECT SalesOrderID, detail.ProductID, pro.Name AS ProductName, ListPrice, SellStartDate, cate.Name AS CategoryName, model.Name AS ModelName,
       CASE WHEN CHARINDEX('-',pro.Name) > 0 THEN LEFT(pro.Name, CHARINDEX('-',pro.Name) -1) 
            ELSE pro.name
        END AS New_Name
FROM SalesLT.SalesOrderDetail As detail
LEFT JOIN SalesLT.Product As pro 
ON detail.ProductID = pro.ProductID
LEFT JOIN SalesLT.ProductCategory As cate
ON pro.ProductCategoryID = cate.ProductCategoryID
LEFT JOIN SalesLT.ProductModel AS model
ON pro.ProductModelID = model.ProductModelID
WHERE YEAR(SellStartDate) = 2006 AND cate.Name LIKE '%Bikes%' AND model.Name LIKE '%Road%' AND ListPrice LIKE '%2443%' 

SELECT TOP 2 * FROM dbo.payment_history_17
SELECT TOP 2 * FROM dbo.product
-- Lesson 4:
SELECT customer_id, order_id, product_id, product_group, sub_category, category, transaction_date
FROM dbo.payment_history_17 AS his_2017
LEFT JOIN dbo.product AS pro 
ON his_2017.product_id = pro.product_number
WHERE MONTH(transaction_date) = 1 AND product_group <> 'Payment'

SELECT * FROM dbo.payment_history_17 -- 115,035 rows
SELECT * FROM dbo.product -- 286 rows
SELECT * FROM dbo.paying_method -- 5 rows
-- Lesson 5:
SELECT customer_id, order_id, product_id, product_group, category, method.name AS payment_name, transaction_date
FROM dbo.payment_history_17 AS his_2017
LEFT JOIN dbo.product AS pro
ON his_2017.product_id = pro.product_number
LEFT JOIN dbo.paying_method AS method
ON method.method_id = his_2017.payment_id
WHERE MONTH(transaction_date) < 7 AND method.name = 'banking account' AND category = 'Shopping'

-- Practice 1 SUBQUERY FROM, finding all transactions of Jan 2017 va May 2018, then joining with product table to retrieve information about product_group of these transactions.
SELECT table_union.*, pro.product_group
FROM(
    SELECT customer_id, order_id, product_id, transaction_date
    FROM dbo.payment_history_17
    WHERE MONTH(transaction_date) = 1
    UNION
    SELECT customer_id, order_id, product_id, transaction_date
    FROM dbo.payment_history_18
    WHERE MONTH(transaction_date) = 5
) AS table_union
LEFT JOIN product AS pro 
ON table_union.product_id = pro.product_number
WHERE product_group = 'Payment'

-- Practice 2 SUBQUERY WHERE, excluding the customers of Feb 2017
SELECT table_union.*, pro.product_group
FROM(
    SELECT customer_id, order_id, product_id, transaction_date
    FROM dbo.payment_history_17
    WHERE MONTH(transaction_date) = 1
    UNION
    SELECT customer_id, order_id, product_id, transaction_date
    FROM dbo.payment_history_18
    WHERE MONTH(transaction_date) = 5
) AS table_union
LEFT JOIN product AS pro 
ON table_union.product_id = pro.product_number
WHERE product_group = 'Payment' AND customer_id NOT IN (SELECT DISTINCT customer_id FROM dbo.payment_history_17 WHERE MONTH(transaction_date) = 2)

-- Practice 3 SUBQUERY SELECT, finding the largest amount in Jan 2017 => It must return a single value
SELECT customer_id, order_id, product_id, final_price,
       (SELECT MAX(final_price)
       FROM dbo.payment_history_17
       WHERE MONTH(transaction_date) = 1) AS max_price
FROM dbo.payment_history_17
WHERE MONTH(transaction_date) = 1

-- Practice 4: CTE (Common Table Expressions) 
WITH table_union AS( -- step 1
    SELECT customer_id, order_id, product_id, transaction_date
    FROM dbo.payment_history_17
    WHERE MONTH(transaction_date) = 1
    UNION
    SELECT customer_id, order_id, product_id, transaction_date
    FROM dbo.payment_history_18
    WHERE MONTH(transaction_date) = 5
), 
table_join AS ( -- step 2
    SELECT *
    FROM table_union
    LEFT JOIN product AS pro 
    ON table_union.product_id = pro.product_number
    WHERE product_group = 'Payment'
)
SELECT * -- step 3
FROM table_join
WHERE online_offline = 'online'

--- Assignment : GROUP BY
-- 1. Create a column to number each customer's orders in ascending order in 2017 according to order time.
-- (in 2017, how many successfully paid orders did each customer have?)
SELECT customer_id, COUNT(order_id) AS  number_orders      
FROM dbo.payment_history_17 As his_2017
LEFT JOIN dbo.table_message AS mess 
ON his_2017.message_id = mess.message_id
WHERE [description] = 'Success' 
GROUP BY customer_id

-- 2. In 2017, providing the number of orders, total amount, and number of customers for each month (considering only unsuccessful transactions)
SELECT TOP 2 * FROM dbo.payment_history_17
SELECT TOP 2 * FROM dbo.table_message

WITH table_month AS (
  SELECT transaction_date, order_id, final_price, customer_id, MONTH(transaction_date) AS [month]
  FROM dbo.payment_history_17 AS his_2017
  LEFT JOIN  dbo.table_message AS mess
  ON his_2017.message_id = mess.message_id
  WHERE his_2017.message_id != 1
)
SELECT [month], COUNT(order_id) AS number_order, COUNT(DISTINCT customer_id) AS number_customer, SUM(CAST(final_price AS BIGINT)) AS total_price
FROM table_month
GROUP BY [month]
ORDER BY [month]

SELECT TOP 2 * FROM dbo.payment_history_17
SELECT TOP 2 * FROM dbo.table_message
SELECT TOP 2 * FROM dbo.product
-- 3. In 2017, how many successfull transactions did each customer in each online/ offline method have?
WITH table_success AS (
SELECT customer_id, online_offline, order_id
FROM dbo.payment_history_17 AS his_2017
LEFT JOIN dbo.table_message AS mess 
ON his_2017.message_id = mess.message_id
LEFT JOIN dbo.product AS pro
ON his_2017.product_id = pro.product_number
WHERE description = 'Success'
)
SELECT customer_id, online_offline, COUNT(order_id) AS number_orders
FROM table_success
WHERE online_offline != 'Not Payment'
GROUP BY customer_id, online_offline
ORDER BY customer_id

SELECT TOP 2 * FROM dbo.payment_history_17
SELECT TOP 2 * FROM dbo.product
-- 5. In 2017, how many successful orders did each product_group have and The Ratio of Each Group to The Total Product Groups?
-- How many successful orders does each group have, and what is the ratio of each group relative to the total?
SELECT product_group, COUNT(order_id) AS number_orderṣ
FROM dbo.payment_history_17 AS hist_2017
LEFT JOIN dbo.product AS pro
ON hist_2017.product_id = pro.product_number
WHERE message_id = 1
GROUP BY product_group

-- -> The answer above solves How Many; it does not solve The Ratio (need to find total_orders & percentage -> ratio)

WITH table_success AS ( --step 1: join retrieving exactly the data needed
    SELECT hist_2017.customer_id, order_id, product_group
    FROM dbo.payment_history_17 AS hist_2017
    LEFT JOIN dbo.product AS pro
      ON hist_2017.product_id = pro.product_number
    LEFT JOIN dbo.table_message AS mess 
      ON hist_2017.message_id = mess.message_id
    WHERE description = 'Success'
),
table_group AS ( --step 2: grouping into individual groups
    SELECT product_group, COUNT(order_id) AS number_orders
    FROM table_success
    GROUP BY product_group
),
table_total AS ( --step 3: finding the total
    SELECT *, (SELECT SUM(number_orders) FROM table_group) AS total_orders
    FROM table_group
)
SELECT *, CAST(CAST(number_orders AS DECIMAL) / total_orders AS DECIMAL (10,2)) AS percentage --b4: tinh ti le
FROM table_total
-- integer / integer = integer
-- 191 / 1000 = 0.191 --> getting the integer part
-- decimal / integer = decimal

-- Homework
-- BT 1: In 2017, what is the number of orders for each product group (product_group)?
-- Then, calculating the ratio of results for each product group relative to the total across all groups (considering only successful orders)
WITH table_data AS (
    SELECT customer_id, order_id, product_group
    FROM dbo.payment_history_17 AS hist_17
    LEFT JOIN dbo.product AS pro 
      ON hist_17.product_id = pro.product_number
    LEFT JOIN dbo.table_message AS mess 
      ON hist_17.message_id = mess.message_id
    WHERE description = 'Success'
),
table_count AS (
    SELECT product_group, COUNT(order_id) AS number_orders
    FROM table_data
    GROUP BY product_group 
),
table_total AS (
    SELECT *, (SELECT SUM(number_orders) FROM table_count) AS total_orders
    FROM table_count
)
SELECT *, CAST(CAST(number_orders AS DECIMAL) / total_orders AS DECIMAL (10,2)) AS percentage
FROM table_total

-- BT 2: For each product_group have many categories, calculating the number of orders for each category and the ratio of each category in each product_group
WITH table_data AS (
    SELECT order_id, product_group, category
FROM dbo.payment_history_17 AS hist_17
LEFT JOIN dbo.product AS pro 
 ON hist_17.product_id = pro.product_number
LEFT JOIN dbo.table_message AS mess 
 ON hist_17.message_id = mess.message_id
WHERE description = 'Success'
),
table_group AS (
    SELECT product_group, category, COUNT(order_id) AS number_orders
    FROM table_data
    GROUP BY product_group, category
),
table_total AS (
    SELECT *, (SELECT SUM(number_orders) FROM table_group) AS total_orders
    FROM table_group
)
SELECT *, CAST(CAST(number_orders AS DECIMAL) / total_orders AS DECIMAL(10,2)) AS percentage
FROM table_total

SELECT TOP 2 * FROM dbo.product
-- BT 3: In 2017, how many orders has each customer placed, how many product categories they have purchased from (category), how many different types of products they have bought (product), and the total amount they have paid?
-- (considering only successful orders, indicating product_group is 'payment')
WITH table_data AS (
    SELECT customer_id, order_id, category, hist_17.product_id, product_group, final_price
    FROM dbo.payment_history_17 AS hist_17
    LEFT JOIN dbo.product AS pro 
     ON hist_17.product_id = pro.product_number
    LEFT JOIN dbo.table_message AS mess 
     ON hist_17.message_id = mess.message_id
    WHERE description = 'Success' AND product_group = 'Payment'
),
table_group AS (
    SELECT customer_id, COUNT(order_id) AS number_orders, COUNT(DISTINCT category) AS number_category, COUNT(DISTINCT product_id) AS number_product, 
    CAST(SUM(final_price) AS BIGINT) AS total_price
    FROM table_data
    GROUP BY customer_id
)
SELECT *
FROM table_group

-- BT 4: From BT3, determining how many customers have a total amount greater than the average amount for all customers?
WITH table_data AS (
    SELECT customer_id, order_id, category, hist_17.product_id, product_group, final_price
    FROM dbo.payment_history_17 AS hist_17
    LEFT JOIN dbo.product AS pro 
     ON hist_17.product_id = pro.product_number
    LEFT JOIN dbo.table_message AS mess 
     ON hist_17.message_id = mess.message_id
    WHERE description = 'Success' AND product_group = 'Payment'
),
table_group AS (
    SELECT customer_id, COUNT(order_id) AS number_orders, COUNT(DISTINCT category) AS number_category, COUNT(DISTINCT product_id) AS number_product, 
    CAST(SUM(final_price) AS BIGINT) AS total_price
    FROM table_data
    GROUP BY customer_id
),
table_avg AS (
    SELECT *, (SELECT AVG(total_price) FROM table_group) AS average_price
    FROM table_group
)
SELECT *
FROM table_avg
WHERE total_price > average_price

SELECT TOP 2 * FROM dbo.product WHERE category = 'Billing'
-- BT 5: Suppose you are the prroduct manager for order category (category = 'Billing'), indicating how many orders were successfully completed and how many were unsuccessful for each month in 2017.
WITH table_data AS (
    SELECT order_id, hist_17.message_id, description
    FROM dbo.payment_history_17 AS hist_17
    LEFT JOIN dbo.product AS pro 
     ON hist_17.product_id = pro.product_number
    LEFT JOIN dbo.table_message AS mess 
     ON hist_17.message_id = mess.message_id
    WHERE category = 'Billing'
),
table_group AS (
    SELECT message_id, COUNT(order_id) AS number_orders
    FROM table_data
    GROUP BY message_id
)
SELECT *, (SELECT SUM(number_orders) FROM table_group) AS total_number_orders
FROM table_group
-- As a result, having 6550 successful orders & (7723 - 6550) = 1173 unsuccessful orders



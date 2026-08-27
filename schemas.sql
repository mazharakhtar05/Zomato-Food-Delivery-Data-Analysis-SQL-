-- ZOMATO DATA ANALYSIS USING SQL --

DROP TABLE IF EXISTS deliveries;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS riders;
DROP TABLE IF EXISTS restaurants;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers
(
	customer_id INT PRIMARY KEY,
	customer_name VARCHAR(30),
	reg_date DATE
);

CREATE TABLE restaurants
(
	restaurant_id INT PRIMARY KEY,
	restaurant_name VARCHAR(40),
	city VARCHAR(10),
	opening_hours VARCHAR(50)
);

CREATE TABLE riders
(
	rider_id INT PRIMARY KEY,
	rider_name VARCHAR(40),
	sign_up DATE
);

CREATE TABLE orders
(
	order_id INT PRIMARY KEY,
	customer_id INT,
	restaurant_id INT,
	order_item VARCHAR(30),
	order_date DATE,
	order_time TIME,
	order_status VARCHAR(30),
	total_amount FLOAT
);

ALTER TABLE orders
ADD CONSTRAINT fk_customer
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id);

ALTER TABLE orders
ADD CONSTRAINT fk_restaurant
FOREIGN KEY (restaurant_id)
REFERENCES restaurants(restaurant_id);

CREATE TABLE deliveries
(
	delivery_id INT PRIMARY KEY,
	order_id INT,
	delivery_status VARCHAR(50),
	delivery_time TIME,
	rider_id INT,
	CONSTRAINT fk_orders FOREIGN KEY(order_id) REFERENCES orders(order_id),
	CONSTRAINT fk_riders FOREIGN KEY(rider_id) REFERENCES riders(rider_id)
);

--END OF SCHEMA

-- Import order: customers -> restaurants -> riders -> orders -> deliveries

/*Q1. Top 5 Most Frequently Ordered Dishes
Write a query to find the top 5 most frequently ordered dishes by customer
called "Arjun Mehta" in the last 1 year.*/

SELECT
    MIN(order_date),
    MAX(order_date)
FROM orders;

SELECT
	customer_name,
	dishes,
	total_orders
FROM
(SELECT
	c.customer_id,
	c.customer_name,
	o.order_item as dishes,
	COUNT(*) as total_orders,
	DENSE_RANK() OVER(ORDER BY COUNT(*) DESC) as RANK
FROM orders as o
JOIN customers as c
ON c.customer_id = o.customer_id
WHERE
	o.order_date >= (
	SELECT MAX(order_date) - INTERVAL '1 Year'
	FROM orders
	)
	AND c.customer_name = 'Arjun Mehta'
GROUP BY 1,2,3
ORDER BY 1,4 DESC) as t1
WHERE RANK <= 5;

/*Q2. Popular Time Slots
Identify the time slots during which the most orders are placed,
based on 2-hour intervals.*/

SELECT
	CASE
		WHEN EXTRACT (HOUR FROM order_time) BETWEEN 0 AND 1 THEN '00:00 - 02:00'
		WHEN EXTRACT (HOUR FROM order_time) BETWEEN 2 AND 3 THEN '02:00 - 04:00'
		WHEN EXTRACT (HOUR FROM order_time) BETWEEN 4 AND 5 THEN '04:00 - 06:00'
		WHEN EXTRACT (HOUR FROM order_time) BETWEEN 6 AND 7 THEN '06:00 - 08:00'
		WHEN EXTRACT (HOUR FROM order_time) BETWEEN 8 AND 9 THEN '08:00 - 10:00'
		WHEN EXTRACT (HOUR FROM order_time) BETWEEN 10 AND 11 THEN '10:00 - 12:00'
		WHEN EXTRACT (HOUR FROM order_time) BETWEEN 12 AND 13 THEN '12:00 - 14:00'
		WHEN EXTRACT (HOUR FROM order_time) BETWEEN 14 AND 15 THEN '14:00 - 16:00'
		WHEN EXTRACT (HOUR FROM order_time) BETWEEN 16 AND 17 THEN '16:00 - 18:00'
		WHEN EXTRACT (HOUR FROM order_time) BETWEEN 18 AND 19 THEN '18:00 - 20:00'
		WHEN EXTRACT (HOUR FROM order_time) BETWEEN 20 AND 21 THEN '20:00 - 22:00'
		WHEN EXTRACT (HOUR FROM order_time) BETWEEN 22 AND 23 THEN '22:00 - 00:00'
	END as time_slot,
	COUNT(order_id) AS order_count
FROM orders
GROUP BY time_slot
ORDER BY order_count DESC;

/*Q3. Order Value Analysis
Find the average order value (AOV) per customer who has
placed more than 5 orders.*/

SELECT
	c.customer_name,
	ROUND(AVG(o.total_amount)::NUMERIC, 2) as aov,
	COUNT(order_id) as total_orders
FROM orders as o
JOIN customers as c
ON c.customer_id = o.customer_id
GROUP BY 1
HAVING COUNT(o.order_id) > 5;

/*Q4. High-Value Customers
Question: List the customers who have spent more than
1000 in total on food orders.*/

SELECT
	c.customer_name,
	ROUND(SUM(o.total_amount)::NUMERIC, 2) as total_spent,
	COUNT(order_id) as total_orders
FROM orders as o
JOIN customers as c
ON c.customer_id = o.customer_id
GROUP BY 1
HAVING SUM(o.total_amount) > 1000;

/*Q5. Orders Without Delivery
Question: Write a query to find orders that were placed
but not delivered.*/

SELECT
	r.restaurant_name,
	COUNT(o.order_id) as cnt_not_delivered_orders
FROM orders as o
LEFT JOIN restaurants as r
ON r.restaurant_id = o.restaurant_id
LEFT JOIN deliveries as d
ON d.order_id = o.order_id
WHERE d.delivery_id IS NULL
GROUP BY 1;

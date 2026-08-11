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

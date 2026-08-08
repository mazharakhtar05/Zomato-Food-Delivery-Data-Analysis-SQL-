-- ZOMATO DATA ANALYSIS USING SQL --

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

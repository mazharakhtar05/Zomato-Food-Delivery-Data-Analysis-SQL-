# 🍔 Zomato Food Delivery Data Analysis (SQL)

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Data_Analysis-4479A1?style=for-the-badge&logo=databricks&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-success?style=for-the-badge)

## 📌 Project Overview

An end-to-end **SQL Data Analysis** project exploring operational efficiency, customer purchasing behavior, and restaurant fulfillment performance for a simulated **Zomato** food delivery ecosystem. Built using **PostgreSQL**, this repository demonstrates relational database modeling, complex analytical querying, window functions, and anomaly detection to solve real-world business problems.

---

## 📑 Table of Contents
- [Repository Structure](#-repository-structure)
- [Database Architecture & ERD](#-database-architecture--erd)
- [Schema Setup (DDL)](#-schema-setup-ddl)
- [Business Problems & Analytical Queries](#-business-problems--analytical-queries)
- [Key SQL Techniques Used](#-key-sql-techniques-used)
- [Strategic Recommendations](#-strategic-recommendations)
- [Getting Started](#-getting-started)

---

## 📂 Repository Structure

```text
zomato-sql-data-analysis/
├── data/
│   ├── customers.csv        # Customer profile and registration records
│   ├── restaurants.csv      # Partner restaurant metadata and operating hours
│   ├── riders.csv           # Delivery fleet rider profiles and onboarding dates
│   ├── orders.csv           # Transactional order logs, timestamps, and totals
│   └── deliveries.csv       # Order fulfillment status and delivery timestamps
├── sql/
│   └── schemas.sql          # Database DDL, foreign key constraints, and analytical queries
└── README.md                # Project documentation and analytical insights
```

---

## 🗄️ Database Architecture & ERD

The database follows a normalized **3NF (Third Normal Form)** relational schema designed to maintain referential integrity across customers, restaurants, orders, riders, and deliveries.

```text
+------------------+       +--------------------+       +-------------------+
|    customers     |       |       orders       |       |    restaurants    |
+------------------+       +--------------------+       +-------------------+
| PK customer_id   |<---+  | PK order_id        |  +--->| PK restaurant_id  |
|    customer_name |    +--| FK customer_id     |  |    |    restaurant_name|
|    reg_date      |       | FK restaurant_id   |--+    |    city           |
+------------------+       |    order_item      |       |    opening_hours  |
                           |    order_date      |       +-------------------+
                           |    order_time      |
                           |    order_status    |       +-------------------+
                           |    total_amount    |       |      riders       |
                           +--------------------+       +-------------------+
                                     ^                  | PK rider_id       |
                                     |                  |    rider_name     |
                                     |                  |    sign_up        |
                           +--------------------+       +-------------------+
                           |     deliveries     |                 ^
                           +--------------------+                 |
                           | PK delivery_id     |                 |
                           | FK order_id        |-----------------+ (1:N)
                           |    delivery_status |
                           |    delivery_time   |
                           | FK rider_id        |
                           +--------------------+
```

---

## 🏗️ Schema Setup (DDL)

```sql
-- Drop tables in reverse dependency order to avoid foreign key conflicts
DROP TABLE IF EXISTS deliveries;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS riders;
DROP TABLE IF EXISTS restaurants;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY, 
    customer_name VARCHAR(30),
    reg_date DATE
);

CREATE TABLE restaurants (
    restaurant_id INT PRIMARY KEY,	
    restaurant_name VARCHAR(40),	
    city VARCHAR(10),	
    opening_hours VARCHAR(50)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    restaurant_id INT,
    order_item VARCHAR(30),
    order_date DATE,
    order_time TIME,
    order_status VARCHAR(30),
    total_amount FLOAT,
    CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_restaurant FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
);

CREATE TABLE riders (
    rider_id INT PRIMARY KEY,
    rider_name VARCHAR(40),
    sign_up DATE
);

CREATE TABLE deliveries (
    delivery_id INT PRIMARY KEY,
    order_id INT,
    delivery_status VARCHAR(50),
    delivery_time TIME,
    rider_id INT,
    CONSTRAINT fk_orders FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT fk_riders FOREIGN KEY (rider_id) REFERENCES riders(rider_id)
);
```

---

## 📊 Business Problems & Analytical Queries

### 1. Customer Preference Analysis: Top 5 Most Ordered Dishes
**Problem Statement:** Identify the top 5 most frequently ordered dishes by customer **"Arjun Mehta"** over the last 1 year relative to the dataset's maximum order date.

**Methodology:** Uses a dynamic scalar subquery (`MAX(order_date) - INTERVAL '1 Year'`) to establish a dataset-relative rolling window, paired with `DENSE_RANK()` to preserve ties among equally ordered dishes.

```sql
SELECT 
    customer_name,
    dishes,
    total_orders
FROM (
    SELECT 
        c.customer_id,
        c.customer_name,
        o.order_item AS dishes,
        COUNT(*) AS total_orders,
        DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS rank
    FROM orders AS o
    JOIN customers AS c 
        ON c.customer_id = o.customer_id
    WHERE 
        o.order_date >= (
            SELECT MAX(order_date) - INTERVAL '1 Year' 
            FROM orders
        )
        AND c.customer_name = 'Arjun Mehta'
    GROUP BY 1, 2, 3
    ORDER BY 1, 4 DESC
) AS t1
WHERE rank <= 5;
```

---

### 2. Demand Forecasting: Peak Ordering Time Slots
**Problem Statement:** Segment order timestamps into 2-hour intervals to identify peak demand windows across the day.

**Methodology:** Extracts the hour integer via `EXTRACT(HOUR FROM order_time)` and maps each timestamp into 12 standardized 2-hour buckets using `CASE` expressions.

```sql
SELECT 
    CASE
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 0 AND 1 THEN '00:00 - 02:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 2 AND 3 THEN '02:00 - 04:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 4 AND 5 THEN '04:00 - 06:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 6 AND 7 THEN '06:00 - 08:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 8 AND 9 THEN '08:00 - 10:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 10 AND 11 THEN '10:00 - 12:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 12 AND 13 THEN '12:00 - 14:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 14 AND 15 THEN '14:00 - 16:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 16 AND 17 THEN '16:00 - 18:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 18 AND 19 THEN '18:00 - 20:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 20 AND 21 THEN '20:00 - 22:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 22 AND 23 THEN '22:00 - 00:00'
    END AS time_slot,
    COUNT(order_id) AS order_count
FROM orders
GROUP BY time_slot
ORDER BY order_count DESC;
```

---

### 3. Retention Metrics: Average Order Value (AOV) for Repeat Customers
**Problem Statement:** Compute the Average Order Value (AOV) for customers who have placed more than 5 orders.

**Methodology:** Joins transactional data with customer profiles, aggregates order counts and average spend, and filters for repeat buyers using the `HAVING` clause.

```sql
SELECT
    c.customer_name,
    ROUND(AVG(o.total_amount)::NUMERIC, 2) AS aov,
    COUNT(o.order_id) AS total_orders
FROM orders AS o
JOIN customers AS c
    ON c.customer_id = o.customer_id
GROUP BY 1
HAVING COUNT(o.order_id) > 5
ORDER BY aov DESC;
```

---

### 4. Customer Segmentation: High-Value VIP Customers
**Problem Statement:** Identify high-value customers whose cumulative lifetime spend exceeds **1,000** currency units.

**Methodology:** Aggregates total revenue (`SUM(total_amount)`) per customer and isolates top-tier spenders via `HAVING SUM(o.total_amount) > 1000`.

```sql
SELECT
    c.customer_id,
    c.customer_name,
    ROUND(SUM(o.total_amount)::NUMERIC, 2) AS total_spent,
    COUNT(o.order_id) AS total_orders
FROM orders AS o
JOIN customers AS c
    ON c.customer_id = o.customer_id
GROUP BY 1, 2
HAVING SUM(o.total_amount) > 1000
ORDER BY total_spent DESC;
```

---

### 5. Operational Bottlenecks: Unfulfilled & Undelivered Orders
**Problem Statement:** Identify restaurants with placed orders that lack a corresponding delivery record, highlighting potential kitchen cancellations or rider dispatch gaps.

**Methodology:** Executes an anti-join pattern (`LEFT JOIN` on `deliveries` combined with `WHERE d.delivery_id IS NULL`) to isolate unfulfilled transactions by restaurant and city.

```sql
SELECT 
    r.restaurant_name,
    r.city,
    COUNT(o.order_id) AS cnt_not_delivered_orders 
FROM orders AS o
LEFT JOIN restaurants AS r
    ON r.restaurant_id = o.restaurant_id
LEFT JOIN deliveries AS d
    ON d.order_id = o.order_id
WHERE d.delivery_id IS NULL
GROUP BY 1, 2
ORDER BY cnt_not_delivered_orders DESC;
```

---

## 🛠️ Key SQL Techniques Used

| Category | SQL Features & Functions |
| :--- | :--- |
| **Database Modeling** | `PRIMARY KEY`, `FOREIGN KEY`, Referential Integrity Constraints |
| **Window Functions** | `DENSE_RANK() OVER (ORDER BY ...)` for tie-safe ranking |
| **Joins & Set Operations** | `INNER JOIN`, `LEFT JOIN`, Anti-Join filtering (`IS NULL`) |
| **Date & Time Manipulation** | `EXTRACT()`, `INTERVAL` arithmetic, dynamic date subqueries |
| **Aggregations & Filtering** | `GROUP BY`, `HAVING`, `COUNT()`, `SUM()`, `AVG()`, `CASE WHEN` |

---

## 💡 Strategic Recommendations

1. **Dynamic Fleet Allocation:** Surge rider availability during top-performing 2-hour windows identified in **Query 2** to reduce delivery wait times and prevent unfulfilled orders.
2. **VIP Loyalty Tiering:** Target high-spending customers (`total_spent > 1000` from **Query 4**) and high-frequency buyers (`total_orders > 5` from **Query 3**) with personalized Zomato Gold perks and dish-specific discounts based on order history (**Query 1**).
3. **Restaurant SLA Audits:** Conduct operational reviews with restaurants topping the undelivered orders list (**Query 5**) to resolve kitchen bottlenecks or rider handoff delays.

---

## 🚀 Getting Started

1. **Clone the Repository:**
   ```bash
   git clone https://github.com/your-username/zomato-sql-data-analysis.git
   cd zomato-sql-data-analysis
   ```
2. **Initialize the Database:**
   Open **pgAdmin** or `psql`, create a new database named `zomato_db`, and execute the schema creation block in `schemas.sql`.
3. **Import Datasets:**
   Import the CSV files in the following sequence to respect foreign key constraints:
   `customers.csv` $\rightarrow$ `restaurants.csv` $\rightarrow$ `riders.csv` $\rightarrow$ `orders.csv` $\rightarrow$ `deliveries.csv`.
4. **Run Analysis:**
   Execute queries `Q1` through `Q5` to reproduce the analytical findings.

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

-- ============================================================
-- E-Commerce Sales & Customer Analytics (SQL Project)
-- Author: Saurav Rajput
-- Tools: MySQL / PostgreSQL / SQLite compatible
-- ============================================================



-- 1. CREATE TABLES

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50),
    signup_date DATE
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    order_date DATE,
    quantity INT,
    discount DECIMAL(5,2), -- percentage e.g. 10.00 = 10%
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 2. INSERT SAMPLE DATA

INSERT INTO customers VALUES
(1, 'Aarav Sharma', 'Mumbai', '2025-01-10'),
(2, 'Priya Verma', 'Pune', '2025-01-18'),
(3, 'Rohan Kulkarni', 'Bengaluru', '2025-02-05'),
(4, 'Sneha Patel', 'Delhi', '2025-02-20'),
(5, 'Vikram Singh', 'Mumbai', '2025-03-12'),
(6, 'Ananya Iyer', 'Chennai', '2025-03-25');

INSERT INTO products VALUES
(101, 'Wireless Mouse', 'Electronics', 799.00),
(102, 'Mechanical Keyboard', 'Electronics', 2499.00),
(103, 'Laptop Stand', 'Accessories', 1299.00),
(104, 'USB-C Hub', 'Accessories', 1599.00),
(105, 'Noise Cancelling Headphones', 'Electronics', 4999.00),
(106, 'Ergonomic Desk Mat', 'Accessories', 699.00);

INSERT INTO orders VALUES
(1001, 1, 105, '2025-04-01', 1, 10.00),
(1002, 2, 102, '2025-04-03', 1, 5.00),
(1003, 1, 101, '2025-04-05', 2, 0.00),
(1004, 3, 104, '2025-04-10', 1, 15.00),
(1005, 4, 103, '2025-04-15', 2, 0.00),
(1006, 2, 106, '2025-05-02', 3, 5.00),
(1007, 5, 105, '2025-05-08', 1, 0.00),
(1008, 3, 102, '2025-05-14', 1, 10.00),
(1009, 1, 104, '2025-05-20', 1, 0.00),
(1010, 6, 101, '2025-06-01', 2, 5.00),
(1011, 4, 105, '2025-06-10', 1, 10.00),
(1012, 5, 103, '2025-06-18', 1, 0.00);


-- ============================================================
-- 3. BUSINESS ANALYSIS QUERIES
-- ============================================================

-- Q1: Total Revenue (after discounts), Total Orders, and Total Units Sold
SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o.quantity) AS total_units_sold,
    ROUND(SUM(p.price * o.quantity * (1 - o.discount / 100.0)), 2) AS total_revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id;


-- Q2: Revenue Breakdown by Product Category

SELECT
    p.category,
    COUNT(o.order_id) AS orders_count,
    ROUND(SUM(p.price * o.quantity * (1 - o.discount / 100.0)), 2) AS category_revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;

-- Q3: Top 3 Best-Selling Products by Revenue
SELECT
    p.product_name,
    SUM(o.quantity) AS units_sold,
    ROUND(SUM(p.price * o.quantity * (1 - o.discount / 100.0)), 2) AS revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.product_name
ORDER BY revenue DESC
LIMIT 3;


-- Q4: City-wise Revenue & Customer Count

SELECT
    c.city,
    COUNT(DISTINCT c.customer_id) AS customers,
    ROUND(SUM(p.price * o.quantity * (1 - o.discount / 100.0)), 2) AS city_revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN products p ON o.product_id = p.product_id
GROUP BY c.city
ORDER BY city_revenue DESC;



-- Q5: Monthly Revenue Trend
SELECT
    SUBSTR(o.order_date, 1, 7) AS order_month,
    COUNT(o.order_id) AS monthly_orders,
    ROUND(SUM(p.price * o.quantity * (1 - o.discount / 100.0)), 2) AS monthly_revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY order_month
ORDER BY order_month;


-- Q6: Average Order Value (AOV)
SELECT
    ROUND(AVG(order_total), 2) AS avg_order_value
FROM (
    SELECT
        o.order_id,
        SUM(p.price * o.quantity * (1 - o.discount / 100.0)) AS order_total
    FROM orders o
    JOIN products p ON o.product_id = p.product_id
    GROUP BY o.order_id
) t;



-- Q7: Customer Segmentation (High / Medium / Low Value using CASE & CTE)
WITH customer_spend AS (
    SELECT
        c.customer_name,
        ROUND(SUM(p.price * o.quantity * (1 - o.discount / 100.0)), 2) AS total_spent
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN products p ON o.product_id = p.product_id
    GROUP BY c.customer_name
)
SELECT
    customer_name,
    total_spent,
    CASE
        WHEN total_spent >= 6000 THEN 'High Value'
        WHEN total_spent >= 3000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM customer_spend
ORDER BY total_spent DESC;



-- Q8: Repeat Customers (Customers with more than 1 order)
SELECT
    c.customer_name,
    COUNT(o.order_id) AS order_count
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_name
HAVING COUNT(o.order_id) > 1
ORDER BY order_count DESC;



-- Q9: Rank Products Within Each Category by Revenue (Window Function)
WITH product_rev AS (
    SELECT
        p.category,
        p.product_name,
        ROUND(SUM(p.price * o.quantity * (1 - o.discount / 100.0)), 2) AS revenue
    FROM orders o
    JOIN products p ON o.product_id = p.product_id
    GROUP BY p.category, p.product_name
)
SELECT
    category,
    product_name,
    revenue,
    RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS category_rank
FROM product_rev;



-- Q10: Total Discount Impact (Revenue Lost to Discounts)
SELECT
    ROUND(SUM(p.price * o.quantity), 2) AS gross_revenue,
    ROUND(SUM(p.price * o.quantity * (o.discount / 100.0)), 2) AS total_discount_given,
    ROUND(SUM(p.price * o.quantity * (1 - o.discount / 100.0)), 2) AS net_revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id;
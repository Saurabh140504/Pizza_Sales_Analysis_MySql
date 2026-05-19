--  Project Name : Pizza Sales Analysis using SQL
--  Author       : Saurabh  Chaudhari
--  Tools Used   : MySQL

-- DATABASE CREATION
CREATE DATABASE pizzahut;

USE pizzahut;

-- TABLE CREATION
CREATE TABLE orders (
    order_id INT PRIMARY KEY NOT NULL,
    order_date DATE NOT NULL,
    order_time TIME NOT NULL
);

CREATE TABLE orders_details (
    order_details_id INT PRIMARY KEY NOT NULL,
    order_id INT NOT NULL,
    pizza_id TEXT NOT NULL,
    quantity INT NOT NULL
);

-- DATA PREVIEW
SELECT * FROM orders;
SELECT * FROM pizzas;
SELECT * FROM pizza_types;
SELECT * FROM orders_details;

-- Retrieve the total number of orders placed
SELECT 
    COUNT(*) AS total_orders_placed
FROM orders;

-- Calculate the total revenue generated
SELECT 
    ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM orders_details od
JOIN pizzas p
    ON od.pizza_id = p.pizza_id;

-- Identify the highest-priced pizza
SELECT 
    pt.name,
    p.price
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
ORDER BY p.price DESC
LIMIT 1;

-- Identify the most common pizza name ordered
SELECT 
    pt.name,
    SUM(od.quantity) AS total_quantity
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
JOIN orders_details od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY total_quantity DESC
LIMIT 5;

-- Identify the most common pizza size ordered
SELECT 
    p.size,
    COUNT(od.quantity) AS total_orders
FROM pizzas p
JOIN orders_details od
    ON od.pizza_id = p.pizza_id
GROUP BY p.size
ORDER BY total_orders DESC
LIMIT 1;

-- List the top 5 most ordered pizza types
SELECT 
    pt.name,
    SUM(od.quantity) AS quantity
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
JOIN orders_details od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY quantity DESC
LIMIT 5;

-- Find total quantity sold by pizza category
SELECT 
    pt.category,
    SUM(od.quantity) AS total_quantity
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
JOIN orders_details od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.category
ORDER BY total_quantity DESC;

-- Determine order distribution by hour
SELECT 
    HOUR(order_time) AS order_hour,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_hour
ORDER BY order_hour;

-- Category-wise pizza distribution
SELECT 
    category,
    COUNT(name) AS total_pizzas
FROM pizza_types
GROUP BY category
ORDER BY total_pizzas DESC;

-- Calculate average pizzas ordered per day
SELECT 
    ROUND(AVG(quantity), 0) AS avg_pizzas_per_day
FROM
(
    SELECT 
        o.order_date,
        SUM(od.quantity) AS quantity
    FROM orders o
    JOIN orders_details od
        ON o.order_id = od.order_id
    GROUP BY o.order_date
) AS daily_orders;

-- Top 3 pizzas based on revenue
SELECT 
    pt.name,
    ROUND(SUM(od.quantity * p.price), 2) AS revenue
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
JOIN orders_details od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY revenue DESC
LIMIT 3;

-- Percentage contribution of each category to revenue
SELECT 
    pt.category,
    ROUND(
        SUM(od.quantity * p.price) /
        (
            SELECT 
                SUM(od2.quantity * p2.price)
            FROM orders_details od2
            JOIN pizzas p2
                ON od2.pizza_id = p2.pizza_id
        ) * 100,
        2
    ) AS revenue_percentage
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
JOIN orders_details od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.category
ORDER BY revenue_percentage DESC;

-- Analyze cumulative revenue over time
SELECT 
    order_date,
    ROUND(
        SUM(revenue) OVER (ORDER BY order_date),
        2
    ) AS cumulative_revenue
FROM
(
    SELECT 
        o.order_date,
        SUM(od.quantity * p.price) AS revenue
    FROM orders o
    JOIN orders_details od
        ON o.order_id = od.order_id
    JOIN pizzas p
        ON od.pizza_id = p.pizza_id
    GROUP BY o.order_date
) AS sales;

-- Top 3 pizzas by revenue within each category
SELECT 
    category,
    name,
    revenue
FROM
(
    SELECT 
        category,
        name,
        revenue,
        RANK() OVER (
            PARTITION BY category
            ORDER BY revenue DESC
        ) AS ranking
    FROM
    (
        SELECT 
            pt.category,
            pt.name,
            SUM(od.quantity * p.price) AS revenue
        FROM pizza_types pt
        JOIN pizzas p
            ON pt.pizza_type_id = p.pizza_type_id
        JOIN orders_details od
            ON od.pizza_id = p.pizza_id
        GROUP BY pt.category, pt.name
    ) AS category_revenue
) AS ranked_pizzas
WHERE ranking <= 3;

-- Average Order Value
SELECT 
    ROUND(
        SUM(od.quantity * p.price) /
        COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM orders o
JOIN orders_details od
    ON o.order_id = od.order_id
JOIN pizzas p
    ON od.pizza_id = p.pizza_id;

-- Total Quantity Sold
SELECT 
    SUM(quantity) AS total_pizzas_sold
FROM orders_details;

-- Revenue by Pizza Size
SELECT 
    p.size,
    ROUND(SUM(od.quantity * p.price), 2) AS revenue
FROM pizzas p
JOIN orders_details od
    ON od.pizza_id = p.pizza_id
GROUP BY p.size
ORDER BY revenue DESC;

--                                                                END OF PROJECT

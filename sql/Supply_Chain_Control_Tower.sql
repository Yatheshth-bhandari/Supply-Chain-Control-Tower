-- ===========================================================
-- Supply Chain Control Tower
-- Business Analysis SQL Queries
-- Database: MySQL
-- ===========================================================

USE supply_chain_control_tower;

-- Query 1: Executive Business KPI Summary
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT product_card_id) AS total_products,
    ROUND(SUM(sales),2) AS total_sales,
    ROUND(SUM(benefit_per_order),2) AS total_profit
FROM fact_orders;


-- Query 2: Top 10 Products by Sales Revenue
SELECT
    p.product_name,
    ROUND(SUM(f.sales),2) AS total_sales
FROM fact_orders f
JOIN dim_products p
ON f.product_card_id = p.product_card_id
GROUP BY p.product_name
ORDER BY total_sales DESC
LIMIT 10;


-- Query 3: Sales Revenue by Product Category
SELECT
    c.category_name,
    ROUND(SUM(f.sales),2) AS revenue
FROM fact_orders f
JOIN dim_categories c
ON f.category_id = c.category_id
GROUP BY c.category_name
ORDER BY revenue DESC;


-- Query 4: Total Profit by Department
SELECT
    d.department_name,
    ROUND(SUM(f.benefit_per_order),2) AS total_profit
FROM fact_orders f
JOIN dim_departments d
ON f.department_id = d.department_id
GROUP BY d.department_name
ORDER BY total_profit DESC;


-- Query 5: Top 10 Customers by Total Spending
SELECT
    c.customer_fname,
    c.customer_lname,
    ROUND(SUM(f.sales),2) AS total_spent
FROM fact_orders f
JOIN dim_customers c
ON f.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_fname, c.customer_lname
ORDER BY total_spent DESC
LIMIT 10;


-- Query 6: Top 10 Cities by Sales Revenue
SELECT
    c.customer_city,
    ROUND(SUM(f.sales),2) AS total_sales
FROM fact_orders f
JOIN dim_customers c
ON f.customer_id = c.customer_id
GROUP BY c.customer_city
ORDER BY total_sales DESC
LIMIT 10;


-- Query 7: Sales and Profit by Country
SELECT
    c.customer_country,
    ROUND(SUM(f.sales),2) AS total_sales,
    ROUND(SUM(f.benefit_per_order),2) AS total_profit
FROM fact_orders f
JOIN dim_customers c
ON f.customer_id = c.customer_id
GROUP BY c.customer_country
ORDER BY total_sales DESC;


-- Query 8: Year-wise Sales Trend
SELECT
    YEAR(order_date_dateorders) AS year,
    ROUND(SUM(sales),2) AS total_sales
FROM fact_orders
GROUP BY YEAR(order_date_dateorders)
ORDER BY year;


-- Query 9: Monthly Sales Trend
SELECT
    YEAR(order_date_dateorders) AS year,
    MONTH(order_date_dateorders) AS month,
    ROUND(SUM(sales),2) AS total_sales
FROM fact_orders
GROUP BY YEAR(order_date_dateorders),
         MONTH(order_date_dateorders)
ORDER BY year, month;


-- Query 10: Monthly Profit Trend
SELECT
    YEAR(order_date_dateorders) AS year,
    MONTH(order_date_dateorders) AS month,
    ROUND(SUM(benefit_per_order),2) AS total_profit
FROM fact_orders
GROUP BY YEAR(order_date_dateorders),
         MONTH(order_date_dateorders)
ORDER BY year, month;


-- Query 11: Shipping Mode Performance Analysis
SELECT
    shipping_mode,
    COUNT(*) AS total_orders,
    ROUND(SUM(sales),2) AS total_sales,
    ROUND(AVG(days_for_shipping_real),2) AS avg_delivery_days
FROM fact_orders
GROUP BY shipping_mode
ORDER BY total_sales DESC;


-- Query 12: Delivery Status Performance
SELECT
    delivery_status,
    COUNT(*) AS total_orders,
    ROUND(AVG(days_for_shipping_real),2) AS avg_delivery_days
FROM fact_orders
GROUP BY delivery_status
ORDER BY total_orders DESC;


-- Query 13: Average Order Value
SELECT
    ROUND(AVG(sales),2) AS average_order_value
FROM fact_orders;

-- Query 14: Top 10 Most Profitable Products
SELECT 
    p.product_name,
    ROUND(SUM(f.benefit_per_order), 2) AS total_profit
FROM
    fact_orders f
        JOIN
    dim_products p ON f.product_card_id = p.product_card_id
GROUP BY p.product_name
ORDER BY total_profit DESC
LIMIT 10;


-- Query 15: Top 5 Products within Each Category 
SELECT *
FROM (
    SELECT
        c.category_name,
        p.product_name,
        ROUND(SUM(f.sales),2) AS total_sales,
        RANK() OVER (
            PARTITION BY c.category_name
            ORDER BY SUM(f.sales) DESC
        ) AS product_rank
    FROM fact_orders f
    JOIN dim_products p
        ON f.product_card_id = p.product_card_id
    JOIN dim_categories c
        ON f.category_id = c.category_id
    GROUP BY c.category_name, p.product_name
) ranked_products
WHERE product_rank <= 5;



-- Query 16: Top 10 Customers using DENSE_RANK()
SELECT *
FROM (
    SELECT
        c.customer_fname,
        c.customer_lname,
        ROUND(SUM(f.sales),2) AS total_spent,
        DENSE_RANK() OVER (
            ORDER BY SUM(f.sales) DESC
        ) AS customer_rank
    FROM fact_orders f
    JOIN dim_customers c
        ON f.customer_id = c.customer_id
    GROUP BY c.customer_id, c.customer_fname, c.customer_lname
) ranked_customers
WHERE customer_rank <= 10;


-- Query 17: Best Selling Product using ROW_NUMBER()
SELECT *
FROM (
    SELECT
        p.product_name,
        ROUND(SUM(f.sales),2) AS total_sales,
        ROW_NUMBER() OVER (
            ORDER BY SUM(f.sales) DESC
        ) AS rn
    FROM fact_orders f
    JOIN dim_products p
        ON f.product_card_id = p.product_card_id
    GROUP BY p.product_name
) t
WHERE rn = 1;


-- Query 18: Orders Above Average Sales Value (Subquery)
SELECT
    order_id,
    sales
FROM fact_orders
WHERE sales >
(
    SELECT AVG(sales)
    FROM fact_orders
)
ORDER BY sales DESC;


-- Query 19: Order Value Segmentation using CASE Statement
SELECT
    order_id,
    sales,
    CASE
        WHEN sales >= 500 THEN 'High Value'
        WHEN sales >= 200 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS order_category
FROM fact_orders;


-- Query 20: Late Delivery Percentage
SELECT
    ROUND(
        100 * SUM(CASE WHEN late_delivery_risk = 1 THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM fact_orders;



-- Query 21: Order Status Distribution
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM fact_orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- Query 22: Average Profit by Shipping Mode
SELECT
    shipping_mode,
    ROUND(AVG(benefit_per_order),2) AS avg_profit
FROM fact_orders
GROUP BY shipping_mode
ORDER BY avg_profit DESC;


-- Query 23: Top 5 Categories by Profit
SELECT
    c.category_name,
    ROUND(SUM(f.benefit_per_order),2) AS total_profit
FROM fact_orders f
JOIN dim_categories c
ON f.category_id = c.category_id
GROUP BY c.category_name
ORDER BY total_profit DESC
LIMIT 5;

-- Query 24: Monthly Order Volume Trend
SELECT
    YEAR(order_date_dateorders) AS year,
    MONTH(order_date_dateorders) AS month,
    COUNT(*) AS total_orders
FROM fact_orders
GROUP BY YEAR(order_date_dateorders),
         MONTH(order_date_dateorders)
ORDER BY year, month;
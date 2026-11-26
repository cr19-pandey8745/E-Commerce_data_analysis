USE E_Commerce_Project;

SELECT * FROM customers LIMIT 10;
SELECT * FROM order_items LIMIT 10;
SELECT * FROM orders LIMIT 10;
SELECT * FROM products LIMIT 10;

SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM order_items;

-- 1. What is our total revenue so far ?
SELECT ROUND(SUM(quantity * unit_price),2) as total_revenue
FROM order_items;

-- 2. How many total orders have we received ?
SELECT COUNT(*) as total_orders
FROM orders;

-- 3. How many total customers do we have ?
SELECT COUNT(*) as total_customers
FROM customers;

-- 4. How many total products do we sell ?
SELECT COUNT(*) as total_products
FROM products;

-- 5. What is the average amount a customer spends per order ?
SELECT ROUND(SUM(quantity * unit_price) / COUNT(DISTINCT order_id),2)
    as avg_order_value
FROM order_items;

-- 6. What are the top 5 best-selling products ?
SELECT p.product_name , SUM(oi.quantity) as total_qty
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY  p.product_name 
ORDER BY total_qty DESC
LIMIT 5;

-- 7. Which category is generating the most revenue ?
SELECT p.category , ROUND(SUM(oi.quantity * oi.unit_price), 2) as revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category 
ORDER BY revenue DESC;

-- 8. Who are our top 5 most valuable customers ?
SELECT c.customer_name , ROUND(SUM(oi.quantity * oi.unit_price),2) as rev
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY  c.customer_name 
ORDER BY rev DESC
LIMIT 5;

-- 9. How has our revenue trended month by month ?
SELECT date_format(o.order_date , '%y - %m') as month,
    ROUND(SUM(oi.quantity * oi.unit_price)) as rev
FROM orders o
JOIN  order_items oi ON O.order_id = oi.order_id
GROUP BY month
ORDER BY month DESC;

-- 10. Which city is generating the most sales ?
SELECT c.city , ROUND(SUM(oi.quantity * oi.unit_price),2) as rev
FROM customers c 
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.city 
ORDER BY rev DESC;

-- 11. Which customers purchase repeatedly ?
SELECT customer_id, COUNT(order_id) as total_orders
FROM orders
GROUP BY customer_id
HAVING COUNT(order_id) > 1
ORDER BY total_orders DESC;

-- 12. Which customers have never placed an order ?
SELECT c.customer_id , c.customer_name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE order_id IS NULL;

-- 13. Which customers have been inactive in the last 90 days ?
SELECT c.customer_id , c.customer_name , MAX(o.order_date) as last_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id , c.customer_name 
HAVING MAX(o.order_date) < '26-04-30' OR  MAX(o.order_date) IS NULL
ORDER BY last_date;

-- 14. What is the best selling category ?
SELECT p.category , SUM(oi.quantity) as unit_sold
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.category 
ORDER BY unit_sold DESC
LIMIT 1;

-- 15. Which product generates the highest revenue ?
SELECT p.product_name , ROUND(SUM(oi.quantity * oi.unit_price),2) as rev
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_name 
ORDER BY rev DESC
LIMIT 1;

-- 16. Which product generates the lowest revenue ?
SELECT p.product_name , ROUND(SUM(oi.quantity * oi.unit_price),2) as rev
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_name 
ORDER BY rev ASC
LIMIT 1;

-- 17. On average, how many products are bought per order ?
SELECT ROUND(AVG(product_count),2) as avg_products_per_order
FROM(
SELECT order_id , SUM(quantity) as product_count
FROM order_items
GROUP BY order_id) t;

-- 18. Which orders are worth more than 10,000 ?
SELECT order_id , ROUND(SUM(quantity * unit_price),2) as order_value
FROM order_items
GROUP BY order_id
HAVING SUM(quantity * unit_price) > 10000
ORDER BY order_value DESC
LIMIT 10;

-- 19. Which customers have the highest average order value ?
SELECT customer_id, ROUND(AVG(order_value),2) as avg_order_value
FROM(
SELECT o.customer_id , o.order_id , SUM(oi.quantity * oi.unit_price) 
    as order_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.customer_id , o.order_id ) t
GROUP BY customer_id
ORDER BY avg_order_value DESC
LIMIT 3 ;

-- 20. What are the top 3 cities by revenue ?
SELECT c.city , ROUND(SUM(oi.quantity * oi.unit_price),2) as rev
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.city 
ORDER BY rev DESC
LIMIT 3;

-- 21. How are customers ranked based on revenue ?
WITH customer_rev AS (
    SELECT o.customer_id, SUM(oi.quantity * oi.unit_price) as rev
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.customer_id
    )
SELECT customer_id, ROUND(rev,2) as revenue,
DENSE_RANK() OVER(ORDER BY rev DESC) as rev_rank
FROM customer_rev
ORDER BY rev_rank
LIMIT 10;

-- 22. What is the top selling product in each category ?
WITH product_sales AS (
    SELECT p.category, p.product_name, SUM(oi.quantity) as total_sold
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_name )
SELECT category , product_name ,  total_sold
FROM (
SELECT * , ROW_NUMBER() OVER (PARTITION BY category ORDER BY total_sold) 
    as rnk
FROM product_sales ) t
WHERE rnk = 1;

-- 23. How has our revenue accumulated over time - running total ?
WITH daily_sales AS (
SELECT o.order_date , SUM(oi.quantity * oi.unit_price) as daily_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_date )
SELECT order_date , daily_revenue,
    SUM(daily_revenue) OVER (ORDER BY order_date) as running_rev
FROM daily_sales
ORDER BY order_date
LIMIT 10;

-- 24. When was each customer's previous order placed ?
SELECT customer_id , order_id , order_date,
    LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS
    previous_order_date
FROM orders
ORDER BY customer_id , order_date
LIMIT 20;

-- 25. When was each customer's next order palced , if any ?
SELECT customer_id , order_id , order_date,
    LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS
    next_order_date
FROM orders
ORDER BY customer_id , order_date
LIMIT 20;

-- 26. How many days are there between a customer's consecutive orders ?
SELECT customer_id , order_date,
    DATEDIFF(order_date , LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date))
    as days_between_orders
FROM orders
ORDER BY customer_id , order_date
LIMIT 20;

-- 27. Who are the top 3 customers by revenue ?
WITH customer_rev AS (
    SELECT o.customer_id , SUM(oi.quantity * oi.unit_price) as revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.customer_id )
SELECT customer_id , ROUND(revenue,2) as rev , rnk
FROM(
    SELECT *, DENSE_RANK() OVER ( ORDER BY revenue DESC) as rnk
    FROM customer_rev ) t
    WHERE rnk <= 3;
    
-- 28. What percentage does each product contribute to total revenue ?
WITH product_revenue AS (
    SELECT p.product_name , SUM(oi.quantity * oi.unit_price) as revenue
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.product_name )
SELECT product_name , revenue ,
    ROUND(revenue * 100 / SUM(revenue) OVER (),2) as revenue_percentage
    FROM product_revenue
    ORDER BY revenue DESC
    LIMIT 20;
    
-- 29. What is the month-over-month revenue growth ?
WITH monthly_sales AS (
    SELECT DATE_FORMAT(o.order_date , '%y - %m') as month,
    SUM(oi.quantity * oi.unit_price) as revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY month )
SELECT month , revenue ,
    ROUND(LAG(revenue) OVER(ORDER BY month),2) as previous_month_revenue,
    ROUND(100 * (revenue - LAG(revenue) OVER(ORDER BY month)) / LAG(revenue)
        OVER (ORDER BY month),2) as growth_percentage
    FROM monthly_sales
    ORDER BY month;
    
-- 30. What was each customer's highest value order ?
WITH order_values AS (
    SELECT o.customer_id , o.order_id , SUM(oi.quantity * oi.unit_price) as order_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.customer_id , o.order_id 
    )

SELECT customer_id , order_id , order_value
FROM (
SELECT *, ROW_NUMBER() OVER(PARTITION BY customer_id ORDER BY order_value DESC)
as rnk
FROM order_values 
) t
WHERE rnk = 1
ORDER BY order_value DESC
LIMIT 10;

-- 31. What is each customer's lifetime value -- CLV ?
SELECT o.customer_id , SUM(oi.quantity * oi.unit_price) as customer_lifetime_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.customer_id 
ORDER BY customer_lifetime_value DESC
LIMIT 10;

-- 32. What percentage of customers make repeat purchases ?
WITH customer_orders AS (
    SELECT customer_id , COUNT(*) as total_orders
    FROM orders
    GROUP BY customer_id
    )
SELECT ROUND(100.0 * COUNT(CASE WHEN total_orders > 1 THEN 1 END)/ COUNT(*),2)
    as repeat_purchase_rate
FROM customer_orders;

-- 33. How many customers are new vs returning ?
WITH first_order AS (
    SELECT customer_id , MIN(order_date) as first_order_date
    FROM orders
    GROUP BY customer_id
    )
    
SELECT 
    CASE WHEN o.order_date = f.first_order_date THEN 'New Customer'
    ELSE 'Returning Customer' END AS customer_type,
    COUNT(*) as total_orders
FROM orders o
JOIN first_order f ON o.customer_id = f.customer_id
GROUP BY customer_type;

-- 34. How many customers were active each month -- retention ?
WITH monthly_orders AS (
    SELECT DISTINCT customer_id , DATE_FORMAT(order_date , '%y - %m') as order_month
    FROM orders
    )

SELECT order_month , COUNT(DISTINCT customer_id) as active_customers
FROM monthly_orders
GROUP BY order_month
ORDER BY order_month;

-- 35. Which customers purchase from more than one category ?
SELECT o.customer_id , COUNT(DISTINCT p.category) as categories_purchase
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
GROUP BY o.customer_id 
HAVING COUNT(DISTINCT p.category) > 1
ORDER BY categories_purchase DESC; 

-- 36. Which two products are most frequently purchased together ?
SELECT oi1.product_id as product1 , oi2.product_id as product2 , COUNT(*) as 
purchase_count
FROM order_items oi1
JOIN order_items oi2 
    ON oi1.order_id = oi2.order_id
    AND oi1.product_id < oi2.product_id
GROUP BY oi1.product_id , oi2.product_id 
ORDER BY purchase_count DESC
LIMIT 10;

-- 37. On average, how many days pass between a customer's orders ?
WITH customer_orders AS (
    SELECT customer_id , order_date ,
    LAG(order_date) OVER(PARTITION BY customer_id ORDER BY order_date) as
    previous_order
    FROM orders
    )
SELECT customer_id ,
    ROUND(AVG(DATEDIFF(order_date , previous_order)),2) as avg_days_orders
    FROM customer_orders
    WHERE previous_order IS NOT NULL
    GROUP BY customer_id 
    ORDER BY  avg_days_orders
    LIMIT 10;
    
    
-- Which product category is growing the fastest ?
WITH monthly_category_sales AS (
    SELECT DATE_FORMAT(o.order_date , '%y - %m') as month_name,
    p.category , SUM(oi.quantity * oi.unit_price) as revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    GROUP BY month_name , p.category
    )

SELECT month_name , category , ROUND(revenue , 2) as rev,
ROUND( revenue - LAG(revenue) OVER (PARTITION BY category ORDER BY month_name) ,2)as
revenue_growth
FROM monthly_category_sales
ORDER BY revenue_growth DESC
LIMIT 10;

-- 39. Which customers are at risk of churn(skip) ?
SELECT customer_id , MAX(order_date) as last_order_date
FROM orders
GROUP BY customer_id 
HAVING MAX(order_date) < '2026-04-30'
ORDER BY  last_order_date
LIMIT 10;

-- 40 How do customers look based on RFM -- Recency , Frequency , Monetary -- Analysis ?
SELECT o.customer_id ,
    DATEDIFF('2026-07-30' , MAX(o.order_date)) as recency_days,
    COUNT(DISTINCT o.order_id) as frequency,
    SUM(oi.quantity * oi.unit_price) as monetary
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.customer_id 
ORDER BY monetary DESC
LIMIT 10;

-- 41. What is the daily sales trend ?
SELECT o.order_date , SUM(oi.quantity * oi.unit_price) as daily_revenue
FROM orders o 
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_date 
ORDER BY  o.order_date 
LIMIT 10;

-- 42. What are the top 10 best selling products ?
SELECT p.product_name , SUM(oi.quantity) as total_quantity
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_name 
ORDER BY total_quantity DESC
LIMIT 10;

-- 43. Who are the top 10 customers by revenue ?
SELECT c.customer_name , SUM(oi.quantity * oi.unit_price) as revenue
FROM customers c 
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_name 
ORDER BY revenue DESC
LIMIT 10;

-- 44. How much revenue comes from male vs female customers ?
SELECT c.gender , SUM(oi.quantity * oi.unit_price) as revenue
FROM customers c 
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.gender
ORDER BY revenue DESC;

-- 45. What is our customer churn rate ?
WITH customer_status AS (
    SELECT customer_id , MAX(order_date) as last_order_date,
    CASE WHEN MAX(order_date) < '2026-04-30' THEN 1 ELSE 0 END AS is_churned
    FROM orders
    GROUP BY customer_id 
    )
    
SELECT ROUND( 100 * SUM(is_churned)/ COUNT(*) , 2) as churn_rate_per
FROM customer_status;

-- 46. What percentage of orders get cancelled ?
SELECT ROUND( 100 * COUNT(CASE WHEN order_status = 'Cancelled' THEN 1 END)/
COUNT(*), 2) as cancellation_rate_per
FROM orders;

-- 47. How many orders were delivered vs cancelled ?
SELECT order_status , COUNT(*) as total_orders
FROM orders
WHERE order_status IN ("Delivered","Cancelled")
GROUP BY order_status;

-- 48. What is worst selling category ?
SELECT p.category , SUM(oi.quantity) as units_sold
FROM products p 
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.category 
ORDER BY units_sold
limit 1;

-- 49. What is the most expensive product sold ?
SELECT product_name , unit_price
FROM products
ORDER BY unit_price DESC
LIMIT 1;

-- 50 Which month had the highest revenue ?
WITH monthly_revenue AS (
    SELECT DATE_FORMAt(o.order_date , '%y - %m') as month_data,
    SUM(oi.quantity * oi.unit_price) as revenue
    FROM orders o 
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY month_data
    )
    
SELECT month_data , revenue
FROM monthly_revenue
ORDER BY revenue DESC
LIMIT 1;

-- 51. How many new customers were acquired each month ?
WITH first_orders AS (
    SELECT customer_id , MIN(order_date) as first_order_date
    FROM orders
    GROUP BY customer_id 
    )
    
SELECT DATE_FORMAT( first_order_date , '%Y - %m') as acquisition_month , COUNT(customer_id)
as new_customers 
FROM first_orders
GROUP BY acquisition_month
ORDER BY acquisition_month;

-- 52. What percentage does each category contribute to toal revenue ?
WITH category_revenue AS (
    SELECT p.category , SUM(oi.quantity * oi.unit_price) as revenue
    FROM products p 
    JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.category
    )
    
SELECT category , ROUND(revenue , 2) as rev , 
    ROUND( 100 * revenue / SUM(revenue) OVER(), 2) as rev_contribution_per
    FROM category_revenue
    ORDER BY rev DESC;
    





    




    
    

    

    





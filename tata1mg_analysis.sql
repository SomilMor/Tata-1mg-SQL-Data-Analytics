USE tata1mg_db;

-- Q1: October 2026 orders

SELECT COUNT(order_id) AS total_orders
FROM orders
WHERE YEAR(order_datetime) = 2026
  AND MONTH(order_datetime) = 10;

SELECT COUNT(order_id) AS delivered_orders
FROM orders
WHERE order_status = 'Delivered'
  AND YEAR(order_datetime) = 2026
  AND MONTH(order_datetime) = 10;

SELECT SUM(order_value) AS revenue
FROM orders
WHERE order_status = 'Delivered'
  AND YEAR(order_datetime) = 2026
  AND MONTH(order_datetime) = 10;

SELECT ROUND(SUM(order_value) / COUNT(order_id), 2) AS AOV
FROM orders
WHERE order_status = 'Delivered'
  AND YEAR(order_datetime) = 2026
  AND MONTH(order_datetime) = 10;


-- Q2: Top 10 cities by orders and their share of all orders

SELECT
    cities.city_name,
    COUNT(orders.order_id) AS total_orders,
    ROUND(
        COUNT(orders.order_id) /
        (SELECT COUNT(order_id) FROM orders) * 100,
        2
    ) AS percent_of_total
FROM cities
JOIN customers
    ON cities.city_id = customers.city_id
JOIN orders
    ON customers.customer_id = orders.customer_id
GROUP BY cities.city_id, cities.city_name
ORDER BY total_orders DESC
LIMIT 10;


-- Q3: Express orders delivered after 60 minutes

WITH cte1 AS (
    SELECT
        cities.city_name,
        TIMESTAMPDIFF(
            MINUTE,
            orders.order_datetime,
            orders.delivered_datetime
        ) AS minutes_taken
    FROM cities
    JOIN customers USING (city_id)
    JOIN orders USING (customer_id)
    WHERE orders.delivery_type = 'Express'
      AND orders.delivered_datetime IS NOT NULL
)
SELECT
    city_name,
    COUNT(minutes_taken) AS completed_express_orders,
    ROUND(
        SUM(minutes_taken > 60) / COUNT(minutes_taken) * 100,
        2
    ) AS percent_of_late_express
FROM cte1
GROUP BY city_name
ORDER BY percent_of_late_express DESC;


-- Q4: Fever & Cold sales by region, Sep-Oct 2025 and 2026

WITH cte1 AS (
    SELECT
        cities.region,
        orders.order_datetime,
        order_items.quantity * order_items.unit_price AS sales
    FROM cities
    JOIN customers USING (city_id)
    JOIN orders USING (customer_id)
    JOIN order_items USING (order_id)
    JOIN products USING (product_id)
    WHERE products.category = 'Fever & Cold'
      AND order_items.item_status = 'Fulfilled'
      AND orders.order_status = 'Delivered'
),
cte2025 AS (
    SELECT region, SUM(sales) AS sales_25
    FROM cte1
    WHERE order_datetime >= '2025-09-01'
      AND order_datetime < '2025-11-01'
    GROUP BY region
),
cte2026 AS (
    SELECT region, SUM(sales) AS sales_26
    FROM cte1
    WHERE order_datetime >= '2026-09-01'
      AND order_datetime < '2026-11-01'
    GROUP BY region
)
SELECT
    cte2025.region,
    cte2025.sales_25,
    cte2026.sales_26,
    ROUND(
        (cte2026.sales_26 - cte2025.sales_25) /
        cte2025.sales_25 * 100,
        2
    ) AS yoy_growth_pct
FROM cte2025
JOIN cte2026 USING (region)
ORDER BY yoy_growth_pct DESC;

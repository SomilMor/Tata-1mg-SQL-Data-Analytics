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

-- Q5: Weekly Fever Panel bookings and surges

WITH weekly AS (
    SELECT
        c.city_name,
        YEARWEEK(b.booking_datetime, 3) AS year_week,
        COUNT(*) AS bookings
    FROM lab_bookings b
    JOIN lab_tests t
        ON t.test_id = b.test_id
    JOIN phlebotomists ph
        ON ph.phlebotomist_id = b.phlebotomist_id
    JOIN cities c
        ON c.city_id = ph.city_id
    WHERE t.test_category = 'Fever Panel'
      AND b.booking_datetime >= '2026-08-01'
    GROUP BY c.city_name, YEARWEEK(b.booking_datetime, 3)
),
weekly_with_previous AS (
    SELECT
        city_name,
        year_week,
        bookings,
        LAG(bookings) OVER (
            PARTITION BY city_name
            ORDER BY year_week
        ) AS previous_week_bookings
    FROM weekly
)
SELECT
    city_name,
    year_week,
    previous_week_bookings,
    bookings,
    ROUND(
        (bookings - previous_week_bookings) /
        previous_week_bookings * 100,
        1
    ) AS wow_growth_pct
FROM weekly_with_previous
WHERE bookings >= 15
  AND previous_week_bookings IS NOT NULL
  AND (bookings - previous_week_bookings) / previous_week_bookings > 0.50
ORDER BY year_week, city_name;

-- Q6: Fever & Cold products marked out of stock

SELECT
    c.city_name,
    p.product_name,
    COUNT(DISTINCT oi.order_id) AS orders_affected,
    SUM(oi.quantity) AS units_lost
FROM order_items oi
JOIN orders o
    ON o.order_id = oi.order_id
JOIN products p
    ON p.product_id = oi.product_id
JOIN customers cu
    ON cu.customer_id = o.customer_id
JOIN cities c
    ON c.city_id = cu.city_id
WHERE oi.item_status = 'Out of Stock'
  AND p.category = 'Fever & Cold'
  AND o.order_datetime >= '2026-09-01'
  AND o.order_datetime < '2026-11-01'
GROUP BY c.city_name, p.product_name
HAVING COUNT(DISTINCT oi.order_id) >= 5
ORDER BY orders_affected DESC;

-- Q7: Top three phlebotomists per city, including ties

WITH performance AS (
    SELECT
        c.city_name,
        ph.phlebotomist_id,
        ph.phlebotomist_name,
        SUM(b.collection_status = 'Collected') AS collected,
        SUM(b.collection_status = 'Missed') AS missed
    FROM lab_bookings b
    JOIN phlebotomists ph
        ON ph.phlebotomist_id = b.phlebotomist_id
    JOIN cities c
        ON c.city_id = ph.city_id
    GROUP BY
        c.city_name,
        ph.phlebotomist_id,
        ph.phlebotomist_name
),
ranked AS (
    SELECT
        city_name,
        phlebotomist_name,
        collected,
        missed,
        DENSE_RANK() OVER (
            PARTITION BY city_name
            ORDER BY collected DESC
        ) AS ranking
    FROM performance
)
SELECT
    city_name,
    ranking,
    phlebotomist_name,
    collected,
    missed
FROM ranked
WHERE ranking <= 3
ORDER BY city_name, ranking;

-- Q8: Generic substitutions and customer savings by category

SELECT
    bought.category,
    COUNT(*) AS total_items,
    SUM(
        oi.substituted_from_product_id IS NOT NULL
        AND original.selling_price > oi.unit_price
    ) AS cheaper_generic_switches,
    ROUND(
        100 * SUM(
            oi.substituted_from_product_id IS NOT NULL
            AND original.selling_price > oi.unit_price
        ) / COUNT(*),
        2
    ) AS switched_pct,
    ROUND(
        SUM(
            CASE
                WHEN original.selling_price > oi.unit_price
                THEN (original.selling_price - oi.unit_price) * oi.quantity
                ELSE 0
            END
        ),
        2
    ) AS customer_savings
FROM order_items oi
JOIN products bought
    ON bought.product_id = oi.product_id
LEFT JOIN products original
    ON original.product_id = oi.substituted_from_product_id
WHERE oi.item_status = 'Fulfilled'
GROUP BY bought.category
ORDER BY customer_savings DESC;
# Tata 1mg SQL Analysis

I used MySQL to explore a simulated Tata 1mg dataset and answer eight questions about orders, city demand, delivery performance, lab activity, stock availability and generic substitutions.

This is a practice project using simulated data. It is not affiliated with or endorsed by Tata 1mg.

## Questions

1. How many orders were placed in October 2026? How many were delivered, and what were the revenue and average order value?
2. Which 10 cities had the most orders, and what percentage of all orders came from each?
3. What percentage of completed express orders in each city took more than 60 minutes?
4. How did Fever & Cold sales by region change between September–October 2025 and the same months in 2026?
5. Which cities had weekly increases of more than 50% in Fever Panel bookings from August 2026?
6. Which Fever & Cold products were out of stock in each city during September–October 2026?
7. Who were the top three phlebotomists in each city by completed collections, including ties?
8. How often were customers switched to a cheaper generic, and how much did they save by product category?

## Tables used

- `orders`
- `order_items`
- `products`
- `customers`
- `cities`
- `lab_bookings`
- `lab_tests`
- `phlebotomists`

## Results

- **October 2026 orders:** 1,800 orders were placed and 1,658 were delivered. Revenue from delivered orders was ₹1,897,452.05. The average order value for delivered orders was ₹1,144.42.
- **Orders by city:** Delhi had the most orders, with 5,022 (16.74%). Bengaluru had 4,501 (15.00%), and Mumbai had 3,929 (13.10%). Together, they accounted for 44.84% of all orders.
- **Express deliveries:** Pune had the highest rate of completed express orders taking more than 60 minutes at 28.22%. Delhi was next at 8.13%.
- **Fever & Cold sales:** Sales grew year over year in all five regions. North had the largest increase at 98.46%.
- **Fever Panel bookings:** The weekly increases appeared first in Delhi, then Jaipur, then Lucknow. Lucknow’s increase from 1 to 15 bookings is a large percentage change from a small starting count.
- **Out-of-stock products:** Hydrolyte ORS Powder, Koflin DX Syrup and Feverol 650 Tablet appeared in the Delhi and Gurugram results.
- **Phlebotomist rankings:** `DENSE_RANK()` kept ties in the city rankings.
- **Generic substitutions:** Diabetes had the highest customer savings at ₹275,291.91. The five categories with cheaper generic switches totaled ₹777,909.30 in savings.

## SQL file

`tata1mg_analysis.sql` contains the queries for all eight questions. Run them in MySQL Workbench with the `tata1mg_db` database available.

Somil Mor

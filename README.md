# Tata 1mg SQL Analysis

I used MySQL to explore a simulated Tata 1mg dataset and answer four questions about orders, city demand, express deliveries and Fever & Cold sales.

This is a practice project using simulated data. It is not affiliated with or endorsed by Tata 1mg.

## Questions

1. How many orders were placed in October 2026? How many were delivered, and what were the delivered-order revenue and average order value?
2. Which 10 cities had the most orders, and what percentage of all orders came from each?
3. What percentage of completed express orders in each city took more than 60 minutes?
4. How did Fever & Cold sales by region change between September–October 2025 and the same months in 2026?

## Tables used

- `orders`
- `order_items`
- `products`
- `customers`
- `cities`

## Results

- **October 2026:** 1,800 orders were placed and 1,658 were delivered. Revenue from delivered orders was ₹1,897,452.05. The average order value for delivered orders was ₹1,144.42.
- **Orders by city:** Delhi had the most orders, with 5,022 (16.74%). Bengaluru had 4,501 (15.00%), and Mumbai had 3,929 (13.10%). Together, the three cities accounted for 44.84% of orders.
- **Express deliveries:** Pune had the highest rate of deliveries taking more than 60 minutes: 28.22%. Delhi was next at 8.13%.
- **Fever & Cold sales:** Sales grew year over year in every region. North had the largest increase at 98.46%.

## SQL file

`tata1mg_analysis.sql` contains the queries. Run them in MySQL Workbench with the `tata1mg_db` database available.
To be added after documenting the results of the analysis.

## Author

Somil Mor

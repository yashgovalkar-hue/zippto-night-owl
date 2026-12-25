CREATE DATABASE zippto;
USE zippto;
SHOW TABLES;

-- Q1. How many delivered orders are there after cleaning (all 16 weeks)?
SELECT COUNT(*) AS delivered_orders FROM orders;

-- Q2. What is the net GMV (GMV minus refunds) by city since launch? Rank the cities.
SELECT city, ROUND(SUM(gmv - refund_amount), 2) AS net_gmv
FROM orders
WHERE created_ist >= '2026-09-28'
GROUP BY city
ORDER BY net_gmv DESC;

-- Q3. What share of orders since launch are night orders (%)?
SELECT ROUND(100 * AVG(HOUR(created_ist) < 4), 2) AS night_pct
FROM orders
WHERE created_ist >= '2026-09-28';

-- Q4. What is the average order value (GMV) of night orders and of day orders since launch?
SELECT IF(HOUR(created_ist) < 4, 'Night', 'Day') AS period, ROUND(AVG(gmv), 2) AS avg_order_value
FROM orders
WHERE created_ist >= '2026-09-28'
GROUP BY period;

-- Q5. What is the on-time % (delivered within the promised minutes) for night and for day orders since launch?
SELECT IF(HOUR(created_ist) < 4, 'Night', 'Day') AS period,
       ROUND(100 * AVG(delivered_minutes <= promised_minutes), 2) AS on_time_pct
FROM orders
WHERE created_ist >= '2026-09-28'
GROUP BY period;

-- Q6. What is the contribution margin per order for night and for day orders since launch (net revenue after discounts, minus rider cost, packaging and night store cost, including store-nights with no orders)?
-- Day
SELECT AVG(0.22 * (gmv - discount) + delivery_fee - rider_cost_per_order - 7) AS day_margin
FROM orders
JOIN cost_rider_by_hour ON hour = HOUR(created_ist)
WHERE created_ist >= '2026-09-28' AND HOUR(created_ist) >= 4;

-- Night
SELECT AVG(0.22 * (gmv - discount) + delivery_fee - rider_cost_per_order - 7)
       - 2300 * 16 * 56 / COUNT(*) AS night_margin
FROM orders
JOIN cost_rider_by_hour ON hour = HOUR(created_ist)
WHERE created_ist >= '2026-09-28' AND HOUR(created_ist) < 4;

-- Q7. Which city has the most negative contribution margin per night order?
SELECT city,
       AVG(0.22 * (gmv - discount) + delivery_fee - rider_cost_per_order - 7)
       - 2300 * 4 * 56 / COUNT(*) AS night_margin
FROM orders
JOIN cost_rider_by_hour ON hour = HOUR(created_ist)
WHERE created_ist >= '2026-09-28' AND HOUR(created_ist) < 4
GROUP BY city
ORDER BY night_margin;

-- M2: margin by city and hour band (day)
SELECT city,
       CASE
           WHEN HOUR(created_ist) < 12 THEN '04-12 Morning'
           WHEN HOUR(created_ist) < 18 THEN '12-18 Afternoon'
           ELSE '18-24 Evening'
       END AS hour_band,
       ROUND(AVG(0.22 * (gmv - discount) + delivery_fee - rider_cost_per_order - 7), 2) AS margin
FROM orders
JOIN cost_rider_by_hour ON hour = HOUR(created_ist)
WHERE created_ist >= '2026-09-28' AND HOUR(created_ist) >= 4
GROUP BY city, hour_band
ORDER BY city, hour_band;

-- Q8. What is the night repeat rate: of customers with at least one night order since launch, what % placed 2 or more?
SELECT 100 * AVG(total >= 2) AS repeat_pct
FROM (
    SELECT customer_id, COUNT(*) AS total
    FROM orders
    WHERE created_ist >= '2026-09-28' AND HOUR(created_ist) < 4
    GROUP BY customer_id
) AS t;

-- Q9. What is the refund rate (refunded GMV as % of GMV) for night and for day orders since launch?
SELECT IF(HOUR(created_ist) < 4, 'Night', 'Day') AS period,
       100 * SUM(refund_amount) / SUM(gmv) AS refund_pct
FROM orders
WHERE created_ist >= '2026-09-28'
GROUP BY period;

-- Q10. How many duplicate order rows did you remove?
SELECT COUNT(*) - COUNT(DISTINCT order_id) AS duplicates
FROM orders_raw
WHERE is_test = 0;

-- Q11. How many raw rows have timestamps stamped in UTC?
SELECT COUNT(*) AS utc_rows
FROM orders_raw
WHERE source_system = 'legacy_pos';

-- Q12. Experiment: how many night orders per assigned user did the free-delivery group and the control group place since launch, and what is the % lift?
SELECT e.experiment_group,
       COUNT(o.order_id) / COUNT(DISTINCT e.customer_id) AS orders_per_user
FROM experiment_assignment e
LEFT JOIN orders o
  ON o.customer_id = e.customer_id
 AND o.created_ist >= '2026-09-28'
 AND HOUR(o.created_ist) < 4
GROUP BY e.experiment_group;

-- Late delivery analysis. Run after 03_views.sql.
USE olist;

-- Q1. What share of delivered orders arrived late?
SELECT
  COUNT(*)                     AS delivered_orders,
  SUM(is_late)                 AS late_orders,
  ROUND(100 * AVG(is_late), 1) AS late_pct,
  ROUND(AVG(delivery_days), 1) AS avg_delivery_days
FROM v_order_delivery;

-- Q2. How does the late rate change month to month? (CTE + window function)
WITH monthly AS (
  SELECT purchase_month, COUNT(*) AS orders, 100 * AVG(is_late) AS late_pct
  FROM v_order_delivery
  GROUP BY purchase_month
)
SELECT
  purchase_month,
  orders,
  ROUND(late_pct, 1) AS late_pct,
  ROUND(late_pct - LAG(late_pct) OVER (ORDER BY purchase_month), 1) AS change_in_points
FROM monthly
ORDER BY purchase_month;

-- Q3. Which customer states have the highest late rate?
SELECT
  customer_state,
  COUNT(*)    AS delivered_orders,
  SUM(is_late)     AS late_orders,
  ROUND(100 * AVG(is_late), 1) AS late_pct
FROM v_order_delivery
GROUP BY customer_state
ORDER BY late_pct DESC;

-- Q4. Which sellers have the highest late rate? (at least 50 orders)
WITH seller_orders AS (
  SELECT DISTINCT order_id, seller_id, is_late
  FROM v_seller_category_delivery
)
SELECT
  seller_id,
  COUNT(*) AS delivered_orders,
  SUM(is_late) AS late_orders,
  ROUND(100 * AVG(is_late), 1) AS late_pct,
  RANK() OVER (ORDER BY AVG(is_late) DESC) AS late_rank
FROM seller_orders
GROUP BY seller_id
HAVING COUNT(*) >= 50
ORDER BY late_rank
LIMIT 20;

-- Q5. Which product categories have the highest late rate? (at least 100 orders)
WITH category_orders AS (
  SELECT DISTINCT order_id, category, is_late
  FROM v_seller_category_delivery
)
SELECT
  category,
  COUNT(*) AS delivered_orders,
  SUM(is_late) AS late_orders,
  ROUND(100 * AVG(is_late), 1) AS late_pct,
  RANK() OVER (ORDER BY AVG(is_late) DESC) AS late_rank
FROM category_orders
GROUP BY category
HAVING COUNT(*) >= 100
ORDER BY late_rank;

-- Q6. Where is the bottleneck? Compares each stage for late and on-time orders.
SELECT
 CASE WHEN is_late = 1 THEN 'late' ELSE 'on time' END AS delivery_status,
 COUNT(*) AS delivered_orders,
 ROUND(AVG(approval_days),1) AS 'average approval days ',
 ROUND(AVG(seller_handling_days),1) AS 'average seller handling day',
 ROUND(AVG(transit_days),1) AS 'average transit days',
 ROUND(AVG(review_score),2) AS 'average review score'
FROM v_order_delivery
GROUP BY delivery_status ;

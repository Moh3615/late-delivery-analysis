-- Shared definitions, so every query and chart uses the same rules.
-- LATE = delivered on a calendar day after the estimated delivery day.
-- (The estimate has no time of day, so comparing full timestamps would
--  wrongly count deliveries made on the promised day as late.)
USE olist;

-- One row per delivered order.
CREATE OR REPLACE VIEW v_order_delivery AS
SELECT
  o.order_id,
  o.order_purchase_timestamp,
  CAST(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01') AS DATE) AS purchase_month,
  c.customer_state,
  DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)      AS delivery_days,
  DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) AS days_vs_estimate,
  DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date) AS is_late,
  TIMESTAMPDIFF(HOUR, o.order_purchase_timestamp, o.order_approved_at) / 24.0             AS approval_days,
  TIMESTAMPDIFF(HOUR, o.order_approved_at, o.order_delivered_carrier_date) / 24.0         AS seller_handling_days,
  TIMESTAMPDIFF(HOUR, o.order_delivered_carrier_date, o.order_delivered_customer_date) / 24.0 AS transit_days,
  r.review_score
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
LEFT JOIN (
  SELECT order_id, AVG(review_score) AS review_score
  FROM order_reviews
  GROUP BY order_id
) r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;

-- One row per order + seller + category. An order can appear more than once,
-- so use this ONLY for seller and category questions, never for overall totals.
CREATE OR REPLACE VIEW v_seller_category_delivery AS
SELECT
  d.order_id,
  d.purchase_month,
  d.customer_state,
  d.is_late,
  d.delivery_days,
  d.review_score,
  i.seller_id,
  s.seller_state,
  COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
  SUM(i.price)         AS item_revenue,
  SUM(i.freight_value) AS freight
FROM v_order_delivery d
JOIN order_items i ON i.order_id = d.order_id
JOIN sellers s     ON s.seller_id = i.seller_id
JOIN products p    ON p.product_id = i.product_id
LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
GROUP BY d.order_id, d.purchase_month, d.customer_state, d.is_late, d.delivery_days,
         d.review_score, i.seller_id, s.seller_state, category;

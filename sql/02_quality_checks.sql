-- Run after scripts/load_data.py. The results are summarized in docs/requirements.md.
USE olist;

-- 1. Orders by status
SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- 2. Delivered orders with no delivery date (excluded from the analysis)
SELECT COUNT(*) AS delivered_without_date
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NULL;

-- 3. Earliest and latest purchase dates, and orders per month
SELECT
  MIN(order_purchase_timestamp) AS first_purchase,
  MAX(order_purchase_timestamp) AS last_purchase
FROM orders;

SELECT
  DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS purchase_month,
  COUNT(*) AS orders
FROM orders
GROUP BY purchase_month
ORDER BY purchase_month;

-- 4. Impossible sequences, e.g. delivered to the customer before the carrier had it
SELECT
  SUM(order_approved_at < order_purchase_timestamp) AS approved_before_purchase,
  SUM(order_delivered_carrier_date < order_approved_at) AS carrier_before_approval,
  SUM(order_delivered_customer_date < order_delivered_carrier_date) AS customer_before_carrier
FROM orders;

-- 5. Orders with more than one review (03_views.sql averages the score per order)
SELECT
  order_id,
  COUNT(*) AS number_of_reviews
FROM order_reviews
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY number_of_reviews DESC;

-- 6. Products with no category, or a category with no English translation
SELECT COUNT(*) AS products_without_category
FROM products
WHERE product_category_name IS NULL;

SELECT
  p.product_category_name,
  COUNT(*) AS products
FROM products p
LEFT JOIN category_translation t
  ON t.product_category_name = p.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL
GROUP BY p.product_category_name;

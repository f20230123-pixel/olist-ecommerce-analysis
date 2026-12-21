-- Q2: How does late delivery affect review scores?
-- Result: 6.6% of orders are late; avg rating falls from 4.29 (on time) to 1.7 (8+ days late).
-- Late orders = 6.6% of deliveries but ~32% of all 1-2 star reviews.
CREATE OR REPLACE VIEW olist.v_q2_delivery AS
WITH d AS (
  SELECT
    DATE_DIFF(DATE(o.order_delivered_customer_date),
              DATE(o.order_estimated_delivery_date), DAY) AS days_late,
    r.review_score
  FROM olist.orders o
  JOIN olist.order_reviews r USING (order_id)
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
  CASE WHEN days_late <= 0 THEN '1. On time'
       WHEN days_late <= 3 THEN '2. 1-3 days late'
       WHEN days_late <= 7 THEN '3. 4-7 days late'
       ELSE '4. 8+ days late' END AS delivery_bucket,
  COUNT(*) AS orders,
  ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_orders,
  ROUND(AVG(review_score), 2) AS avg_review,
  ROUND(100 * COUNTIF(review_score <= 2) / COUNT(*), 1) AS pct_1_2_star
FROM d
GROUP BY 1;

-- View results:
-- SELECT * FROM olist.v_q2_delivery ORDER BY delivery_bucket;

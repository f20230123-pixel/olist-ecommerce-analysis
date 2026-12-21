-- Q3: Which categories earn the most revenue, and which have the worst ratings?
-- Result: top 3 categories = 26% of revenue, top 10 = 62%.
-- bed_bath_table: most orders (9,272), #3 revenue, but 2nd-worst rating (3.92).
-- Bulky furniture categories hold 3 of the 4 lowest ratings (office_furniture 3.51).
CREATE OR REPLACE VIEW olist.v_q3_categories AS
WITH items AS (
  SELECT oi.order_id,
         COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
         oi.price
  FROM olist.order_items oi
  JOIN olist.orders o USING (order_id)
  JOIN olist.products p USING (product_id)
  LEFT JOIN olist.category_translation t USING (product_category_name)
  WHERE o.order_status = 'delivered'
),
order_review AS (
  SELECT order_id, AVG(review_score) AS review_score
  FROM olist.order_reviews GROUP BY 1
)
SELECT i.category,
  COUNT(DISTINCT i.order_id) AS orders,
  ROUND(SUM(i.price), 0) AS revenue_brl,
  ROUND(100 * SUM(i.price) / SUM(SUM(i.price)) OVER (), 1) AS pct_of_revenue,
  ROUND(AVG(r.review_score), 2) AS avg_review
FROM items i
LEFT JOIN order_review r USING (order_id)
GROUP BY 1;

-- Top 10 by revenue:
-- SELECT * FROM olist.v_q3_categories ORDER BY revenue_brl DESC LIMIT 10;
-- Worst rated (500+ orders, to avoid small-sample noise):
-- SELECT * FROM olist.v_q3_categories WHERE orders >= 500 ORDER BY avg_review LIMIT 10;

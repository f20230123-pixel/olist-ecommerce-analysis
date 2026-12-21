-- Q1: Customer retention
-- Note: customer_unique_id = the real person; customer_id changes with every order.

-- 1a. What % of customers order again?
-- Result: 93,358 customers, 2,801 repeat buyers, 3.0% repeat rate
SELECT
  COUNT(*) AS customers,
  COUNTIF(n_orders > 1) AS repeat_customers,
  ROUND(100 * COUNTIF(n_orders > 1) / COUNT(*), 2) AS repeat_rate_pct
FROM (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
  FROM olist.orders o
  JOIN olist.customers c USING (customer_id)
  WHERE o.order_status = 'delivered'
  GROUP BY 1
);

-- 1b. Monthly cohort retention (saved as a view for the dashboard)
-- Result: month-1 retention is only 0.2-0.7% across 2017-2018 cohorts.
-- m3 and m6 stay at a similar 0.1-0.4%: retention never builds up; the few repeat buyers return occasionally.
-- Caveats: 2016 cohorts are tiny (1-262 customers), so analysis starts Jan 2017.
-- Data ends Aug 2018, so m3 (Jun 2018+) and m6 (Mar 2018+) are incomplete, not true churn.
CREATE OR REPLACE VIEW olist.v_q1_cohorts AS
WITH orders_c AS (
  SELECT c.customer_unique_id,
         DATE_TRUNC(DATE(o.order_purchase_timestamp), MONTH) AS order_month
  FROM olist.orders o
  JOIN olist.customers c USING (customer_id)
  WHERE o.order_status = 'delivered'
),
first_order AS (
  SELECT customer_unique_id, MIN(order_month) AS cohort_month
  FROM orders_c GROUP BY 1
),
activity AS (
  SELECT DISTINCT f.cohort_month, o.customer_unique_id,
         DATE_DIFF(o.order_month, f.cohort_month, MONTH) AS month_number
  FROM orders_c o JOIN first_order f USING (customer_unique_id)
)
SELECT cohort_month,
  COUNTIF(month_number = 0) AS cohort_size,
  ROUND(100 * COUNTIF(month_number = 1) / COUNTIF(month_number = 0), 2) AS m1_retention_pct,
  ROUND(100 * COUNTIF(month_number = 3) / COUNTIF(month_number = 0), 2) AS m3_retention_pct,
  ROUND(100 * COUNTIF(month_number = 6) / COUNTIF(month_number = 0), 2) AS m6_retention_pct
FROM activity
GROUP BY cohort_month;

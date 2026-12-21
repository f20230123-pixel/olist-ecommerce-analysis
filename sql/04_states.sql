-- Q4: Which states have the longest delivery times, and where are orders late?
-- Result: SP fastest (8.7 days); far north 3x slower (RR 29.3 days) but rarely late (~4%)
-- because estimates are padded. Northeast misses estimates most (AL 23.9%, MA 19.7%).
-- RJ: 2nd-largest market, 13.5% late (vs SP 5.9%) = ~1,670 late orders, the biggest fixable problem.
CREATE OR REPLACE VIEW olist.v_q4_states AS
SELECT c.customer_state AS state,
  COUNT(*) AS orders,
  ROUND(AVG(DATE_DIFF(DATE(o.order_delivered_customer_date),
                      DATE(o.order_purchase_timestamp), DAY)), 1) AS avg_delivery_days,
  ROUND(100 * COUNTIF(o.order_delivered_customer_date > o.order_estimated_delivery_date)
        / COUNT(*), 1) AS pct_late
FROM olist.orders o
JOIN olist.customers c USING (customer_id)
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1;

-- SELECT * FROM olist.v_q4_states ORDER BY avg_delivery_days DESC;

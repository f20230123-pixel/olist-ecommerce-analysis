-- Q4: Which states have the longest delivery times, and where are orders late?
-- "Late" = delivered after the estimated DATE (same definition as Q2).
-- Result: SP is fastest (8.7 days) and 4.5% late.
-- Northeast states are late most often (AL 21.4%, MA 17.4%).
-- RJ: 2nd-largest market, 12.1% late = ~1,490 late orders.
-- RJ and RS both average 15.2 days, but RS is only 6.1% late.
CREATE OR REPLACE VIEW olist.v_q4_states AS
SELECT c.customer_state AS state,
  COUNT(*) AS orders,
  ROUND(AVG(DATE_DIFF(DATE(o.order_delivered_customer_date),
                      DATE(o.order_purchase_timestamp), DAY)), 1) AS avg_delivery_days,
  ROUND(100 * COUNTIF(DATE(o.order_delivered_customer_date)
                      > DATE(o.order_estimated_delivery_date))
        / COUNT(*), 1) AS pct_late
FROM olist.orders o
JOIN olist.customers c USING (customer_id)
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1;

-- Dashboard shows states with 300+ orders:
-- SELECT * FROM olist.v_q4_states WHERE orders >= 300 ORDER BY pct_late DESC;

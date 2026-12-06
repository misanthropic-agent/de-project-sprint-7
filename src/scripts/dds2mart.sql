INSERT INTO cdm.dm_sales_performance (
    report_dt, campaign_id, campaign_name, channel_id, channel_name,
    orders_count, customers_count, order_amount, avg_order_amount,
    new_customers, campaign_budget, spend, revenue, roi
)
SELECT
    o.order_dt::date                    AS report_dt,
    cm.campaign_id,
    cm.campaign_name,
    cm.channel_id,
    ch.channel_name,
    COUNT(o.order_id)                   AS orders_count,
    COUNT(DISTINCT o.customer_id)       AS customers_count,
    SUM(o.order_amount)                 AS order_amount,
    AVG(o.order_amount)                 AS avg_order_amount,
    COUNT(DISTINCT o.customer_id) FILTER (WHERE cs.customer_segment = 'new') AS new_customers,
    cm.budget                           AS campaign_budget,
    cm.budget / GREATEST(cm.end_dt::date - cm.start_dt::date, 1) AS spend,
    SUM(o.order_amount)                 AS revenue,
    (SUM(o.order_amount) - cm.budget / GREATEST(cm.end_dt::date - cm.start_dt::date, 1))
        / NULLIF(cm.budget / GREATEST(cm.end_dt::date - cm.start_dt::date, 1), 0) AS roi
FROM dds.f_orders o
JOIN dds.d_customers cs ON cs.customer_id = o.customer_id
JOIN dds.d_campaigns cm ON cm.campaign_id = o.campaign_id
JOIN dds.d_channels  ch ON ch.channel_id  = cm.channel_id
WHERE o.order_status = 'completed'
GROUP BY o.order_dt, cm.campaign_id, cm.campaign_name, cm.channel_id,
         ch.channel_name, cm.budget, cm.start_dt, cm.end_dt;

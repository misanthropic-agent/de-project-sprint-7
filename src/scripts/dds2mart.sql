TRUNCATE cdm.dm_sales_performance;

WITH first_orders AS (
    SELECT customer_id, campaign_id, order_dt::date AS first_order_dt
    FROM (
        SELECT customer_id, campaign_id, order_dt,
               ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_dt, order_id) AS rn
        FROM dds.f_orders
        WHERE order_status = 'completed'
    ) t
    WHERE rn = 1
),
daily AS (
    SELECT
        o.order_dt::date              AS report_dt,
        cm.campaign_id,
        cm.campaign_name,
        cm.channel_id,
        ch.channel_name,
        COUNT(o.order_id)             AS orders_count,
        COUNT(DISTINCT o.customer_id) AS customers_count,
        SUM(o.order_amount)           AS order_amount,
        AVG(o.order_amount)           AS avg_order_amount,
        COUNT(DISTINCT o.customer_id) FILTER (WHERE fo.customer_id IS NOT NULL) AS new_customers,
        cm.budget                     AS campaign_budget
    FROM dds.f_orders o
    JOIN dds.d_customers cs ON cs.customer_id = o.customer_id
    JOIN dds.d_campaigns cm ON cm.campaign_id = o.campaign_id
    JOIN dds.d_channels  ch ON ch.channel_id  = cm.channel_id
    LEFT JOIN first_orders fo
        ON fo.customer_id = o.customer_id
       AND fo.campaign_id = o.campaign_id
       AND fo.first_order_dt = o.order_dt::date
    WHERE o.order_status = 'completed'
    GROUP BY o.order_dt, cm.campaign_id, cm.campaign_name, cm.channel_id,
             ch.channel_name, cm.budget
),
spend_calc AS (
    SELECT
        daily.*,
        campaign_budget * order_amount
            / NULLIF(SUM(order_amount) OVER (PARTITION BY campaign_id), 0) AS spend
    FROM daily
)
INSERT INTO cdm.dm_sales_performance (
    report_dt, campaign_id, campaign_name, channel_id, channel_name,
    orders_count, customers_count, order_amount, avg_order_amount,
    new_customers, campaign_budget, spend, revenue, roi
)
SELECT
    report_dt,
    campaign_id,
    campaign_name,
    channel_id,
    channel_name,
    orders_count,
    customers_count,
    order_amount,
    avg_order_amount,
    new_customers,
    campaign_budget,
    spend,
    order_amount AS revenue,
    (order_amount - spend) / NULLIF(spend, 0) AS roi
FROM spend_calc;

CREATE OR REPLACE VIEW top_campaigns_by_roi AS
SELECT
    campaign_id,
    campaign_name,
    (SUM(revenue) - SUM(spend)) / NULLIF(SUM(spend), 0) AS roi
FROM cdm.dm_sales_performance
GROUP BY campaign_id, campaign_name
ORDER BY avg_roi DESC;


CREATE OR REPLACE VIEW spend_vs_budget AS
SELECT
    campaign_id,
    campaign_name,
    SUM(spend) AS total_spend,
    MAX(campaign_budget) AS campaign_budget
FROM cdm.dm_sales_performance
GROUP BY campaign_id, campaign_name;

CREATE OR REPLACE VIEW new_customers_by_campaign AS
SELECT
    campaign_id,
    campaign_name,
    SUM(new_customers) AS new_customers
FROM cdm.dm_sales_performance
GROUP BY campaign_id, campaign_name
ORDER BY new_customers DESC;

CREATE OR REPLACE VIEW channel_performance AS
SELECT
    channel_id,
    channel_name,
    SUM(orders_count) AS orders_count,
    SUM(revenue) AS revenue,
    SUM(spend) AS spend,
    (SUM(revenue) - SUM(spend)) / NULLIF(SUM(spend), 0) AS roi
FROM cdm.dm_sales_performance
GROUP BY channel_id, channel_name;

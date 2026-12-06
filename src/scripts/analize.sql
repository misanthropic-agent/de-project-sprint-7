-- Топ кампаний по ROI

EXPLAIN ANALYZE SELECT
    campaign_id,
    campaign_name,
    AVG(roi) AS avg_roi
FROM cdm.dm_sales_performance
GROUP BY campaign_id, campaign_name
ORDER BY avg_roi DESC;

-- Сравнение фактических затрат и бюджета

EXPLAIN ANALYZE SELECT
    campaign_id,
    campaign_name,
    SUM(spend) AS total_spend,
    MAX(campaign_budget) AS campaign_budget
FROM cdm.dm_sales_performance
GROUP BY campaign_id, campaign_name;

-- Анализ новых клиентов в кампании

EXPLAIN ANALYZE SELECT
    campaign_id,
    campaign_name,
    SUM(new_customers) AS new_customers
FROM cdm.dm_sales_performance
GROUP BY campaign_id, campaign_name
ORDER BY new_customers DESC;

-- Отчёт по рекламным каналам.

EXPLAIN ANALYZE SELECT
    channel_id,
    channel_name,
    SUM(orders_count) AS orders_count,
    SUM(revenue) AS revenue,
    SUM(spend) AS spend,
    (SUM(revenue) - SUM(spend)) / NULLIF(SUM(spend), 0) AS roi
FROM cdm.dm_sales_performance
GROUP BY channel_id, channel_name;

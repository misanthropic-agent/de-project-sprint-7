CREATE TABLE IF NOT EXISTS cdm.dm_sales_performance (
    report_dt DATE DEFAULT NOW(),
    campaign_id BIGINT REFERENCES dds.d_campaigns,
    campaign_name VARCHAR(64),
    channel_id BIGINT REFERENCES dds.d_channels,
    channel_name VARCHAR(64) NOT NULL,
    orders_count INT NOT NULL,
    customers_count INT NOT NULL,
    order_amount NUMERIC(16, 2) NOT NULL,
    avg_order_amount NUMERIC(16, 2) NOT NULL,
    new_customers INT NOT NULL,
    campaign_budget NUMERIC(16, 2) NOT NULL,
    spend NUMERIC(16, 2) NOT NULL,
    revenue NUMERIC(16, 2) NOT NULL,
    roi DOUBLE PRECISION NOT NULL
)
DISTRIBUTED BY (campaign_id)
PARTITION BY RANGE (report_dt)(
    START (DATE '2025-01-01') INCLUSIVE
    END (DATE '2128-01-01') EXCLUSIVE
    EVERY (INTERVAL '1 year')
);

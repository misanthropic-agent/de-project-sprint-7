CREATE TABLE IF NOT EXISTS dds.d_customers (
    customer_id BIGINT PRIMARY KEY,
    customer_name VARCHAR(64) NOT NULL,
    signup_dt TIMESTAMP NOT NULL,
    region VARCHAR(32) NOT NULL,
    customer_segment VARCHAR(32) NOT NULL,
    load_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    load_src VARCHAR(32) DEFAULT 'stg.customers'
)
DISTRIBUTED BY (customer_id);

CREATE TABLE IF NOT EXISTS dds.d_channels (
    channel_id BIGINT PRIMARY KEY,
    channel_name VARCHAR(64) NOT NULL,
    channel_type VARCHAR(32) NOT NULL,
    load_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    load_src VARCHAR(32) DEFAULT 'stg.channels'
)
DISTRIBUTED BY (channel_id);

CREATE TABLE IF NOT EXISTS dds.d_campaigns (
    campaign_id   BIGINT PRIMARY KEY,
    campaign_name VARCHAR(64) NOT NULL,
    channel_id    BIGINT NOT NULL REFERENCES dds.d_channels(channel_id),
    start_dt      TIMESTAMP NOT NULL,
    end_dt        TIMESTAMP,
    budget        NUMERIC(16,2) NOT NULL,
    load_dt       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    load_src      VARCHAR(32) DEFAULT 'stg.campaigns'
)
DISTRIBUTED BY (campaign_id)
;

CREATE TABLE IF NOT EXISTS dds.f_orders (
    order_id     BIGINT NOT NULL,
    order_dt     TIMESTAMP NOT NULL,
    customer_id  BIGINT NOT NULL REFERENCES dds.d_customers(customer_id),
    campaign_id  BIGINT REFERENCES dds.d_campaigns(campaign_id),
    order_amount NUMERIC(16,2) NOT NULL,
    order_status VARCHAR(32) NOT NULL
)
DISTRIBUTED BY (order_id)
PARTITION BY RANGE (order_dt)(
    START (DATE '2025-01-01') INCLUSIVE
    END (DATE '2128-01-01') EXCLUSIVE
    EVERY (INTERVAL '1 year')
);

CREATE TABLE IF NOT EXISTS dds.f_order_items (
    order_item_id BIGINT PRIMARY KEY,
    order_id      BIGINT NOT NULL REFERENCES dds.f_orders(order_id),
    product_id    BIGINT NOT NULL,
    product_name  VARCHAR(64) NOT NULL,
    quantity      BIGINT NOT NULL,
    price         NUMERIC(16,2) NOT NULL
)
DISTRIBUTED BY (order_item_id);
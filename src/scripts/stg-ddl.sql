CREATE TABLE IF NOT EXISTS stg.customers (
    customer_id BIGINT,
    customer_name VARCHAR(64),
    signup_dt TIMESTAMP,
    region VARCHAR(32),
    customer_segment VARCHAR(32)
)
DISTRIBUTED BY (customer_id)
;

CREATE TABLE IF NOT EXISTS stg.channels (
    channel_id BIGINT,
    channel_name VARCHAR(64),
    channel_type VARCHAR(32)
)
DISTRIBUTED BY (channel_id)
;

CREATE TABLE IF NOT EXISTS stg.campaigns (
    campaign_id BIGINT,
    campaign_name VARCHAR(64),
    channel_id BIGINT,
    start_dt TIMESTAMP,
    end_dt TIMESTAMP,
    budget NUMERIC(16,2)
)
DISTRIBUTED BY (campaign_id)
;

CREATE TABLE IF NOT EXISTS stg.orders(
    order_id BIGINT,
    order_dt TIMESTAMP,
    customer_id BIGINT,
    campaign_id BIGINT,
    order_amount NUMERIC(16,2),
    order_status VARCHAR(32)
)
DISTRIBUTED BY (order_id)
PARTITION BY RANGE (order_dt)
(
    START (DATE '2025-01-01') INCLUSIVE
    END (DATE '2128-01-01') EXCLUSIVE
    EVERY (INTERVAL '1 year')
)
;

CREATE TABLE IF NOT EXISTS stg.order_items (
    order_item_id BIGINT ,
    order_id BIGINT,
    product_id BIGINT,
    product_name VARCHAR(64),
    quantity BIGINT,
    price NUMERIC(16,2)
)
DISTRIBUTED BY (order_item_id)
;


TRUNCATE dds.d_customers, dds.d_channels, dds.d_campaigns, dds.f_orders, dds.f_order_items;

INSERT INTO dds.d_customers (
    customer_id,
    customer_name,
    signup_dt,
    region,
    customer_segment
)
SELECT DISTINCT
    customer_id,
    customer_name,
    signup_dt,
    region,
    customer_segment
FROM stg.customers;

INSERT INTO dds.d_channels (
    channel_id,
    channel_name,
    channel_type
)
SELECT DISTINCT
    channel_id,
    channel_name,
    channel_type
FROM stg.channels;

INSERT INTO dds.d_campaigns (
    campaign_id,
    campaign_name,
    channel_id,
    start_dt,
    end_dt,
    budget
)
SELECT DISTINCT
    campaign_id,
    campaign_name,
    channel_id,
    start_dt,
    end_dt,
    budget
FROM stg.campaigns;


INSERT INTO dds.f_orders (
    order_id,
    order_dt,
    customer_id,
    campaign_id,
    order_amount,
    order_status
)
SELECT
    order_id,
    order_dt,
    customer_id,
    campaign_id,
    order_amount,
    order_status
FROM stg.orders;

INSERT INTO dds.f_order_items (
    order_item_id,
    order_id,
    product_id,
    product_name,
    quantity,
    price
)
SELECT
    order_item_id,
    order_id,
    product_id,
    product_name,
    quantity,
    price
FROM stg.order_items;

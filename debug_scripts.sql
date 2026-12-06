DROP TABLE stg.customers, stg.channels, stg.campaigns, stg.orders, stg.order_items

DROP TABLE dds.d_customers, dds.d_channels, dds.d_campaigns, dds.f_orders, dds.f_order_items 

TRUNCATE dds.d_customers, dds.d_channels, dds.d_campaigns, dds.f_orders, dds.f_order_items 

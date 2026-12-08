TRUNCATE stg.customers, stg.channels, stg.campaigns, stg.orders, stg.order_items;

COPY stg.customers   FROM '/src/fakedata/customers.csv'   WITH (FORMAT csv, HEADER true, NULL '');
COPY stg.channels    FROM '/src/fakedata/channels.csv'    WITH (FORMAT csv, HEADER true, NULL '');
COPY stg.campaigns   FROM '/src/fakedata/campaigns.csv'   WITH (FORMAT csv, HEADER true, NULL '');
COPY stg.orders      FROM '/src/fakedata/orders.csv'      WITH (FORMAT csv, HEADER true, NULL '');
COPY stg.order_items FROM '/src/fakedata/order_items.csv' WITH (FORMAT csv, HEADER true, NULL '');

-- =====================================================
-- PRIMARY KEYS - DATA WAREHOUSE
-- =====================================================

ALTER TABLE dw.dim_calendario
ADD CONSTRAINT PK_dim_calendario
PRIMARY KEY (date_key);

ALTER TABLE dw.dim_customers
ADD CONSTRAINT PK_dim_customers
PRIMARY KEY (customer_id);

ALTER TABLE dw.dim_products
ADD CONSTRAINT PK_dim_products
PRIMARY KEY (product_id);

ALTER TABLE dw.dim_sellers
ADD CONSTRAINT PK_dim_sellers
PRIMARY KEY (seller_id);

ALTER TABLE dw.fact_orders
ADD CONSTRAINT PK_fact_orders
PRIMARY KEY (order_id);

ALTER TABLE dw.fact_order_items
ADD CONSTRAINT PK_fact_order_items
PRIMARY KEY (order_id, order_item_id);

ALTER TABLE dw.fact_payments
ADD CONSTRAINT PK_fact_payments
PRIMARY KEY (order_id, payment_sequential);

ALTER TABLE dw.fact_reviews
ADD CONSTRAINT PK_fact_reviews
PRIMARY KEY (order_id, review_id);


-- =====================================================
-- FOREIGN KEYS - DATA WAREHOUSE
-- =====================================================

-- fact_orders

ALTER TABLE dw.fact_orders 
ADD CONSTRAINT  FK_fact_orders_dim_customers 
FOREIGN KEY (customer_id) 
REFERENCES dw.dim_customers (customer_id);  


-- fact_order_items

ALTER TABLE dw.fact_order_items
ADD CONSTRAINT FK_fact_order_items_fact_orders
FOREIGN KEY (order_id)
REFERENCES dw.fact_orders (order_id);

ALTER TABLE dw.fact_order_items
ADD CONSTRAINT FK_fact_order_items_dim_customers
FOREIGN KEY (customer_id)
REFERENCES dw.dim_customers (customer_id);

ALTER TABLE dw.fact_order_items
ADD CONSTRAINT FK_fact_order_items_dim_products
FOREIGN KEY (product_id)
REFERENCES dw.dim_products (product_id);

ALTER TABLE dw.fact_order_items
ADD CONSTRAINT FK_fact_order_items_dim_sellers
FOREIGN KEY (seller_id)
REFERENCES dw.dim_sellers (seller_id);

ALTER TABLE dw.fact_order_items
ADD CONSTRAINT FK_fact_order_items_dim_calendario
FOREIGN KEY (date_key)
REFERENCES dw.dim_calendario (date_key);


-- fact_payments

ALTER TABLE dw.fact_payments
ADD CONSTRAINT FK_fact_payments_fact_orders
FOREIGN KEY (order_id)
REFERENCES dw.fact_orders (order_id);


-- fact_reviews

ALTER TABLE dw.fact_reviews
ADD CONSTRAINT FK_fact_reviews_fact_orders
FOREIGN KEY (order_id)
REFERENCES dw.fact_orders (order_id);
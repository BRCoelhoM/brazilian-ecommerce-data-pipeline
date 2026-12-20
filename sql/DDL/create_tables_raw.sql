IF OBJECT_ID('raw.customers', 'U') IS NULL
    CREATE TABLE raw.customers (
        customer_id VARCHAR(50) NULL,
        customer_unique_id VARCHAR(50) NULL,
        customer_zip_code_prefix VARCHAR(20) NULL,
        customer_city VARCHAR(150) NULL,
        customer_state VARCHAR(10) NULL,
        id_carga UNIQUEIDENTIFIER NOT NULL,
        data_carga DATETIME2(7) NOT NULL,
        arquivo_origem VARCHAR(255) NOT NULL
    );

IF OBJECT_ID('raw.geolocation', 'U') IS NULL
    CREATE TABLE raw.geolocation (
        geolocation_zip_code_prefix VARCHAR(20) NULL,
        geolocation_lat VARCHAR(50) NULL,
        geolocation_lng VARCHAR(50) NULL,
        geolocation_city VARCHAR(150) NULL,
        geolocation_state VARCHAR(10) NULL,
        id_carga UNIQUEIDENTIFIER NOT NULL,
        data_carga DATETIME2(7) NOT NULL,
        arquivo_origem VARCHAR(255) NOT NULL
    );

IF OBJECT_ID('raw.order_items', 'U') IS NULL
    CREATE TABLE raw.order_items (
        order_id VARCHAR(50) NULL,
        order_item_id VARCHAR(20) NULL,
        product_id VARCHAR(50) NULL,
        seller_id VARCHAR(50) NULL,
        shipping_limit_date VARCHAR(50) NULL,
        price VARCHAR(50) NULL,
        freight_value VARCHAR(50) NULL,
        id_carga UNIQUEIDENTIFIER NOT NULL,
        data_carga DATETIME2(7) NOT NULL,
        arquivo_origem VARCHAR(255) NOT NULL
    );

IF OBJECT_ID('raw.order_payments', 'U') IS NULL
    CREATE TABLE raw.order_payments (
        order_id VARCHAR(50) NULL,
        payment_sequential VARCHAR(20) NULL,
        payment_type VARCHAR(50) NULL,
        payment_installments VARCHAR(20) NULL,
        payment_value VARCHAR(50) NULL,
        id_carga UNIQUEIDENTIFIER NOT NULL,
        data_carga DATETIME2(7) NOT NULL,
        arquivo_origem VARCHAR(255) NOT NULL
    );

IF OBJECT_ID('raw.order_reviews', 'U') IS NULL
    CREATE TABLE raw.order_reviews (
        review_id VARCHAR(50) NULL,
        order_id VARCHAR(50) NULL,
        review_score VARCHAR(20) NULL,
        review_comment_title VARCHAR(MAX) NULL,
        review_comment_message VARCHAR(MAX) NULL,
        review_creation_date VARCHAR(50) NULL,
        review_answer_timestamp VARCHAR(50) NULL,
        id_carga UNIQUEIDENTIFIER NOT NULL,
        data_carga DATETIME2(7) NOT NULL,
        arquivo_origem VARCHAR(255) NOT NULL
    );

IF OBJECT_ID('raw.orders', 'U') IS NULL
    CREATE TABLE raw.orders (
        order_id VARCHAR(50) NULL,
        customer_id VARCHAR(50) NULL,
        order_status VARCHAR(50) NULL,
        order_purchase_timestamp VARCHAR(50) NULL,
        order_approved_at VARCHAR(50) NULL,
        order_delivered_carrier_date VARCHAR(50) NULL,
        order_delivered_customer_date VARCHAR(50) NULL,
        order_estimated_delivery_date VARCHAR(50) NULL,
        id_carga UNIQUEIDENTIFIER NOT NULL,
        data_carga DATETIME2(7) NOT NULL,
        arquivo_origem VARCHAR(255) NOT NULL
    );

IF OBJECT_ID('raw.product_category_translation', 'U') IS NULL
    CREATE TABLE raw.product_category_translation (
        product_category_name VARCHAR(150) NULL,
        product_category_name_english VARCHAR(150) NULL,
        id_carga UNIQUEIDENTIFIER NOT NULL,
        data_carga DATETIME2(7) NOT NULL,
        arquivo_origem VARCHAR(255) NOT NULL
    );

IF OBJECT_ID('raw.products', 'U') IS NULL
    CREATE TABLE raw.products (
        product_id VARCHAR(50) NULL,
        product_category_name VARCHAR(150) NULL,
        product_name_lenght VARCHAR(20) NULL,
        product_description_lenght VARCHAR(20) NULL,
        product_photos_qty VARCHAR(20) NULL,
        product_weight_g VARCHAR(50) NULL,
        product_length_cm VARCHAR(50) NULL,
        product_height_cm VARCHAR(50) NULL,
        product_width_cm VARCHAR(50) NULL,
        id_carga UNIQUEIDENTIFIER NOT NULL,
        data_carga DATETIME2(7) NOT NULL,
        arquivo_origem VARCHAR(255) NOT NULL
    );

IF OBJECT_ID('raw.sellers', 'U') IS NULL
    CREATE TABLE raw.sellers (
        seller_id VARCHAR(50) NULL,
        seller_zip_code_prefix VARCHAR(20) NULL,
        seller_city VARCHAR(150) NULL,
        seller_state VARCHAR(10) NULL,
        id_carga UNIQUEIDENTIFIER NOT NULL,
        data_carga DATETIME2(7) NOT NULL,
        arquivo_origem VARCHAR(255) NOT NULL
    );
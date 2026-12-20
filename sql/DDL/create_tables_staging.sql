IF OBJECT_ID('staging.calendario', 'U') IS NULL

    CREATE TABLE staging.calendario (
        data DATE NOT NULL,
        anomes INT,
        ano INT,
        mes  INT,
        dia  INT,
        diasemana INT,
        diautil INT
        
        CONSTRAINT PK_staging_calendario
            PRIMARY KEY (data)
    );



IF OBJECT_ID('staging.customers', 'U') IS NULL
    CREATE TABLE staging.customers (
        customer_id VARCHAR(32) NOT NULL,
        customer_unique_id VARCHAR(32) NOT NULL,
        customer_zip_code_prefix VARCHAR(5) NOT NULL,
        customer_city VARCHAR(150) NOT NULL,
        customer_state CHAR(2) NOT NULL,
        CONSTRAINT PK_staging_customers
            PRIMARY KEY (customer_id)
    );

IF OBJECT_ID('staging.geolocation', 'U') IS NULL
    CREATE TABLE staging.geolocation (
        geolocation_zip_code_prefix VARCHAR(5) NOT NULL,
        geolocation_lat DECIMAL(38,20) NOT NULL,
        geolocation_lng DECIMAL(38,20) NOT NULL,
        geolocation_city VARCHAR(150) NOT NULL,
        geolocation_state CHAR(2) NOT NULL
    );

IF OBJECT_ID('staging.orders', 'U') IS NULL
    CREATE TABLE staging.orders (
        order_id VARCHAR(32) NOT NULL,
        customer_id VARCHAR(32) NOT NULL,
        order_status VARCHAR(20) NULL,
        order_purchase_timestamp DATETIME2(0) NULL,
        order_approved_at DATETIME2(0) NULL,
        order_delivered_carrier_date DATETIME2(0) NULL,
        order_delivered_customer_date DATETIME2(0) NULL,
        order_estimated_delivery_date DATETIME2(0) NULL,
        order_purchase_date DATE NULL,
        CONSTRAINT PK_staging_orders
            PRIMARY KEY (order_id)
    );

IF OBJECT_ID('staging.order_items', 'U') IS NULL
    CREATE TABLE staging.order_items (
        order_id VARCHAR(32) NOT NULL,
        order_item_id INT NOT NULL,
        product_id VARCHAR(32) NOT NULL,
        seller_id VARCHAR(32) NOT NULL,
        shipping_limit_date DATETIME2(0) NOT NULL,
        price DECIMAL(18,2) NOT NULL,
        freight_value DECIMAL(18,2) NOT NULL,
        CONSTRAINT PK_staging_order_items
            PRIMARY KEY (order_id, order_item_id)
    );

IF OBJECT_ID('staging.order_payments', 'U') IS NULL
    CREATE TABLE staging.order_payments (
        order_id VARCHAR(32) NOT NULL,
        payment_sequential INT NOT NULL,
        payment_type VARCHAR(20) NOT NULL,
        payment_installments INT NOT NULL,
        payment_value DECIMAL(18,2) NOT NULL,
        CONSTRAINT PK_staging_order_payments
            PRIMARY KEY (order_id, payment_sequential)
    );

IF OBJECT_ID('staging.order_reviews', 'U') IS NULL
    CREATE TABLE staging.order_reviews (
        review_sk INT IDENTITY(1,1) NOT NULL,
        review_id VARCHAR(32) NOT NULL,
        order_id VARCHAR(32) NOT NULL,
        score TINYINT NOT NULL,
        creation_date DATETIME2(0) NOT NULL,
        answer_timestamp DATETIME2(0) NOT NULL,
        title VARCHAR(255) NULL,
        message VARCHAR(MAX) NULL,
        CONSTRAINT PK_staging_order_reviews
            PRIMARY KEY (review_sk),
        CONSTRAINT CK_staging_order_reviews_score
            CHECK (score >= 1 AND score <= 5)
    );

IF OBJECT_ID('staging.products', 'U') IS NULL
    CREATE TABLE staging.products (
        product_id VARCHAR(32) NOT NULL,
        product_category_name VARCHAR(100) NULL,
        product_name_lenght INT NULL,
        product_description_lenght INT NULL,
        product_photos_qty INT NULL,
        product_weight_g INT NULL,
        product_length_cm INT NULL,
        product_height_cm INT NULL,
        product_width_cm INT NULL,
        CONSTRAINT PK_staging_products
            PRIMARY KEY (product_id)
    );

IF OBJECT_ID('staging.sellers', 'U') IS NULL
    CREATE TABLE staging.sellers (
        seller_id VARCHAR(32) NOT NULL,
        seller_zip_code_prefix VARCHAR(5) NOT NULL,
        seller_city VARCHAR(100) NOT NULL,
        seller_state CHAR(2) NOT NULL,
        CONSTRAINT PK_staging_sellers
            PRIMARY KEY (seller_id)
    );

IF OBJECT_ID('staging.product_category_translation', 'U') IS NULL
    CREATE TABLE staging.product_category_translation (
        product_category_name VARCHAR(100) NOT NULL,
        product_category_name_english VARCHAR(100) NOT NULL,
        CONSTRAINT PK_staging_product_category_translation
            PRIMARY KEY (product_category_name)
    );
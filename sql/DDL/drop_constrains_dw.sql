-- =====================================================
-- DROP FOREIGN KEYS - DATA WAREHOUSE
-- =====================================================

EXEC(N'
DECLARE @comando NVARCHAR(MAX);

DECLARE fk_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT
        N''ALTER TABLE ''
        + QUOTENAME(SCHEMA_NAME(t.schema_id))
        + N''.''
        + QUOTENAME(t.name)
        + N'' DROP CONSTRAINT ''
        + QUOTENAME(fk.name)
    FROM sys.foreign_keys fk
    INNER JOIN sys.tables t
        ON fk.parent_object_id = t.object_id
    INNER JOIN sys.schemas s
        ON t.schema_id = s.schema_id
    WHERE s.name = ''dw'';

OPEN fk_cursor;

FETCH NEXT FROM fk_cursor INTO @comando;

WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC sp_executesql @comando;

    FETCH NEXT FROM fk_cursor INTO @comando;
END;

CLOSE fk_cursor;
DEALLOCATE fk_cursor;
')

-- =====================================================
-- DROP PRIMARY KEYS - DATA WAREHOUSE
-- =====================================================

IF OBJECT_ID('dw.fact_order_items', 'U') IS NOT NULL
    EXEC(N'ALTER TABLE dw.fact_order_items DROP CONSTRAINT IF EXISTS PK_fact_order_items');

IF OBJECT_ID('dw.fact_payments', 'U') IS NOT NULL
    EXEC(N'ALTER TABLE dw.fact_payments DROP CONSTRAINT IF EXISTS PK_fact_payments');

IF OBJECT_ID('dw.fact_reviews', 'U') IS NOT NULL
    EXEC(N'ALTER TABLE dw.fact_reviews DROP CONSTRAINT IF EXISTS PK_fact_reviews');

IF OBJECT_ID('dw.fact_orders', 'U') IS NOT NULL
    EXEC(N'ALTER TABLE dw.fact_orders DROP CONSTRAINT IF EXISTS PK_fact_orders');

IF OBJECT_ID('dw.dim_calendario', 'U') IS NOT NULL
    EXEC(N'ALTER TABLE dw.dim_calendario DROP CONSTRAINT IF EXISTS PK_dim_calendario');

IF OBJECT_ID('dw.dim_customers', 'U') IS NOT NULL
    EXEC(N'ALTER TABLE dw.dim_customers DROP CONSTRAINT IF EXISTS PK_dim_customers');

IF OBJECT_ID('dw.dim_products', 'U') IS NOT NULL
    EXEC(N'ALTER TABLE dw.dim_products DROP CONSTRAINT IF EXISTS PK_dim_products');

IF OBJECT_ID('dw.dim_sellers', 'U') IS NOT NULL
    EXEC(N'ALTER TABLE dw.dim_sellers DROP CONSTRAINT IF EXISTS PK_dim_sellers');

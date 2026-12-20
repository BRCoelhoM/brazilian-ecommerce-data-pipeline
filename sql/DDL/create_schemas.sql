IF NOT EXISTS (
    SELECT name
    FROM sys.schemas
    WHERE name = 'raw'
)
    EXEC('CREATE SCHEMA raw');

IF NOT EXISTS (
    SELECT name
    FROM sys.schemas
    WHERE name = 'staging'
)
    EXEC('CREATE SCHEMA staging');





-- Step 1: Create raw schema
CREATE SCHEMA IF NOT EXISTS raw;

-- Step 2: Register Parquet as a view
CREATE OR REPLACE VIEW raw.train_base AS
SELECT *
FROM read_parquet(
    '/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_base.parquet'
);

-- Step 3: Verify registration
SELECT COUNT(*) AS total_records
FROM raw.train_base;

SELECT
    table_schema,
    table_name,
    table_type
FROM information_schema.tables
WHERE table_schema = 'raw';
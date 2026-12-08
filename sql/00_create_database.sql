-- Attach a persistent DuckDB database
ATTACH 'database/home_credit.duckdb' AS home_credit;

-- Switch to the database
USE home_credit;

-- Create analytical schemas
CREATE SCHEMA IF NOT EXISTS raw;

CREATE SCHEMA IF NOT EXISTS staging;

CREATE SCHEMA IF NOT EXISTS core;

CREATE SCHEMA IF NOT EXISTS mart;

-- Verify database version
SELECT
    version();

-- Verify schemas
SELECT
    schema_name
FROM
    information_schema.schemata
ORDER BY
    schema_name;
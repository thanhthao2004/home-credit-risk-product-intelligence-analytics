-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: STAGING
-- VIEW: staging.stg_deposit_1
-- Grain: 1 row per deposit account per application (case_id, num_group1).
-- Cleaning rules:
--   1. Normalize column names to lowercase snake_case.
--   2. Cast date strings (*D, date_decision) via TRY_CAST(... AS DATE).
--   3. Convert masked missing sentinel 'a55475b1' in *M columns and blanks to NULL.
--   4. Consolidate partitioned raw views without altering source grain.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS staging;

CREATE OR REPLACE VIEW staging.stg_deposit_1 AS
    SELECT
        CAST(case_id AS BIGINT) AS case_id,
        amount_416A AS amount_416a,
        TRY_CAST(contractenddate_991D AS DATE) AS contractenddate_991d,
        CAST(num_group1 AS BIGINT) AS num_group1,
        TRY_CAST(openingdate_313D AS DATE) AS openingdate_313d
    FROM raw.train_deposit_1;

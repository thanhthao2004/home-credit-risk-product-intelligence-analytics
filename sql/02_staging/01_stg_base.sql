-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: STAGING
-- VIEW: staging.stg_base
-- Grain: 1 row per application (case_id).
-- Cleaning rules:
--   1. Normalize column names to lowercase snake_case.
--   2. Cast date strings (*D, date_decision) via TRY_CAST(... AS DATE).
--   3. Convert masked missing sentinel 'a55475b1' in *M columns and blanks to NULL.
--   4. Consolidate partitioned raw views without altering source grain.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS staging;

CREATE OR REPLACE VIEW staging.stg_base AS
    SELECT
        CAST(case_id AS BIGINT) AS case_id,
        TRY_CAST(date_decision AS DATE) AS date_decision,
        CAST(MONTH AS INTEGER) AS month_id,
        CAST(WEEK_NUM AS INTEGER) AS week_num,
        CAST(target AS SMALLINT) AS target
    FROM raw.train_base;

-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: STAGING
-- VIEW: staging.stg_debitcard_1
-- Grain: 1 row per debit card per application (case_id, num_group1).
-- Cleaning rules:
--   1. Normalize column names to lowercase snake_case.
--   2. Cast date strings (*D, date_decision) via TRY_CAST(... AS DATE).
--   3. Convert masked missing sentinel 'a55475b1' in *M columns and blanks to NULL.
--   4. Consolidate partitioned raw views without altering source grain.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS staging;

CREATE OR REPLACE VIEW staging.stg_debitcard_1 AS
    SELECT
        CAST(case_id AS BIGINT) AS case_id,
        last180dayaveragebalance_704A AS last180dayaveragebalance_704a,
        last180dayturnover_1134A AS last180dayturnover_1134a,
        last30dayturnover_651A AS last30dayturnover_651a,
        CAST(num_group1 AS BIGINT) AS num_group1,
        TRY_CAST(openingdate_857D AS DATE) AS openingdate_857d
    FROM raw.train_debitcard_1;

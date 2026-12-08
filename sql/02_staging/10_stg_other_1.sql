-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: STAGING
-- VIEW: staging.stg_other_1
-- Grain: 1 row per other-product summary per application (case_id, num_group1).
-- Cleaning rules:
--   1. Normalize column names to lowercase snake_case.
--   2. Cast date strings (*D, date_decision) via TRY_CAST(... AS DATE).
--   3. Convert masked missing sentinel 'a55475b1' in *M columns and blanks to NULL.
--   4. Consolidate partitioned raw views without altering source grain.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS staging;

CREATE OR REPLACE VIEW staging.stg_other_1 AS
    SELECT
        CAST(case_id AS BIGINT) AS case_id,
        amtdebitincoming_4809443A AS amtdebitincoming_4809443a,
        amtdebitoutgoing_4809440A AS amtdebitoutgoing_4809440a,
        amtdepositbalance_4809441A AS amtdepositbalance_4809441a,
        amtdepositincoming_4809444A AS amtdepositincoming_4809444a,
        amtdepositoutgoing_4809442A AS amtdepositoutgoing_4809442a,
        CAST(num_group1 AS BIGINT) AS num_group1
    FROM raw.train_other_1;

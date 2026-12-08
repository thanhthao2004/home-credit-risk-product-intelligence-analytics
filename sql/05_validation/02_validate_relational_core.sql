-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: VALIDATION (Milestone 2)
-- PURPOSE: Comprehensive relational data quality, PK/FK integrity,
--          cardinality, fan-out detection, and RAW -> STAGING -> CORE reconciliation.
-- ============================================================================

-- 1. Layer-to-Layer Row Count Reconciliation (RAW -> STAGING -> CORE)
WITH counts AS (
    SELECT 'base / application' AS entity,
           (SELECT COUNT(*) FROM raw.train_base) AS raw_rows,
           (SELECT COUNT(*) FROM staging.stg_base) AS staging_rows,
           (SELECT COUNT(*) FROM core.application) AS core_rows
    UNION ALL
    SELECT 'static_0 / application_static',
           (SELECT COUNT(*) FROM raw.train_static_0_0) + (SELECT COUNT(*) FROM raw.train_static_0_1),
           (SELECT COUNT(*) FROM staging.stg_static_0),
           (SELECT COUNT(*) FROM core.application_static)
    UNION ALL
    SELECT 'static_cb_0 / application_cb_summary',
           (SELECT COUNT(*) FROM raw.train_static_cb_0),
           (SELECT COUNT(*) FROM staging.stg_static_cb_0),
           (SELECT COUNT(*) FROM core.application_cb_summary)
    UNION ALL
    SELECT 'person_1 / person',
           (SELECT COUNT(*) FROM raw.train_person_1),
           (SELECT COUNT(*) FROM staging.stg_person_1),
           (SELECT COUNT(*) FROM core.person)
    UNION ALL
    SELECT 'applprev_1 / previous_application',
           (SELECT COUNT(*) FROM raw.train_applprev_1_0) + (SELECT COUNT(*) FROM raw.train_applprev_1_1),
           (SELECT COUNT(*) FROM staging.stg_applprev_1),
           (SELECT COUNT(*) FROM core.previous_application)
    UNION ALL
    SELECT 'credit_bureau_a_1 / credit_bureau_a_record',
           (SELECT COUNT(*) FROM raw.train_credit_bureau_a_1_0)
           + (SELECT COUNT(*) FROM raw.train_credit_bureau_a_1_1)
           + (SELECT COUNT(*) FROM raw.train_credit_bureau_a_1_2)
           + (SELECT COUNT(*) FROM raw.train_credit_bureau_a_1_3),
           (SELECT COUNT(*) FROM staging.stg_credit_bureau_a_1),
           (SELECT COUNT(*) FROM core.credit_bureau_a_record)
    UNION ALL
    SELECT 'credit_bureau_b_1 / credit_bureau_b_record',
           (SELECT COUNT(*) FROM raw.train_credit_bureau_b_1),
           (SELECT COUNT(*) FROM staging.stg_credit_bureau_b_1),
           (SELECT COUNT(*) FROM core.credit_bureau_b_record)
    UNION ALL
    SELECT 'deposit_1 / deposit_account',
           (SELECT COUNT(*) FROM raw.train_deposit_1),
           (SELECT COUNT(*) FROM staging.stg_deposit_1),
           (SELECT COUNT(*) FROM core.deposit_account)
    UNION ALL
    SELECT 'debitcard_1 / debit_card',
           (SELECT COUNT(*) FROM raw.train_debitcard_1),
           (SELECT COUNT(*) FROM staging.stg_debitcard_1),
           (SELECT COUNT(*) FROM core.debit_card)
    UNION ALL
    SELECT 'other_1 / other_product',
           (SELECT COUNT(*) FROM raw.train_other_1),
           (SELECT COUNT(*) FROM staging.stg_other_1),
           (SELECT COUNT(*) FROM core.other_product)
)
SELECT
    entity,
    raw_rows,
    staging_rows,
    core_rows,
    (raw_rows = staging_rows AND staging_rows = core_rows) AS is_reconciled
FROM counts
ORDER BY entity;

-- 2. Primary Key Uniqueness & Null Key Checks (Expect 0 violations)
SELECT 'core.application PK' AS check_name,
       COUNT(*) - COUNT(DISTINCT case_id) AS dup_keys,
       COUNT(*) FILTER (WHERE case_id IS NULL) AS null_keys
FROM core.application
UNION ALL
SELECT 'core.application_static PK',
       COUNT(*) - COUNT(DISTINCT case_id),
       COUNT(*) FILTER (WHERE case_id IS NULL)
FROM core.application_static
UNION ALL
SELECT 'core.application_cb_summary PK',
       COUNT(*) - COUNT(DISTINCT case_id),
       COUNT(*) FILTER (WHERE case_id IS NULL)
FROM core.application_cb_summary
UNION ALL
SELECT 'core.person PK',
       COUNT(*) - COUNT(DISTINCT (case_id, num_group1)),
       COUNT(*) FILTER (WHERE case_id IS NULL OR num_group1 IS NULL)
FROM core.person
UNION ALL
SELECT 'core.previous_application PK',
       COUNT(*) - COUNT(DISTINCT (case_id, num_group1)),
       COUNT(*) FILTER (WHERE case_id IS NULL OR num_group1 IS NULL)
FROM core.previous_application
UNION ALL
SELECT 'core.credit_bureau_a_record PK',
       COUNT(*) - COUNT(DISTINCT (case_id, num_group1)),
       COUNT(*) FILTER (WHERE case_id IS NULL OR num_group1 IS NULL)
FROM core.credit_bureau_a_record
UNION ALL
SELECT 'core.credit_bureau_b_record PK',
       COUNT(*) - COUNT(DISTINCT (case_id, num_group1)),
       COUNT(*) FILTER (WHERE case_id IS NULL OR num_group1 IS NULL)
FROM core.credit_bureau_b_record
UNION ALL
SELECT 'core.deposit_account PK',
       COUNT(*) - COUNT(DISTINCT (case_id, num_group1)),
       COUNT(*) FILTER (WHERE case_id IS NULL OR num_group1 IS NULL)
FROM core.deposit_account
UNION ALL
SELECT 'core.debit_card PK',
       COUNT(*) - COUNT(DISTINCT (case_id, num_group1)),
       COUNT(*) FILTER (WHERE case_id IS NULL OR num_group1 IS NULL)
FROM core.debit_card
UNION ALL
SELECT 'core.other_product PK',
       COUNT(*) - COUNT(DISTINCT (case_id, num_group1)),
       COUNT(*) FILTER (WHERE case_id IS NULL OR num_group1 IS NULL)
FROM core.other_product;

-- 3. Foreign Key Orphan Check (Expect 0 orphans across all 9 child tables)
SELECT 'application_static -> application' AS fk_check,
       COUNT(*) AS orphan_count
FROM core.application_static c LEFT JOIN core.application p USING (case_id) WHERE p.case_id IS NULL
UNION ALL
SELECT 'application_cb_summary -> application', COUNT(*)
FROM core.application_cb_summary c LEFT JOIN core.application p USING (case_id) WHERE p.case_id IS NULL
UNION ALL
SELECT 'person -> application', COUNT(*)
FROM core.person c LEFT JOIN core.application p USING (case_id) WHERE p.case_id IS NULL
UNION ALL
SELECT 'previous_application -> application', COUNT(*)
FROM core.previous_application c LEFT JOIN core.application p USING (case_id) WHERE p.case_id IS NULL
UNION ALL
SELECT 'credit_bureau_a_record -> application', COUNT(*)
FROM core.credit_bureau_a_record c LEFT JOIN core.application p USING (case_id) WHERE p.case_id IS NULL
UNION ALL
SELECT 'credit_bureau_b_record -> application', COUNT(*)
FROM core.credit_bureau_b_record c LEFT JOIN core.application p USING (case_id) WHERE p.case_id IS NULL
UNION ALL
SELECT 'deposit_account -> application', COUNT(*)
FROM core.deposit_account c LEFT JOIN core.application p USING (case_id) WHERE p.case_id IS NULL
UNION ALL
SELECT 'debit_card -> application', COUNT(*)
FROM core.debit_card c LEFT JOIN core.application p USING (case_id) WHERE p.case_id IS NULL
UNION ALL
SELECT 'other_product -> application', COUNT(*)
FROM core.other_product c LEFT JOIN core.application p USING (case_id) WHERE p.case_id IS NULL;

-- 4. Join Fan-Out Detection at Application Grain (Expect exact 1,526,659 rows)
SELECT
    (SELECT COUNT(*) FROM core.application) AS base_count,
    COUNT(*) AS joined_1to1_count,
    COUNT(*) - (SELECT COUNT(*) FROM core.application) AS fanout_delta
FROM core.application a
LEFT JOIN core.application_static s USING (case_id)
LEFT JOIN core.application_cb_summary cb USING (case_id)
LEFT JOIN core.person p ON a.case_id = p.case_id AND p.is_primary_applicant = TRUE;

-- 5. Target Distribution & Date Consistency in core.application
SELECT
    COUNT(*) AS total_apps,
    COUNT(*) FILTER (WHERE target NOT IN (0, 1) OR target IS NULL) AS invalid_targets,
    COUNT(*) FILTER (WHERE target = 0) AS non_default_count,
    COUNT(*) FILTER (WHERE target = 1) AS default_count,
    ROUND(COUNT(*) FILTER (WHERE target = 1) * 100.0 / COUNT(*), 4) AS default_rate_pct,
    MIN(date_decision) AS min_decision_date,
    MAX(date_decision) AS max_decision_date,
    COUNT(*) FILTER (WHERE CAST(strftime(date_decision, '%Y%m') AS INTEGER) <> decision_month) AS month_mismatch_count
FROM core.application;

-- 6. Numeric Range & Outlier Checks on Key Financial Attributes
SELECT
    'application_static.credit_amount' AS metric,
    COUNT(*) AS total_rows,
    COUNT(credit_amount) AS non_null_rows,
    COUNT(*) FILTER (WHERE credit_amount < 0) AS negative_values,
    ROUND(MIN(credit_amount), 2) AS min_val,
    ROUND(QUANTILE_CONT(credit_amount, 0.5), 2) AS median_val,
    ROUND(MAX(credit_amount), 2) AS max_val
FROM core.application_static
UNION ALL
SELECT
    'application_static.monthly_annuity',
    COUNT(*), COUNT(monthly_annuity), COUNT(*) FILTER (WHERE monthly_annuity < 0),
    ROUND(MIN(monthly_annuity), 2), ROUND(QUANTILE_CONT(monthly_annuity, 0.5), 2), ROUND(MAX(monthly_annuity), 2)
FROM core.application_static
UNION ALL
SELECT
    'person(primary).main_occupation_income',
    COUNT(*), COUNT(main_occupation_income), COUNT(*) FILTER (WHERE main_occupation_income < 0),
    ROUND(MIN(main_occupation_income), 2), ROUND(QUANTILE_CONT(main_occupation_income, 0.5), 2), ROUND(MAX(main_occupation_income), 2)
FROM core.person WHERE is_primary_applicant = TRUE
UNION ALL
SELECT
    'deposit_account.deposit_amount',
    COUNT(*), COUNT(deposit_amount), COUNT(*) FILTER (WHERE deposit_amount < 0),
    ROUND(MIN(deposit_amount), 2), ROUND(QUANTILE_CONT(deposit_amount, 0.5), 2), ROUND(MAX(deposit_amount), 2)
FROM core.deposit_account;

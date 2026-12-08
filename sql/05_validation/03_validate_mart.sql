-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: VALIDATION (Milestone 3 — MART Quality Gate)
-- PURPOSE: Validate MART object types, row counts, PK/FK integrity,
--          dimension resolution, fan-out, and exact reconciliation to CORE.
-- ============================================================================

-- 1. Structural Validation: Object Types in mart
SELECT table_name, table_type
FROM information_schema.tables
WHERE table_schema = 'mart'
ORDER BY table_type, table_name;

-- 2. Row Counts & PK Uniqueness / Null Checks
SELECT 'mart.dim_date' AS object_name, COUNT(*) AS row_count,
       COUNT(*) - COUNT(DISTINCT date_key) AS dup_pks,
       COUNT(*) FILTER (WHERE date_key IS NULL) AS null_pks
FROM mart.dim_date
UNION ALL
SELECT 'mart.dim_credit_product', COUNT(*),
       COUNT(*) - COUNT(DISTINCT product_key),
       COUNT(*) FILTER (WHERE product_key IS NULL)
FROM mart.dim_credit_product
UNION ALL
SELECT 'mart.dim_applicant_segment', COUNT(*),
       COUNT(*) - COUNT(DISTINCT applicant_segment_key),
       COUNT(*) FILTER (WHERE applicant_segment_key IS NULL)
FROM mart.dim_applicant_segment
UNION ALL
SELECT 'mart.dim_risk_profile', COUNT(*),
       COUNT(*) - COUNT(DISTINCT risk_profile_key),
       COUNT(*) FILTER (WHERE risk_profile_key IS NULL)
FROM mart.dim_risk_profile
UNION ALL
SELECT 'mart.fact_application', COUNT(*),
       COUNT(*) - COUNT(DISTINCT case_id),
       COUNT(*) FILTER (WHERE case_id IS NULL)
FROM mart.fact_application
UNION ALL
SELECT 'mart.fact_monthly_portfolio_snapshot', COUNT(*),
       COUNT(*) - COUNT(DISTINCT (decision_month, product_key)),
       COUNT(*) FILTER (WHERE decision_month IS NULL OR product_key IS NULL)
FROM mart.fact_monthly_portfolio_snapshot;

-- 3. Dimension Key Resolution & Unknown Member Check (Expect 0 unmatched / 0 -1s)
SELECT
    COUNT(*) FILTER (WHERE d.date_key IS NULL) AS unmatched_date,
    COUNT(*) FILTER (WHERE p.product_key IS NULL OR f.product_key = -1) AS unmatched_or_unknown_product,
    COUNT(*) FILTER (WHERE a.applicant_segment_key IS NULL OR f.applicant_segment_key = -1) AS unmatched_or_unknown_applicant_seg,
    COUNT(*) FILTER (WHERE r.risk_profile_key IS NULL OR f.risk_profile_key = -1) AS unmatched_or_unknown_risk_prof
FROM mart.fact_application f
LEFT JOIN mart.dim_date d ON f.date_key = d.date_key
LEFT JOIN mart.dim_credit_product p ON f.product_key = p.product_key
LEFT JOIN mart.dim_applicant_segment a ON f.applicant_segment_key = a.applicant_segment_key
LEFT JOIN mart.dim_risk_profile r ON f.risk_profile_key = r.risk_profile_key;

-- 4. Star Schema Join Fan-Out Check (Expect exact 1,526,659 rows)
SELECT
    (SELECT COUNT(*) FROM mart.fact_application) AS fact_rows,
    COUNT(*) AS star_joined_rows,
    COUNT(*) - (SELECT COUNT(*) FROM mart.fact_application) AS fanout_delta
FROM mart.fact_application f
JOIN mart.dim_date d ON f.date_key = d.date_key
JOIN mart.dim_credit_product p ON f.product_key = p.product_key
JOIN mart.dim_applicant_segment a ON f.applicant_segment_key = a.applicant_segment_key
JOIN mart.dim_risk_profile r ON f.risk_profile_key = r.risk_profile_key;

-- 5. Core-to-Mart Portfolio & Child Aggregation Reconciliation
SELECT
    'application_count' AS metric,
    (SELECT COUNT(*)::DOUBLE FROM core.application) AS core_val,
    (SELECT COUNT(*)::DOUBLE FROM mart.fact_application) AS mart_val,
    (SELECT SUM(application_cnt)::DOUBLE FROM mart.fact_monthly_portfolio_snapshot) AS snapshot_val
UNION ALL
SELECT
    'observed_default_count',
    (SELECT SUM(target)::DOUBLE FROM core.application),
    (SELECT SUM(target)::DOUBLE FROM mart.fact_application),
    (SELECT SUM(default_cnt)::DOUBLE FROM mart.fact_monthly_portfolio_snapshot)
UNION ALL
SELECT
    'total_credit_amount',
    (SELECT ROUND(SUM(credit_amount), 2) FROM core.application_static),
    (SELECT ROUND(SUM(credit_amount), 2) FROM mart.fact_application),
    (SELECT ROUND(SUM(total_credit_amount), 2) FROM mart.fact_monthly_portfolio_snapshot)
UNION ALL
SELECT
    'prev_app_count',
    (SELECT COUNT(*)::DOUBLE FROM core.previous_application),
    (SELECT SUM(prev_app_cnt)::DOUBLE FROM mart.fact_application),
    NULL
UNION ALL
SELECT
    'deposit_net_balance',
    (SELECT ROUND(SUM(deposit_amount), 2) FROM core.deposit_account),
    (SELECT ROUND(SUM(deposit_net_balance), 2) FROM mart.fact_application),
    NULL
UNION ALL
SELECT
    'deposit_positive_balance',
    (SELECT ROUND(SUM(GREATEST(deposit_amount, 0.0)), 2) FROM core.deposit_account),
    (SELECT ROUND(SUM(deposit_positive_balance), 2) FROM mart.fact_application),
    NULL
UNION ALL
SELECT
    'negative_deposit_cases',
    (SELECT COUNT(DISTINCT case_id)::DOUBLE FROM core.deposit_account WHERE deposit_amount < 0),
    (SELECT COUNT(*) FILTER (WHERE has_negative_deposit_flag)::DOUBLE FROM mart.fact_application),
    NULL
UNION ALL
SELECT
    'debit_turnover_180d',
    (SELECT ROUND(SUM(turnover_180d), 2) FROM core.debit_card),
    (SELECT ROUND(SUM(debit_turnover_180d), 2) FROM mart.fact_application),
    NULL;

-- 6. Historical Audit Views Row Count Reconciliation
SELECT 'mart.fact_previous_application' AS view_name,
       (SELECT COUNT(*) FROM core.previous_application) AS core_rows,
       (SELECT COUNT(*) FROM mart.fact_previous_application) AS view_rows
UNION ALL
SELECT 'mart.fact_credit_bureau_a',
       (SELECT COUNT(*) FROM core.credit_bureau_a_record),
       (SELECT COUNT(*) FROM mart.fact_credit_bureau_a)
UNION ALL
SELECT 'mart.fact_credit_bureau_b',
       (SELECT COUNT(*) FROM core.credit_bureau_b_record),
       (SELECT COUNT(*) FROM mart.fact_credit_bureau_b)
UNION ALL
SELECT 'mart.fact_deposit_account',
       (SELECT COUNT(*) FROM core.deposit_account),
       (SELECT COUNT(*) FROM mart.fact_deposit_account)
UNION ALL
SELECT 'mart.fact_debit_card',
       (SELECT COUNT(*) FROM core.debit_card),
       (SELECT COUNT(*) FROM mart.fact_debit_card);

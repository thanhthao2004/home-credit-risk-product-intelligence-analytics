-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: MART
-- TABLE: mart.fact_application
-- GRAIN: 1 row per credit application (case_id) — 1,526,659 rows
-- PK: (case_id)
-- FKs: date_key -> mart.dim_date(date_key)
--      product_key -> mart.dim_credit_product(product_key)
--      applicant_segment_key -> mart.dim_applicant_segment(applicant_segment_key)
--      risk_profile_key -> mart.dim_risk_profile(risk_profile_key)
-- NOTES:
--   * Every child entity is aggregated independently at case_id grain in its
--     own CTE before joining 1:1 to core.application (zero fan-out).
--   * Credit Bureau A: MAX() is used for applicant-level repeated totals
--     (existing_debt_outstanding, existing_debt_overdue); SUM() is used for
--     per-slot totals (total_active_outstand_debt, total_active_overdue_debt).
--   * Deposit accounts: negative balances are preserved; net and positive
--     balances are stored separately.
--   * target / is_default represent observed historical outcomes, not PD.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS mart;

DROP TABLE IF EXISTS mart.fact_application;

CREATE TABLE mart.fact_application (
    case_id                         BIGINT PRIMARY KEY,
    date_key                        DATE NOT NULL,
    decision_month                  INTEGER NOT NULL,
    decision_week_num               INTEGER NOT NULL,
    product_key                     INTEGER NOT NULL,
    applicant_segment_key           INTEGER NOT NULL,
    risk_profile_key                INTEGER NOT NULL,
    -- Observed historical outcome
    target                          SMALLINT NOT NULL,
    is_default                      BOOLEAN NOT NULL,
    -- Core loan & pricing
    credit_amount                   DOUBLE,
    disbursed_credit_amount         DOUBLE,
    downpayment_amount              DOUBLE,
    monthly_annuity                 DOUBLE,
    credit_price                    DOUBLE,
    effective_interest_rate         DOUBLE,
    payment_count                   DOUBLE,
    -- Applicant & internal debt/installment indicators
    age_years                       INTEGER,
    primary_income_amount           DOUBLE,
    annuity_to_income_ratio         DOUBLE,
    current_debt                    DOUBLE,
    total_debt                      DOUBLE,
    max_dpd_tolerance               DOUBLE,
    num_active_credits              DOUBLE,
    num_rejects_9m                  DOUBLE,
    num_installments                DOUBLE,
    pct_installments_paid_late_1d   DOUBLE,
    -- External CB summary indicators
    has_cb_summary_flag             BOOLEAN NOT NULL,
    cb_coverage_segment             VARCHAR NOT NULL,
    cb_contracts_sum                DOUBLE,
    cb_queries_30d                  DOUBLE,
    cb_queries_360d                 DOUBLE,
    tax_deductions_sum              DOUBLE,
    -- Previous Home Credit applications (case_id rollup)
    has_prev_app_flag               BOOLEAN NOT NULL,
    prev_app_cnt                    INTEGER NOT NULL,
    prev_approved_cnt               INTEGER NOT NULL,
    prev_denied_cancelled_cnt       INTEGER NOT NULL,
    prev_active_cnt                 INTEGER NOT NULL,
    prev_closed_cnt                 INTEGER NOT NULL,
    prev_total_credit_amount        DOUBLE NOT NULL,
    prev_max_dpd_tolerance          DOUBLE,
    -- Credit Bureau A (case_id rollup)
    has_cba_record_flag             BOOLEAN NOT NULL,
    cba_slot_cnt                    INTEGER NOT NULL,
    cba_active_contracts_cnt        INTEGER NOT NULL,
    cba_existing_debt_outstanding   DOUBLE,
    cba_existing_debt_overdue       DOUBLE,
    cba_slot_active_outstand_sum    DOUBLE,
    cba_slot_active_overdue_sum     DOUBLE,
    cba_max_dpd                     DOUBLE,
    -- Credit Bureau B (case_id rollup)
    has_cbb_record_flag             BOOLEAN NOT NULL,
    cbb_record_cnt                  INTEGER NOT NULL,
    cbb_debt_value_sum              DOUBLE NOT NULL,
    cbb_overdue_value_sum           DOUBLE NOT NULL,
    -- Deposit accounts (case_id rollup; preserves negative balances)
    has_deposit_flag                BOOLEAN NOT NULL,
    deposit_acct_cnt                INTEGER NOT NULL,
    deposit_net_balance             DOUBLE NOT NULL,
    deposit_positive_balance        DOUBLE NOT NULL,
    has_negative_deposit_flag       BOOLEAN NOT NULL,
    -- Debit cards (case_id rollup)
    has_debit_card_flag             BOOLEAN NOT NULL,
    debit_card_cnt                  INTEGER NOT NULL,
    debit_avg_balance_180d          DOUBLE NOT NULL,
    debit_turnover_180d             DOUBLE NOT NULL,
    debit_turnover_30d              DOUBLE NOT NULL,
    -- Other products (case_id rollup)
    has_other_product_flag          BOOLEAN NOT NULL,
    other_deposit_balance           DOUBLE NOT NULL,
    FOREIGN KEY (date_key) REFERENCES mart.dim_date(date_key),
    FOREIGN KEY (product_key) REFERENCES mart.dim_credit_product(product_key),
    FOREIGN KEY (applicant_segment_key) REFERENCES mart.dim_applicant_segment(applicant_segment_key),
    FOREIGN KEY (risk_profile_key) REFERENCES mart.dim_risk_profile(risk_profile_key)
);

INSERT INTO mart.fact_application
WITH prev_agg AS (
    SELECT
        case_id,
        COUNT(*)::INTEGER AS prev_app_cnt,
        COUNT(*) FILTER (WHERE status_code IN ('A', 'K', 'N', 'Q', 'S', 'L', 'H'))::INTEGER AS prev_approved_cnt,
        COUNT(*) FILTER (WHERE status_code IN ('D', 'T'))::INTEGER AS prev_denied_cancelled_cnt,
        COUNT(*) FILTER (WHERE status_code = 'A')::INTEGER AS prev_active_cnt,
        COUNT(*) FILTER (WHERE status_code = 'K')::INTEGER AS prev_closed_cnt,
        COALESCE(SUM(credit_amount), 0.0) AS prev_total_credit_amount,
        MAX(max_dpd_tolerance) AS prev_max_dpd_tolerance
    FROM core.previous_application
    GROUP BY case_id
),
cba_agg AS (
    SELECT
        case_id,
        COUNT(*)::INTEGER AS cba_slot_cnt,
        GREATEST(
            COALESCE(MAX(active_contracts_count), 0),
            COUNT(*) FILTER (WHERE active_contract_status IS NOT NULL)
        )::INTEGER AS cba_active_contracts_cnt,
        MAX(existing_debt_outstanding) AS cba_existing_debt_outstanding,
        MAX(existing_debt_overdue) AS cba_existing_debt_overdue,
        SUM(total_active_outstand_debt) AS cba_slot_active_outstand_sum,
        SUM(total_active_overdue_debt) AS cba_slot_active_overdue_sum,
        GREATEST(
            COALESCE(MAX(active_dpd_max), 0.0),
            COALESCE(MAX(closed_dpd_max), 0.0)
        ) AS cba_max_dpd
    FROM core.credit_bureau_a_record
    GROUP BY case_id
),
cbb_agg AS (
    SELECT
        case_id,
        COUNT(*)::INTEGER AS cbb_record_cnt,
        COALESCE(SUM(debt_value), 0.0) AS cbb_debt_value_sum,
        COALESCE(SUM(debt_past_due_value), 0.0) AS cbb_overdue_value_sum
    FROM core.credit_bureau_b_record
    GROUP BY case_id
),
dep_agg AS (
    SELECT
        case_id,
        COUNT(*)::INTEGER AS deposit_acct_cnt,
        COALESCE(SUM(deposit_amount), 0.0) AS deposit_net_balance,
        COALESCE(SUM(GREATEST(deposit_amount, 0.0)), 0.0) AS deposit_positive_balance,
        (MAX(CASE WHEN deposit_amount < 0 THEN 1 ELSE 0 END) = 1) AS has_negative_deposit_flag
    FROM core.deposit_account
    GROUP BY case_id
),
deb_agg AS (
    SELECT
        case_id,
        COUNT(*)::INTEGER AS debit_card_cnt,
        COALESCE(SUM(avg_balance_180d), 0.0) AS debit_avg_balance_180d,
        COALESCE(SUM(turnover_180d), 0.0) AS debit_turnover_180d,
        COALESCE(SUM(turnover_30d), 0.0) AS debit_turnover_30d
    FROM core.debit_card
    GROUP BY case_id
),
oth_agg AS (
    SELECT
        case_id,
        COALESCE(SUM(deposit_balance), 0.0) AS other_deposit_balance
    FROM core.other_product
    GROUP BY case_id
),
base_enriched AS (
    SELECT
        a.case_id,
        a.date_decision AS date_key,
        a.decision_month,
        a.decision_week_num,
        a.target,
        a.is_default,
        -- Product natural keys (coalesced identically to dim_credit_product)
        COALESCE(s.credit_type, 'Unknown') AS n_credit_type,
        COALESCE(s.disbursement_type, 'Unknown') AS n_disbursement_type,
        COALESCE(s.init_transaction_code, 'Unknown') AS n_init_transaction_code,
        COALESCE(s.application_process_type, 'Unknown') AS n_application_process_type,
        COALESCE(CAST(s.is_cross_sell AS VARCHAR), 'Unknown') AS n_is_cross_sell_flag,
        COALESCE(CAST(s.is_debit_card AS VARCHAR), 'Unknown') AS n_is_debit_card_flag,
        -- Applicant segment natural keys (coalesced identically to dim_applicant_segment)
        COALESCE(p.sex, 'Unknown') AS n_sex,
        CASE
            WHEN p.birth_date IS NULL THEN 'Unknown'
            WHEN DATE_DIFF('year', p.birth_date, a.date_decision) < 26 THEN '20-25'
            WHEN DATE_DIFF('year', p.birth_date, a.date_decision) < 36 THEN '26-35'
            WHEN DATE_DIFF('year', p.birth_date, a.date_decision) < 46 THEN '36-45'
            WHEN DATE_DIFF('year', p.birth_date, a.date_decision) < 56 THEN '46-55'
            ELSE '56-76'
        END AS n_age_band,
        CASE
            WHEN p.main_occupation_income IS NULL THEN 'Unknown'
            WHEN p.main_occupation_income <= 0 THEN '<= 0 / Unspecified'
            WHEN p.main_occupation_income <= 25000 THEN '1 - 25,000'
            WHEN p.main_occupation_income <= 45000 THEN '25,001 - 45,000'
            WHEN p.main_occupation_income <= 70000 THEN '45,001 - 70,000'
            WHEN p.main_occupation_income <= 100000 THEN '70,001 - 100,000'
            ELSE '> 100,000'
        END AS n_income_band,
        COALESCE(p.income_type, 'Unknown') AS n_income_type,
        COALESCE(p.employment_length_band, 'Unknown') AS n_employment_length_band,
        COALESCE(p.family_state, 'Unknown') AS n_family_state,
        -- Risk profile natural keys (coalesced identically to dim_risk_profile)
        CASE WHEN cb.case_id IS NULL THEN 'No CB Summary' ELSE 'CB Summary Matched' END AS n_cb_summary_status,
        CASE
            WHEN s.max_dpd_tolerance IS NULL THEN 'No Prior HC DPD'
            WHEN s.max_dpd_tolerance = 0 THEN '0 DPD'
            WHEN s.max_dpd_tolerance <= 30 THEN '1-30 DPD'
            ELSE '> 30 DPD'
        END AS n_hc_dpd_tier,
        COALESCE(s.last_prev_app_status, 'No Prior HC App') AS n_last_prev_app_status,
        CASE
            WHEN s.num_rejects_9m IS NULL THEN 'Unknown'
            WHEN s.num_rejects_9m > 0 THEN 'Prior Rejects (9m)'
            ELSE 'No Rejects (9m)'
        END AS n_recent_reject_flag,
        -- Measures
        s.credit_amount,
        s.disbursed_credit_amount,
        s.downpayment_amount,
        s.monthly_annuity,
        s.credit_price,
        s.effective_interest_rate,
        s.payment_count,
        CASE
            WHEN p.birth_date IS NOT NULL THEN DATE_DIFF('year', p.birth_date, a.date_decision)::INTEGER
            ELSE NULL
        END AS age_years,
        p.main_occupation_income AS primary_income_amount,
        CASE
            WHEN p.main_occupation_income > 0 AND s.monthly_annuity IS NOT NULL
            THEN s.monthly_annuity / p.main_occupation_income
            ELSE NULL
        END AS annuity_to_income_ratio,
        s.current_debt,
        s.total_debt,
        s.max_dpd_tolerance,
        s.num_active_credits,
        s.num_rejects_9m,
        s.num_installments,
        s.pct_installments_paid_late_1d,
        (cb.case_id IS NOT NULL) AS has_cb_summary_flag,
        cb.cb_contracts_sum,
        cb.cb_queries_30d,
        cb.cb_queries_360d,
        cb.tax_deductions_sum
    FROM core.application a
    JOIN core.application_static s USING (case_id)
    LEFT JOIN core.application_cb_summary cb USING (case_id)
    LEFT JOIN core.person p
        ON a.case_id = p.case_id
       AND p.is_primary_applicant = TRUE
)
SELECT
    b.case_id,
    b.date_key,
    b.decision_month,
    b.decision_week_num,
    COALESCE(dp.product_key, -1) AS product_key,
    COALESCE(das.applicant_segment_key, -1) AS applicant_segment_key,
    COALESCE(drp.risk_profile_key, -1) AS risk_profile_key,
    b.target,
    b.is_default,
    b.credit_amount,
    b.disbursed_credit_amount,
    b.downpayment_amount,
    b.monthly_annuity,
    b.credit_price,
    b.effective_interest_rate,
    b.payment_count,
    b.age_years,
    b.primary_income_amount,
    b.annuity_to_income_ratio,
    b.current_debt,
    b.total_debt,
    b.max_dpd_tolerance,
    b.num_active_credits,
    b.num_rejects_9m,
    b.num_installments,
    b.pct_installments_paid_late_1d,
    b.has_cb_summary_flag,
    CASE
        WHEN NOT b.has_cb_summary_flag THEN 'No External CB Record'
        WHEN cba.case_id IS NOT NULL OR cbb.case_id IS NOT NULL THEN 'CB-A/B & Summary'
        ELSE 'CB Summary Only'
    END AS cb_coverage_segment,
    b.cb_contracts_sum,
    b.cb_queries_30d,
    b.cb_queries_360d,
    b.tax_deductions_sum,
    -- Previous applications
    (pa.case_id IS NOT NULL) AS has_prev_app_flag,
    COALESCE(pa.prev_app_cnt, 0) AS prev_app_cnt,
    COALESCE(pa.prev_approved_cnt, 0) AS prev_approved_cnt,
    COALESCE(pa.prev_denied_cancelled_cnt, 0) AS prev_denied_cancelled_cnt,
    COALESCE(pa.prev_active_cnt, 0) AS prev_active_cnt,
    COALESCE(pa.prev_closed_cnt, 0) AS prev_closed_cnt,
    COALESCE(pa.prev_total_credit_amount, 0.0) AS prev_total_credit_amount,
    pa.prev_max_dpd_tolerance,
    -- Credit Bureau A
    (cba.case_id IS NOT NULL) AS has_cba_record_flag,
    COALESCE(cba.cba_slot_cnt, 0) AS cba_slot_cnt,
    COALESCE(cba.cba_active_contracts_cnt, 0) AS cba_active_contracts_cnt,
    cba.cba_existing_debt_outstanding,
    cba.cba_existing_debt_overdue,
    cba.cba_slot_active_outstand_sum,
    cba.cba_slot_active_overdue_sum,
    cba.cba_max_dpd,
    -- Credit Bureau B
    (cbb.case_id IS NOT NULL) AS has_cbb_record_flag,
    COALESCE(cbb.cbb_record_cnt, 0) AS cbb_record_cnt,
    COALESCE(cbb.cbb_debt_value_sum, 0.0) AS cbb_debt_value_sum,
    COALESCE(cbb.cbb_overdue_value_sum, 0.0) AS cbb_overdue_value_sum,
    -- Deposit accounts
    (dep.case_id IS NOT NULL) AS has_deposit_flag,
    COALESCE(dep.deposit_acct_cnt, 0) AS deposit_acct_cnt,
    COALESCE(dep.deposit_net_balance, 0.0) AS deposit_net_balance,
    COALESCE(dep.deposit_positive_balance, 0.0) AS deposit_positive_balance,
    COALESCE(dep.has_negative_deposit_flag, FALSE) AS has_negative_deposit_flag,
    -- Debit cards
    (deb.case_id IS NOT NULL) AS has_debit_card_flag,
    COALESCE(deb.debit_card_cnt, 0) AS debit_card_cnt,
    COALESCE(deb.debit_avg_balance_180d, 0.0) AS debit_avg_balance_180d,
    COALESCE(deb.debit_turnover_180d, 0.0) AS debit_turnover_180d,
    COALESCE(deb.debit_turnover_30d, 0.0) AS debit_turnover_30d,
    -- Other products
    (oth.case_id IS NOT NULL) AS has_other_product_flag,
    COALESCE(oth.other_deposit_balance, 0.0) AS other_deposit_balance
FROM base_enriched b
LEFT JOIN mart.dim_credit_product dp
    ON dp.credit_type = b.n_credit_type
   AND dp.disbursement_type = b.n_disbursement_type
   AND dp.init_transaction_code = b.n_init_transaction_code
   AND dp.application_process_type = b.n_application_process_type
   AND dp.is_cross_sell_flag = b.n_is_cross_sell_flag
   AND dp.is_debit_card_flag = b.n_is_debit_card_flag
LEFT JOIN mart.dim_applicant_segment das
    ON das.sex = b.n_sex
   AND das.age_band = b.n_age_band
   AND das.income_band = b.n_income_band
   AND das.income_type = b.n_income_type
   AND das.employment_length_band = b.n_employment_length_band
   AND das.family_state = b.n_family_state
LEFT JOIN mart.dim_risk_profile drp
    ON drp.cb_summary_status = b.n_cb_summary_status
   AND drp.hc_dpd_tier = b.n_hc_dpd_tier
   AND drp.last_prev_app_status = b.n_last_prev_app_status
   AND drp.recent_reject_flag = b.n_recent_reject_flag
LEFT JOIN prev_agg pa USING (case_id)
LEFT JOIN cba_agg cba USING (case_id)
LEFT JOIN cbb_agg cbb USING (case_id)
LEFT JOIN dep_agg dep USING (case_id)
LEFT JOIN deb_agg deb USING (case_id)
LEFT JOIN oth_agg oth USING (case_id);

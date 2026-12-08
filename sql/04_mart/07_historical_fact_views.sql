-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: MART (Historical Audit Views — Zero-Copy over CORE)
-- PURPOSE: Preserve original (case_id, num_group1) historical grain for
--          DuckDB SQL drill-through and auditability without duplicating
--          multi-million-row tables or causing Power BI Import fan-out.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS mart;

CREATE OR REPLACE VIEW mart.fact_previous_application AS
SELECT
    case_id,
    num_group1,
    creation_date,
    approval_date,
    activation_date,
    status_code,
    credit_type,
    init_transaction_code,
    is_cross_sell,
    is_debit_card,
    credit_amount,
    downpayment_amount,
    monthly_annuity,
    current_debt,
    outstanding_debt,
    tenor_months,
    actual_dpd,
    max_dpd_tolerance,
    reject_reason_code,
    cancel_reason_code
FROM core.previous_application;

CREATE OR REPLACE VIEW mart.fact_credit_bureau_a AS
SELECT
    case_id,
    num_group1,
    refresh_date,
    active_contract_status,
    active_classification,
    active_purpose,
    active_total_amount,
    active_outstanding_amount,
    active_overdue_amount,
    active_dpd_max,
    closed_contract_status,
    closed_classification,
    closed_purpose,
    closed_total_amount,
    closed_outstanding_amount,
    closed_overdue_amount,
    closed_dpd_max,
    existing_debt_outstanding,
    existing_debt_overdue,
    active_contracts_count,
    closed_contracts_count,
    total_active_outstand_debt,
    total_active_overdue_debt
FROM core.credit_bureau_a_record;

CREATE OR REPLACE VIEW mart.fact_credit_bureau_b AS
SELECT
    case_id,
    num_group1,
    contract_date,
    contract_maturity_date,
    last_update_date,
    contract_status_code,
    contract_type_code,
    purpose_code,
    credit_amount,
    credit_limit_active,
    debt_value,
    debt_past_due_value,
    residual_amount,
    dpd_max,
    pmt_days_overdue
FROM core.credit_bureau_b_record;

CREATE OR REPLACE VIEW mart.fact_deposit_account AS
SELECT
    case_id,
    num_group1,
    deposit_amount,
    GREATEST(deposit_amount, 0.0) AS deposit_positive_amount,
    (deposit_amount < 0) AS is_negative_deposit,
    opening_date,
    contract_end_date
FROM core.deposit_account;

CREATE OR REPLACE VIEW mart.fact_debit_card AS
SELECT
    case_id,
    num_group1,
    opening_date,
    avg_balance_180d,
    turnover_180d,
    turnover_30d
FROM core.debit_card;

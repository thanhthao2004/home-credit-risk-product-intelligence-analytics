# MART Dimensional Data Dictionary

**Database:** `database/home_credit.duckdb` (`mart` schema)
**Objects:** 6 Materialized Tables (Power BI Star Schema) + 5 Zero-Copy Historical Audit Views

## Core KPI Definitions (Observed Historical Metrics)
- **Observed Default Count:** `SUM(target)` (applications with `target = 1`)
- **Observed Historical Default Rate (%):** `SUM(target) * 100.0 / COUNT(*)` (never label as predicted PD)
- **Observed Repayment Rate (%):** `100.0 - Observed Historical Default Rate (%)`

## `mart.dim_date` (TABLE)
- **Grain:** 1 row per calendar day (2019-01-01..2020-10-05)
- **Primary Key:** `date_key` | **Rows:** `644`

| Column | Type | Nullable |
|---|---|---|
| `date_key` | `DATE` | NO |
| `year` | `INTEGER` | NO |
| `quarter` | `INTEGER` | NO |
| `year_quarter` | `VARCHAR` | NO |
| `month_num` | `INTEGER` | NO |
| `month_name` | `VARCHAR` | NO |
| `month_short` | `VARCHAR` | NO |
| `decision_month` | `INTEGER` | NO |
| `year_month_label` | `VARCHAR` | NO |
| `week_num` | `INTEGER` | NO |
| `week_start_date` | `DATE` | NO |
| `week_end_date` | `DATE` | NO |
| `day_of_week_num` | `INTEGER` | NO |
| `day_name` | `VARCHAR` | NO |
| `is_weekend` | `BOOLEAN` | NO |
| `is_partial_month_flag` | `BOOLEAN` | NO |

## `mart.dim_credit_product` (TABLE)
- **Grain:** 1 row per distinct coalesced product/channel + Unknown (-1)
- **Primary Key:** `product_key` | **Rows:** `29`

| Column | Type | Nullable |
|---|---|---|
| `product_key` | `INTEGER` | NO |
| `credit_type` | `VARCHAR` | NO |
| `disbursement_type` | `VARCHAR` | NO |
| `init_transaction_code` | `VARCHAR` | NO |
| `application_process_type` | `VARCHAR` | NO |
| `is_cross_sell_flag` | `VARCHAR` | NO |
| `is_debit_card_flag` | `VARCHAR` | NO |
| `product_category` | `VARCHAR` | NO |
| `is_unknown_member` | `BOOLEAN` | NO |

## `mart.dim_applicant_segment` (TABLE)
- **Grain:** 1 row per primary-applicant demographic/income segment + Unknown (-1)
- **Primary Key:** `applicant_segment_key` | **Rows:** `4,699`

| Column | Type | Nullable |
|---|---|---|
| `applicant_segment_key` | `INTEGER` | NO |
| `sex` | `VARCHAR` | NO |
| `age_band` | `VARCHAR` | NO |
| `age_band_sort` | `INTEGER` | NO |
| `income_band` | `VARCHAR` | NO |
| `income_band_sort` | `INTEGER` | NO |
| `income_type` | `VARCHAR` | NO |
| `employment_length_band` | `VARCHAR` | NO |
| `employment_length_sort` | `INTEGER` | NO |
| `family_state` | `VARCHAR` | NO |
| `is_unknown_member` | `BOOLEAN` | NO |

## `mart.dim_risk_profile` (TABLE)
- **Grain:** 1 row per historical risk-profile combination + Unknown (-1)
- **Primary Key:** `risk_profile_key` | **Rows:** `103`

| Column | Type | Nullable |
|---|---|---|
| `risk_profile_key` | `INTEGER` | NO |
| `cb_summary_status` | `VARCHAR` | NO |
| `hc_dpd_tier` | `VARCHAR` | NO |
| `hc_dpd_tier_sort` | `INTEGER` | NO |
| `last_prev_app_status` | `VARCHAR` | NO |
| `last_prev_app_status_label` | `VARCHAR` | NO |
| `recent_reject_flag` | `VARCHAR` | NO |
| `recent_reject_sort` | `INTEGER` | NO |
| `is_unknown_member` | `BOOLEAN` | NO |

## `mart.fact_application` (TABLE)
- **Grain:** 1 row per credit application (case_id)
- **Primary Key:** `case_id` | **Rows:** `1,526,659`

| Column | Type | Nullable |
|---|---|---|
| `case_id` | `BIGINT` | NO |
| `date_key` | `DATE` | NO |
| `decision_month` | `INTEGER` | NO |
| `decision_week_num` | `INTEGER` | NO |
| `product_key` | `INTEGER` | NO |
| `applicant_segment_key` | `INTEGER` | NO |
| `risk_profile_key` | `INTEGER` | NO |
| `target` | `SMALLINT` | NO |
| `is_default` | `BOOLEAN` | NO |
| `credit_amount` | `DOUBLE` | YES |
| `disbursed_credit_amount` | `DOUBLE` | YES |
| `downpayment_amount` | `DOUBLE` | YES |
| `monthly_annuity` | `DOUBLE` | YES |
| `credit_price` | `DOUBLE` | YES |
| `effective_interest_rate` | `DOUBLE` | YES |
| `payment_count` | `DOUBLE` | YES |
| `age_years` | `INTEGER` | YES |
| `primary_income_amount` | `DOUBLE` | YES |
| `annuity_to_income_ratio` | `DOUBLE` | YES |
| `current_debt` | `DOUBLE` | YES |
| `total_debt` | `DOUBLE` | YES |
| `max_dpd_tolerance` | `DOUBLE` | YES |
| `num_active_credits` | `DOUBLE` | YES |
| `num_rejects_9m` | `DOUBLE` | YES |
| `num_installments` | `DOUBLE` | YES |
| `pct_installments_paid_late_1d` | `DOUBLE` | YES |
| `has_cb_summary_flag` | `BOOLEAN` | NO |
| `cb_coverage_segment` | `VARCHAR` | NO |
| `cb_contracts_sum` | `DOUBLE` | YES |
| `cb_queries_30d` | `DOUBLE` | YES |
| `cb_queries_360d` | `DOUBLE` | YES |
| `tax_deductions_sum` | `DOUBLE` | YES |
| `has_prev_app_flag` | `BOOLEAN` | NO |
| `prev_app_cnt` | `INTEGER` | NO |
| `prev_approved_cnt` | `INTEGER` | NO |
| `prev_denied_cancelled_cnt` | `INTEGER` | NO |
| `prev_active_cnt` | `INTEGER` | NO |
| `prev_closed_cnt` | `INTEGER` | NO |
| `prev_total_credit_amount` | `DOUBLE` | NO |
| `prev_max_dpd_tolerance` | `DOUBLE` | YES |
| `has_cba_record_flag` | `BOOLEAN` | NO |
| `cba_slot_cnt` | `INTEGER` | NO |
| `cba_active_contracts_cnt` | `INTEGER` | NO |
| `cba_existing_debt_outstanding` | `DOUBLE` | YES |
| `cba_existing_debt_overdue` | `DOUBLE` | YES |
| `cba_slot_active_outstand_sum` | `DOUBLE` | YES |
| `cba_slot_active_overdue_sum` | `DOUBLE` | YES |
| `cba_max_dpd` | `DOUBLE` | YES |
| `has_cbb_record_flag` | `BOOLEAN` | NO |
| `cbb_record_cnt` | `INTEGER` | NO |
| `cbb_debt_value_sum` | `DOUBLE` | NO |
| `cbb_overdue_value_sum` | `DOUBLE` | NO |
| `has_deposit_flag` | `BOOLEAN` | NO |
| `deposit_acct_cnt` | `INTEGER` | NO |
| `deposit_net_balance` | `DOUBLE` | NO |
| `deposit_positive_balance` | `DOUBLE` | NO |
| `has_negative_deposit_flag` | `BOOLEAN` | NO |
| `has_debit_card_flag` | `BOOLEAN` | NO |
| `debit_card_cnt` | `INTEGER` | NO |
| `debit_avg_balance_180d` | `DOUBLE` | NO |
| `debit_turnover_180d` | `DOUBLE` | NO |
| `debit_turnover_30d` | `DOUBLE` | NO |
| `has_other_product_flag` | `BOOLEAN` | NO |
| `other_deposit_balance` | `DOUBLE` | NO |

## `mart.fact_monthly_portfolio_snapshot` (TABLE)
- **Grain:** 1 row per (decision_month, product_key)
- **Primary Key:** `(decision_month, product_key)` | **Rows:** `315`

| Column | Type | Nullable |
|---|---|---|
| `decision_month` | `INTEGER` | NO |
| `product_key` | `INTEGER` | NO |
| `is_partial_month_flag` | `BOOLEAN` | NO |
| `application_cnt` | `BIGINT` | NO |
| `default_cnt` | `BIGINT` | NO |
| `observed_default_rate_pct` | `DOUBLE` | NO |
| `observed_repayment_rate_pct` | `DOUBLE` | NO |
| `total_credit_amount` | `DOUBLE` | NO |
| `avg_credit_amount` | `DOUBLE` | YES |
| `total_monthly_annuity` | `DOUBLE` | NO |
| `avg_applicant_income` | `DOUBLE` | YES |

## `mart.fact_previous_application` (VIEW)
- **Grain:** 1 row per prior Home Credit application (case_id, num_group1)
- **Primary Key:** `(case_id, num_group1)` | **Rows:** `6,525,979`

| Column | Type | Nullable |
|---|---|---|
| `case_id` | `BIGINT` | YES |
| `num_group1` | `BIGINT` | YES |
| `creation_date` | `DATE` | YES |
| `approval_date` | `DATE` | YES |
| `activation_date` | `DATE` | YES |
| `status_code` | `VARCHAR` | YES |
| `credit_type` | `VARCHAR` | YES |
| `init_transaction_code` | `VARCHAR` | YES |
| `is_cross_sell` | `BOOLEAN` | YES |
| `is_debit_card` | `BOOLEAN` | YES |
| `credit_amount` | `DOUBLE` | YES |
| `downpayment_amount` | `DOUBLE` | YES |
| `monthly_annuity` | `DOUBLE` | YES |
| `current_debt` | `DOUBLE` | YES |
| `outstanding_debt` | `DOUBLE` | YES |
| `tenor_months` | `DOUBLE` | YES |
| `actual_dpd` | `DOUBLE` | YES |
| `max_dpd_tolerance` | `DOUBLE` | YES |
| `reject_reason_code` | `VARCHAR` | YES |
| `cancel_reason_code` | `VARCHAR` | YES |

## `mart.fact_credit_bureau_a` (VIEW)
- **Grain:** 1 row per CB-A indexed slot (case_id, num_group1)
- **Primary Key:** `(case_id, num_group1)` | **Rows:** `15,940,537`

| Column | Type | Nullable |
|---|---|---|
| `case_id` | `BIGINT` | YES |
| `num_group1` | `BIGINT` | YES |
| `refresh_date` | `DATE` | YES |
| `active_contract_status` | `VARCHAR` | YES |
| `active_classification` | `VARCHAR` | YES |
| `active_purpose` | `VARCHAR` | YES |
| `active_total_amount` | `DOUBLE` | YES |
| `active_outstanding_amount` | `DOUBLE` | YES |
| `active_overdue_amount` | `DOUBLE` | YES |
| `active_dpd_max` | `DOUBLE` | YES |
| `closed_contract_status` | `VARCHAR` | YES |
| `closed_classification` | `VARCHAR` | YES |
| `closed_purpose` | `VARCHAR` | YES |
| `closed_total_amount` | `DOUBLE` | YES |
| `closed_outstanding_amount` | `DOUBLE` | YES |
| `closed_overdue_amount` | `DOUBLE` | YES |
| `closed_dpd_max` | `DOUBLE` | YES |
| `existing_debt_outstanding` | `DOUBLE` | YES |
| `existing_debt_overdue` | `DOUBLE` | YES |
| `active_contracts_count` | `DOUBLE` | YES |
| `closed_contracts_count` | `DOUBLE` | YES |
| `total_active_outstand_debt` | `DOUBLE` | YES |
| `total_active_overdue_debt` | `DOUBLE` | YES |

## `mart.fact_credit_bureau_b` (VIEW)
- **Grain:** 1 row per CB-B contract record (case_id, num_group1)
- **Primary Key:** `(case_id, num_group1)` | **Rows:** `85,791`

| Column | Type | Nullable |
|---|---|---|
| `case_id` | `BIGINT` | YES |
| `num_group1` | `BIGINT` | YES |
| `contract_date` | `DATE` | YES |
| `contract_maturity_date` | `DATE` | YES |
| `last_update_date` | `DATE` | YES |
| `contract_status_code` | `VARCHAR` | YES |
| `contract_type_code` | `VARCHAR` | YES |
| `purpose_code` | `VARCHAR` | YES |
| `credit_amount` | `DOUBLE` | YES |
| `credit_limit_active` | `DOUBLE` | YES |
| `debt_value` | `DOUBLE` | YES |
| `debt_past_due_value` | `DOUBLE` | YES |
| `residual_amount` | `DOUBLE` | YES |
| `dpd_max` | `DOUBLE` | YES |
| `pmt_days_overdue` | `DOUBLE` | YES |

## `mart.fact_deposit_account` (VIEW)
- **Grain:** 1 row per deposit account (case_id, num_group1)
- **Primary Key:** `(case_id, num_group1)` | **Rows:** `145,086`

| Column | Type | Nullable |
|---|---|---|
| `case_id` | `BIGINT` | YES |
| `num_group1` | `BIGINT` | YES |
| `deposit_amount` | `DOUBLE` | YES |
| `deposit_positive_amount` | `DOUBLE` | YES |
| `is_negative_deposit` | `BOOLEAN` | YES |
| `opening_date` | `DATE` | YES |
| `contract_end_date` | `DATE` | YES |

## `mart.fact_debit_card` (VIEW)
- **Grain:** 1 row per debit card (case_id, num_group1)
- **Primary Key:** `(case_id, num_group1)` | **Rows:** `157,302`

| Column | Type | Nullable |
|---|---|---|
| `case_id` | `BIGINT` | YES |
| `num_group1` | `BIGINT` | YES |
| `opening_date` | `DATE` | YES |
| `avg_balance_180d` | `DOUBLE` | YES |
| `turnover_180d` | `DOUBLE` | YES |
| `turnover_30d` | `DOUBLE` | YES |

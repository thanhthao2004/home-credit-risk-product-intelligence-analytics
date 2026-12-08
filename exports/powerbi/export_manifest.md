# Power BI CSV Export Manifest

- **Export Timestamp:** 2026-12-08 08:51:09 UTC
- **Encoding:** UTF-8
- **NULL Representation:** Empty string (`""` / blank)
- **Date Format:** ISO-8601 (`YYYY-MM-DD`)
- **Decimal Format:** Standard unrounded/full-precision dot-decimal

> [!WARNING]
> **`fact_application.csv` (1,526,659 rows, estimated `435.7 MB` / `0.43 GiB`) was NOT exported** because current free disk space is `2.6 GiB` and exporting it would reduce free disk space to `~2.17 GiB` (below the `2.5 GiB` safety threshold). Once >= `3.0 GiB` is free, run `COPY mart.fact_application TO 'exports/powerbi/fact_application.csv' (HEADER, DELIMITER ',', NULL '');`.

## Exported Files

| CSV Filename | Source MART Table | Row Count | Col Count | File Size | Grain | Primary Key |
|---|---|---:|---:|---:|---|---|
| `dim_date.csv` | `mart.dim_date` | 644 | 16 | 63.6 KB | 1 row per calendar day (2019-01-01..2020-10-05) | `date_key` |
| `dim_credit_product.csv` | `mart.dim_credit_product` | 29 | 9 | 1.7 KB | 1 row per distinct coalesced product/channel + Unknown (-1) | `product_key` |
| `dim_applicant_segment.csv` | `mart.dim_applicant_segment` | 4,699 | 11 | 342.1 KB | 1 row per primary-applicant segment + Unknown (-1) | `applicant_segment_key` |
| `dim_risk_profile.csv` | `mart.dim_risk_profile` | 103 | 9 | 7.9 KB | 1 row per historical risk-profile combination + Unknown (-1) | `risk_profile_key` |
| `fact_monthly_portfolio_snapshot.csv` | `mart.fact_monthly_portfolio_snapshot` | 315 | 11 | 28.9 KB | 1 row per (decision_month, product_key) | `(decision_month, product_key)` |

## Column & Type Summary
### `dim_date.csv`
`date_key` (`DATE`), `year` (`INTEGER`), `quarter` (`INTEGER`), `year_quarter` (`VARCHAR`), `month_num` (`INTEGER`), `month_name` (`VARCHAR`), `month_short` (`VARCHAR`), `decision_month` (`INTEGER`), `year_month_label` (`VARCHAR`), `week_num` (`INTEGER`), `week_start_date` (`DATE`), `week_end_date` (`DATE`), `day_of_week_num` (`INTEGER`), `day_name` (`VARCHAR`), `is_weekend` (`BOOLEAN`), `is_partial_month_flag` (`BOOLEAN`)

### `dim_credit_product.csv`
`product_key` (`INTEGER`), `credit_type` (`VARCHAR`), `disbursement_type` (`VARCHAR`), `init_transaction_code` (`VARCHAR`), `application_process_type` (`VARCHAR`), `is_cross_sell_flag` (`VARCHAR`), `is_debit_card_flag` (`VARCHAR`), `product_category` (`VARCHAR`), `is_unknown_member` (`BOOLEAN`)

### `dim_applicant_segment.csv`
`applicant_segment_key` (`INTEGER`), `sex` (`VARCHAR`), `age_band` (`VARCHAR`), `age_band_sort` (`INTEGER`), `income_band` (`VARCHAR`), `income_band_sort` (`INTEGER`), `income_type` (`VARCHAR`), `employment_length_band` (`VARCHAR`), `employment_length_sort` (`INTEGER`), `family_state` (`VARCHAR`), `is_unknown_member` (`BOOLEAN`)

### `dim_risk_profile.csv`
`risk_profile_key` (`INTEGER`), `cb_summary_status` (`VARCHAR`), `hc_dpd_tier` (`VARCHAR`), `hc_dpd_tier_sort` (`INTEGER`), `last_prev_app_status` (`VARCHAR`), `last_prev_app_status_label` (`VARCHAR`), `recent_reject_flag` (`VARCHAR`), `recent_reject_sort` (`INTEGER`), `is_unknown_member` (`BOOLEAN`)

### `fact_monthly_portfolio_snapshot.csv`
`decision_month` (`INTEGER`), `product_key` (`INTEGER`), `is_partial_month_flag` (`BOOLEAN`), `application_cnt` (`BIGINT`), `default_cnt` (`BIGINT`), `observed_default_rate_pct` (`DOUBLE`), `observed_repayment_rate_pct` (`DOUBLE`), `total_credit_amount` (`DOUBLE`), `avg_credit_amount` (`DOUBLE`), `total_monthly_annuity` (`DOUBLE`), `avg_applicant_income` (`DOUBLE`)

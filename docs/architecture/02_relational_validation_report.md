# Relational Data Quality & Validation Report (Milestones 1–2)

**Database:** `database/home_credit.duckdb`  
**Validation SQL Suite:** [02_validate_relational_core.sql](file:///Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/sql/05_validation/02_validate_relational_core.sql)  
**Policy:** Zero silent deletions or record overwrites; anomalies are preserved and documented transparently.

---

## 1. Layer Reconciliation (`RAW -> STAGING -> CORE`)

| Logical Entity -> Core Table | `raw` Rows | `staging` Rows | `core` Rows | Status |
|---|---:|---:|---:|---|
| `train_base` -> `core.application` | 1,526,659 | 1,526,659 | 1,526,659 | **PASS** |
| `train_static_0` (2 parts) -> `core.application_static` | 1,526,659 | 1,526,659 | 1,526,659 | **PASS** |
| `train_static_cb_0` -> `core.application_cb_summary` | 1,500,476 | 1,500,476 | 1,500,476 | **PASS** |
| `train_person_1` -> `core.person` | 2,973,991 | 2,973,991 | 2,973,991 | **PASS** |
| `train_applprev_1` (2 parts) -> `core.previous_application` | 6,525,979 | 6,525,979 | 6,525,979 | **PASS** |
| `train_credit_bureau_a_1` (4 parts) -> `core.credit_bureau_a_record` | 15,940,537 | 15,940,537 | 15,940,537 | **PASS** |
| `train_credit_bureau_b_1` -> `core.credit_bureau_b_record` | 85,791 | 85,791 | 85,791 | **PASS** |
| `train_deposit_1` -> `core.deposit_account` | 145,086 | 145,086 | 145,086 | **PASS** |
| `train_debitcard_1` -> `core.debit_card` | 157,302 | 157,302 | 157,302 | **PASS** |
| `train_other_1` -> `core.other_product` | 51,109 | 51,109 | 51,109 | **PASS** |

---

## 2. Integrity, Cardinality & Outlier Checks

| Check Name | SQL Logic Summary | Expected Result | Actual Result | Status | Business Impact |
|---|---|---|---|---|---|
| **PK Uniqueness (all 10 `core` tables)** | `COUNT(*) - COUNT(DISTINCT pk)` | `0` duplicates across all 10 tables | `0` duplicates across all 10 tables | **PASS** | Guarantees clean entity grain and prevents aggregation inflation. |
| **PK Null Check (all 10 `core` tables)** | `COUNT(*) FILTER (WHERE pk IS NULL)` | `0` nulls | `0` nulls | **PASS** | Every record is uniquely addressable. |
| **FK Referential Integrity (9 child tables)** | `LEFT JOIN core.application` orphan check + DuckDB FK constraint | `0` orphan `case_id`s | `0` orphan `case_id`s | **PASS** | All historical and profile records map cleanly to valid applications. |
| **1:1 Join Fan-Out Detection** | `application` + `application_static` + `application_cb_summary` + `person (is_primary_applicant)` | `1,526,659` rows (`delta = 0`) | `1,526,659` rows (`delta = 0`) | **PASS** | Proves safe application-grain enrichment without row multiplication. |
| **Target Integrity & Balance** | `target IN (0, 1)` & distribution | `0` invalid targets | `0` invalid; `1,478,665` (0) vs `47,994` (1) = **3.1437%** default rate | **PASS** | Confirms clean class-imbalanced binary outcome (`3.14%` positive rate). |
| **Decision Date & Month Consistency** | `TRY_CAST(date_decision AS DATE)` & `strftime('%Y%m') = decision_month` | `0` invalid dates, `0` mismatches | `0` invalid, `0` mismatches (`2019-01-01` to `2020-10-05`) | **PASS** | Reliable 21-month temporal backbone for trend & cohort analysis. |
| **Partition Schema Consistency** | Compare column names/types across `_0`, `_1`, `_2`, `_3` partitions | `schema_match = True` | `True` for all 3 partitioned entities | **PASS** | Safe `UNION ALL` consolidation in `staging`. |
| **Financial Numeric Ranges** | Min / Median / Max & negative value check | Non-negative loan/annuity/income | `credit_amount` `[2,000, 950,000]`; `monthly_annuity` `[80.8, 106,007]`; `main_occupation_income` `[0, 200,000]` (0 negatives) | **PASS** | Core lending amounts and incomes are clean and realistic. |
| **Deposit Amount Negative Check** | `deposit_account.deposit_amount < 0` | Monitor for overdrawn/reversal rows | `10` negative rows (min `-40,000.0`, median `223.66`, max `12,213,286.0`) | **INFO (Preserved)** | Preserved without deletion; must be accounted for in liquidity aggregations (e.g., `GREATEST(deposit_amount, 0)` vs net balance). |

# MART Validation & Quality Gate Report (Milestone 3)

**Database:** `database/home_credit.duckdb` (`2.5 GiB` | `2.8 GiB` free disk after build)  
**Validation Suite:** [03_validate_mart.sql](file:///Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/sql/05_validation/03_validate_mart.sql)  
**Run Date:** `2026-12-08`

---

## 1. Structural, Grain & Key Validation

| Check Name | Expected Result | Actual Result | Status | Severity |
|---|---|---|---|---|
| **MART Object Inventory** | 6 `BASE TABLE` + 5 `VIEW` | 6 `BASE TABLE` + 5 `VIEW` | **PASS** | Critical |
| **`mart.dim_date` PK & Rows** | 644 rows, 0 dup PKs, 0 null PKs | 644 rows, 0 dup, 0 null | **PASS** | Critical |
| **`mart.dim_credit_product` PK & Rows** | ~29 rows (28 + `-1`), 0 dup, 0 null | 29 rows, 0 dup, 0 null | **PASS** | Critical |
| **`mart.dim_applicant_segment` PK & Rows** | Primary-applicant segments + `-1`, 0 dup, 0 null | 4,699 rows, 0 dup, 0 null | **PASS** | Critical |
| **`mart.dim_risk_profile` PK & Rows** | Risk profiles + `-1`, 0 dup, 0 null | 103 rows, 0 dup, 0 null | **PASS** | Critical |
| **`mart.fact_application` PK & Grain** | 1,526,659 rows, 0 dup `case_id`, 0 null | 1,526,659 rows, 0 dup, 0 null | **PASS** | Critical |
| **`mart.fact_monthly_portfolio_snapshot` PK** | `(decision_month, product_key)` unique, 0 null | 315 rows, 0 dup, 0 null | **PASS** | Critical |
| **Dimension FK Resolution** | 0 unmatched or `-1` Unknown FKs | 0 unmatched across all 4 dimensions | **PASS** | Critical |
| **Star Schema Join Fan-Out** | `star_joined_rows = 1,526,659` (`delta = 0`) | `1,526,659` (`delta = 0`) | **PASS** | Critical |

---

## 2. Core-to-Mart Aggregation Reconciliation

| Metric | `core` Value | `mart.fact_application` | `mart.fact_monthly_portfolio_snapshot` | Status | Severity |
|---|---:|---:|---:|---|---|
| **Application Count** | `1,526,659` | `1,526,659` | `1,526,659` | **PASS** | Critical |
| **Observed Default Count (`SUM(target)`)** | `47,994` | `47,994` | `47,994` | **PASS** | Critical |
| **Observed Historical Default Rate (%)** | `3.1437%` | `3.1437%` | `3.1437%` | **PASS** | Critical |
| **Total Credit Amount** | `76,134,728,341.75` | `76,134,728,341.74` | `76,134,728,341.74` | **PASS** *(0.01 IEEE-754 float rounding over 1.53M rows)* | High |
| **Previous Application Count** | `6,525,979` | `6,525,979` | — | **PASS** | High |
| **Deposit Net Balance** | `1,221,958,468.07` | `1,221,958,468.07` | — | **PASS** | High |
| **Deposit Positive Balance** | `1,222,085,247.23` | `1,222,085,247.23` | — | **PASS** | High |
| **Negative Deposit Cases Preserved** | `10` | `10` | — | **PASS** | High |
| **Debit Card 180d Turnover** | `426,557,648.89` | `426,557,648.89` | — | **PASS** | High |

---

## 3. Historical Audit Views Reconciliation

| View Name | `core` Rows | `mart` View Rows | Status |
|---|---:|---:|---|
| `mart.fact_previous_application` | 6,525,979 | 6,525,979 | **PASS** |
| `mart.fact_credit_bureau_a` | 15,940,537 | 15,940,537 | **PASS** |
| `mart.fact_credit_bureau_b` | 85,791 | 85,791 | **PASS** |
| `mart.fact_deposit_account` | 145,086 | 145,086 | **PASS** |
| `mart.fact_debit_card` | 157,302 | 157,302 | **PASS** |

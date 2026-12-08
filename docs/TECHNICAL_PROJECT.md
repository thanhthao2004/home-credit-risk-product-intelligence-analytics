# Credit Risk & Product Intelligence Platform — Comprehensive Technical Project & Interview Guide

**Project:** Credit Risk & Product Intelligence Platform  
**Dataset:** Home Credit – Credit Risk Model Stability (Kaggle)  
**Target Audience:** Business Data Analyst, Data Analyst, Analytics Engineer, and Junior Data Engineer Technical Interviews  
**Status Snapshot:** Milestones 1–3 (`RAW`, `STAGING`, `CORE`, `MART`, Validation, and 6 Power BI CSV Exports) are **implemented and verified** in `database/home_credit.duckdb`. Power BI Desktop dashboard development, DAX measures, and optional ML modeling are **planned / pending**.

---

## Table of Contents

1. [PART 1 — Executive Project Overview](#part-1--executive-project-overview)
2. [PART 2 — Input Data and Dataset Understanding](#part-2--input-data-and-dataset-understanding)
3. [PART 3 — Technical Stack and Engineering Environment](#part-3--technical-stack-and-engineering-environment)
4. [PART 4 — End-to-End ETL and Data Processing Milestones](#part-4--end-to-end-etl-and-data-processing-milestones)
5. [PART 5 — Data Quality and Data Anomaly Investigation](#part-5--data-quality-and-data-anomaly-investigation)
6. [PART 6 — Relational Modeling and Core Data Model](#part-6--relational-modeling-and-core-data-model)
7. [PART 7 — Data Mart and Star Schema Design](#part-7--data-mart-and-star-schema-design)
8. [PART 8 — SQL Knowledge Extracted from the Project](#part-8--sql-knowledge-extracted-from-the-project)
9. [PART 9 — Data Export and Power BI Preparation](#part-9--data-export-and-power-bi-preparation)
10. [PART 10 — Business Metrics and Analytical Interpretation](#part-10--business-metrics-and-analytical-interpretation)
11. [PART 11 — Technical Decisions and Trade-offs](#part-11--technical-decisions-and-trade-offs)
12. [PART 12 — Project Limitations and Future Improvements](#part-12--project-limitations-and-future-improvements)
13. [PART 13 — Interview Preparation](#part-13--interview-preparation)

---

## PART 1 — Executive Project Overview

### Business Problem & Context
Consumer lending fintechs must balance portfolio growth against credit risk. Decision-makers across Risk, Product, and Analytics need a reliable analytical warehouse to answer:
- What is the overall lending portfolio volume, credit exposure, and observed historical default rate?
- How do default rates and ticket sizes vary across lending products (`COL` Consumer POS Loans, `CAL` Cash Loans, `REL` Revolving Credit), disbursement channels, and cross-sell offers?
- How do applicant demographics (age, income, employment tenure) and historical credit behavior (prior Home Credit applications, external Credit Bureau A & B debt/overdue, deposit & debit card activity) relate to observed outcomes?
- How has portfolio performance evolved over time (`2019-01-01` to `2020-10-05`)?

### Project Objectives & Deliverables
- **Completed & Verified:**
  - Progressive source selection & architecture design (`docs/architecture/01_data_architecture_and_source_selection.md`)
  - 4-layer DuckDB analytical warehouse (`raw` → `staging` → `core` → `mart`) in `database/home_credit.duckdb` (`2.5 GiB`)
  - SQL validation suites (`sql/05_validation/01_profile_train_base.sql`, `02_validate_relational_core.sql`, `03_validate_mart.sql`) and validation reports (`docs/architecture/02_relational_validation_report.md`, `03_mart_validation_report.md`)
  - Relational ERD & Star Schema diagrams (`docs/erd/01_relational_erd.*`, `03_mart_star_schema.*`) and Data Dictionaries (`docs/data_dictionary/01_core_data_dictionary.md`, `02_mart_data_dictionary.md`)
  - 6 Power BI star-schema CSV exports in `exports/powerbi/` + `exports/data_marts.zip` (`88 MB`) + Windows import guide & 5-page dashboard specification
- **Planned / Pending:**
  - Power BI Desktop `.pbix` build on Windows (DAX measures, 5-page interactive report)
  - Optional Machine Learning stability pipeline (out-of-time validation, calibration, SHAP) — strictly deferred until BI is complete

### End-to-End Architecture

```mermaid
flowchart LR
    K["Kaggle Parquet Sources<br/>15 selected files · 859.7 MB<br/>(data/raw/*.parquet)"]
    R["DuckDB RAW Schema<br/>15 Zero-Copy Views<br/>Exact source schema"]
    S["DuckDB STAGING Schema<br/>10 Zero-Copy Views<br/>Partition union · Date cast · Sentinel NULLs"]
    C["DuckDB CORE Schema<br/>10 Materialized Tables<br/>Enforced PK/FK · Verified grain"]
    M["DuckDB MART Schema<br/>6 Star Tables + 5 Audit Views<br/>Pre-aggregated case_id rollups"]
    E["CSV Exports<br/>6 Star Schema CSVs<br/>(exports/powerbi/)"]
    P["Power BI Desktop<br/>(Planned Windows Milestone)<br/>5-Page Executive & Risk Report"]

    K --> R --> S --> C --> M --> E --> P
```

**Why separate layers?**
1. **RAW** preserves immutable source provenance with zero storage duplication.
2. **STAGING** isolates technical cleaning (partition consolidation, `TRY_CAST` date parsing, masked sentinel `'a55475b1'` → `NULL`) without altering source grain.
3. **CORE** establishes a normalized, referentially intact relational model (`PRIMARY KEY` and `FOREIGN KEY` constraints) as the single source of truth.
4. **MART** pre-aggregates `1:0..N` child entities independently to `case_id` grain and structures conformed dimensions for fast, fan-out-free Power BI consumption.

---

## PART 2 — Input Data and Dataset Understanding

### Dataset Origin & Progressive Acquisition
- **Source:** Kaggle *Home Credit – Credit Risk Model Stability* (`parquet_files/train/*.parquet` + `feature_definitions.csv`).
- **Resource-Constrained Selection:** Out of 138 competition files (including >20 GB CSVs, unlabeled `test_*` files, and heavy Depth-2 tables), **15 train Parquet files (10 logical entities, `859.7 MB`)** were downloaded into `data/raw/`. Depth-2 tables (`credit_bureau_a_2_*`, `applprev_2`, `person_2`, `credit_bureau_b_2`) and `tax_registry_*_1` were excluded to preserve macOS disk space and 16 GB RAM stability.
- **Note on Installment History:** Unlike the 2018 Home Credit Default Risk competition, this 2024 dataset has **no separate installment file**; installment counts and late-payment percentages are pre-aggregated inside `train_static_0`.

### Verified Data Inventory (10 Logical Entities)

| Dataset | Source File(s) | Grain (1 row =) | Primary Key | Important Columns | Row Count | Purpose |
|---|---|---|---|---|---:|---|
| `train_base` | `train_base.parquet` | 1 credit application | `case_id` | `date_decision`, `MONTH`, `WEEK_NUM`, `target` | 1,526,659 | Root spine & observed binary outcome |
| `train_static_0` | `train_static_0_0..1.parquet` | 1 credit application | `case_id` | `credamount_770A`, `annuity_780A`, `eir_270L`, `credtype_322L`, `maxdpdtolerance_374P`, `numinstls_657L` | 1,526,659 | Internal product, pricing, debt & DPD/installment summaries |
| `train_static_cb_0` | `train_static_cb_0.parquet` | 1 CB-matched application | `case_id` | `days30_165L`..`days360_512L`, `contractssum_5085716L`, `pmtssum_45A`, `riskassesment_302T` | 1,500,476 | External credit bureau queries, contract sums & tax deductions |
| `train_person_1` | `train_person_1.parquet` | 1 person/role per app | `(case_id, num_group1)` | `birth_259D`, `sex_738L`, `incometype_1044T`, `mainoccupationinc_384A`, `empl_employedtotal_800L` | 2,973,991 | Primary applicant (`ng1=0`) demographics & contacts (`ng1>0`) |
| `train_applprev_1` | `train_applprev_1_0..1.parquet` | 1 prior HC application | `(case_id, num_group1)` | `status_219L`, `credamount_590A`, `creationdate_885D`, `approvaldate_319D`, `maxdpdtolerance_577P` | 6,525,979 | Prior internal Home Credit application history |
| `train_credit_bureau_a_1` | `train_credit_bureau_a_1_0..3.parquet` | 1 CB-A indexed slot | `(case_id, num_group1)` | `contractst_545M`/`964M`, `debtoutstand_525A`, `debtoverdue_47A`, `totaloutstanddebtvalue_39A`, `dpdmax_139P` | 15,940,537 | External Credit Bureau A active/closed contract slots |
| `train_credit_bureau_b_1` | `train_credit_bureau_b_1.parquet` | 1 CB-B contract | `(case_id, num_group1)` | `contractst_516M`, `amount_1115A`, `debtvalue_227A`, `debtpastduevalue_732A`, `dpdmax_851P` | 85,791 | Secondary external Credit Bureau B contracts |
| `train_deposit_1` | `train_deposit_1.parquet` | 1 deposit account | `(case_id, num_group1)` | `amount_416A`, `openingdate_313D`, `contractenddate_991D` | 145,086 | Client deposit balances & tenure |
| `train_debitcard_1` | `train_debitcard_1.parquet` | 1 debit card | `(case_id, num_group1)` | `openingdate_857D`, `last180dayaveragebalance_704A`, `last180dayturnover_1134A`, `last30dayturnover_651A` | 157,302 | Debit card balances & transaction turnover |
| `train_other_1` | `train_other_1.parquet` | 1 other-product summary | `(case_id, num_group1)` | `amtdepositbalance_4809441A`, `amtdebitincoming_4809443A`, `amtdebitoutgoing_4809440A` | 51,109 | Supplementary deposit & debit cashflow summary |

### Critical Domain Distinctions
- **`case_id` is an Application ID, NOT a Customer ID:** No persistent `customer_id` exists in the competition dataset. Multiple `case_id` rows cannot be grouped into a unique customer entity, and historical rows in `applprev_1` or `credit_bureau_a_1` belong to a specific `case_id` snapshot.
- **`target` Variable:** Binary observed historical outcome (`1` = observed default, `47,994` rows / `3.1437%`; `0` = non-default, `1,478,665` rows / `96.8563%`). It is **never** a predicted Probability of Default (PD).

---

## PART 3 — Technical Stack and Engineering Environment

| Technology | Version / Spec | Role in Project | Why Selected | Limitations / Trade-offs |
|---|---|---|---|---|
| **DuckDB** | `2.0.1` | Local analytical RDBMS (`raw`, `staging`, `core`, `mart`) | Vectorized columnar execution, native `read_parquet()`, zero server overhead, handles 15.9M-row joins/PKs in seconds on 16 GB RAM | Single-writer file lock (`flock`); IDE extension lock blocks concurrent Python writes |
| **SQL** | DuckDB SQL | All ETL, schema DDL, validation, and CSV export | Declarative, reproducible, idempotent pipelines without Python DataFrame memory bloat | Requires explicit `TRY_CAST` and `NULLIF` discipline for messy raw strings |
| **Parquet** | Snappy/Zstd columnar | Raw source storage (`data/raw/*.parquet`, `859.7 MB`) | ~10x–20x smaller than raw CSVs; predicate/projection pushdown directly from `raw` views | Immutable binary format; not directly readable without DuckDB/Arrow |
| **Python** | `3.11` (`.venv`) | Orchestration, raw profiling, SVG ERD generation, Kaggle CLI | Clean automation (`profile_raw_sources.py`, `generate_erd_svg.py`) and DuckDB script execution | Avoided Pandas/PyArrow heavy in-memory transforms to stay within 16 GB RAM |
| **CSV** | UTF-8 | Power BI Desktop handoff (`exports/powerbi/`) | Universal cross-OS import from macOS DuckDB to Windows Power BI VM | Large uncompressed footprint (`fact_application.csv` = `461 MB` vs Parquet) |
| **Power BI** | Windows VM *(Planned)* | 5-page executive & risk dashboard | Industry-standard star-schema BI tool | Not yet built; requires manual CSV import and DAX milestone on Windows |
| **Git / GitHub** | `.gitignore` enforced | Version control for SQL, Python, and Markdown docs | Tracks code & documentation cleanly while excluding `data/`, `.duckdb`, and `.venv` | Must strictly guard against committing large CSV/Parquet files |

---

## PART 4 — End-to-End ETL and Data Processing Milestones

### Milestone 1 — Data Architecture, Source Selection & Profiling
1. **Objective:** Inventory all 138 Kaggle files, select high-ROI Depth-0/1 Parquet sources within strict macOS disk limits (`7.4 GiB` initial free), and design the relational ERD before building tables.
2. **Input:** Kaggle CLI inventory + `feature_definitions.csv` (`465` variables) + 15 downloaded Parquet files (`data/raw/`).
3. **Processing:** Executed `python/profiling/profile_raw_sources.py` to verify partition schema consistency, row counts, distinct `case_id`s, `(case_id, num_group1)` uniqueness, and `a55475b1` sentinel prevalence.
4. **Output:** `docs/architecture/01_data_architecture_and_source_selection.md`, `docs/erd/01_relational_erd.md`/`.mmd`/`.svg`, `docs/erd/02_relationship_and_cardinality_matrix.md`.
5. **SQL / Profiling Logic:**
   - Verified `schema_match=True` across multi-part files (`static_0_0..1`, `applprev_1_0..1`, `credit_bureau_a_1_0..3`).
   - Verified `0` orphan `case_id`s and `0` duplicate keys across all 10 entities.
6. **WHY:** Profiling before DDL prevented misinterpreting `credit_bureau_a_1` parallel active/closed slots (`1.83M` rows with both statuses populated) and avoided downloading `317 MB` of Depth-2 `credit_bureau_a_2_*` files.
7. **Validation:** Saved full column completeness and cardinality logs in `logs/raw_profile_report.txt` and `logs/column_completeness.txt`.
8. **Interview Talking Points:** Explain progressive data acquisition, grain discovery (`(case_id, num_group1)`), and why checking partition schema parity before `UNION ALL` prevents silent column misalignment.

### Milestone 2 — Relational Database (`RAW`, `STAGING`, `CORE`)
1. **Objective:** Implement a reproducible, referentially intact 3-layer relational database in `database/home_credit.duckdb`.
2. **Input:** 15 Parquet files in `data/raw/`.
3. **Processing:**
   - **RAW (`sql/01_raw/02_register_all_raw_views.sql`):** Registered 15 zero-copy `VIEW`s over `read_parquet(...)`.
   - **STAGING (`sql/02_staging/01..10_*.sql`):** Created 10 zero-copy `VIEW`s consolidating partitions via `UNION ALL` (adding `source_partition`), normalizing column names to lowercase, casting `*D` dates via `TRY_CAST(... AS DATE)`, and converting `'a55475b1'` and empty strings to `NULL` via `NULLIF(NULLIF(TRIM(col), ''), 'a55475b1')`.
   - **CORE (`sql/03_core/00_drop_core_tables.sql`, `01..10_core_*.sql`):** Materialized 10 `BASE TABLE`s with enforced `PRIMARY KEY` and `FOREIGN KEY (case_id) REFERENCES core.application(case_id)` constraints.
4. **Output:** 15 `raw` views, 10 `staging` views, 10 `core` tables (`home_credit.duckdb` = `2.3 GiB` after Milestone 2).
5. **SQL Implementation (Example from `sql/03_core/04_core_person.sql`):**
   ```sql
   INSERT INTO core.person
   SELECT
       case_id, num_group1, (num_group1 = 0) AS is_primary_applicant, ...
       COALESCE(sex_738l, gender_992l),
       COALESCE(housingtype_772l, housetype_905l), ...
   FROM staging.stg_person_1;
   ```
   - `COALESCE(housingtype_772l, housetype_905l)` unified two non-overlapping housing columns (`0` rows had both populated) into one clean attribute.
6. **WHY:** Keeping `raw` and `staging` as views eliminated duplicate storage on a constrained disk, while materializing curated `core` tables with physical PK/FK constraints enforced relational integrity inside DuckDB.
7. **Validation:** `sql/05_validation/02_validate_relational_core.sql` verified 100% `raw = staging = core` row reconciliation, `0` duplicate PKs, `0` orphan FKs, and `0` join fan-out (`1,526,659` rows). Results documented in `docs/architecture/02_relational_validation_report.md`.
8. **Interview Talking Points:** Explain view-based staging vs. materialized core, dependency-ordered drops (`00_drop_core_tables.sql`) for FK-constrained tables, and why sentinel values (`a55475b1`) must be converted to SQL `NULL` before analytics.

### Milestone 3 — Dimensional Modeling (`MART`) & Power BI CSV Handoff
1. **Objective:** Build a Power BI-ready star schema (`mart`) with zero join fan-out, validate all aggregations against `core`, and export CSVs for Windows Power BI Desktop.
2. **Input:** The 10 validated `core` tables.
3. **Processing:** Executed `sql/04_mart/01_dim_date.sql` through `07_historical_fact_views.sql` in dependency order (`~9.5s` total):
   - 4 conformed dimensions (`dim_date`, `dim_credit_product`, `dim_applicant_segment`, `dim_risk_profile`) with deterministic `ROW_NUMBER() OVER (ORDER BY ...)` surrogate keys and `-1` Unknown members.
   - `mart.fact_application` (`1,526,659` rows, `64` columns) joining `core.application`, `core.application_static`, `core.application_cb_summary`, primary `core.person`, and 6 independent `GROUP BY case_id` child CTEs.
   - `mart.fact_monthly_portfolio_snapshot` (`315` rows at `(decision_month, product_key)` grain).
   - 5 zero-copy historical audit `VIEW`s (`fact_previous_application`, `fact_credit_bureau_a`, `fact_credit_bureau_b`, `fact_deposit_account`, `fact_debit_card`).
4. **Output:** 6 `BASE TABLE`s + 5 `VIEW`s in `mart` (`home_credit.duckdb` = `2.5 GiB`); 6 CSVs in `exports/powerbi/` + `exports/data_marts.zip` (`88 MB`).
5. **SQL Implementation (Example from `sql/04_mart/05_fact_application.sql`):**
   ```sql
   cba_agg AS (
       SELECT
           case_id,
           COUNT(*)::INTEGER AS cba_slot_cnt,
           GREATEST(COALESCE(MAX(active_contracts_count), 0),
                    COUNT(*) FILTER (WHERE active_contract_status IS NOT NULL))::INTEGER AS cba_active_contracts_cnt,
           MAX(existing_debt_outstanding) AS cba_existing_debt_outstanding,
           MAX(existing_debt_overdue) AS cba_existing_debt_overdue,
           SUM(total_active_outstand_debt) AS cba_slot_active_outstand_sum,
           SUM(total_active_overdue_debt) AS cba_slot_active_overdue_sum
       FROM core.credit_bureau_a_record
       GROUP BY case_id
   )
   ```
   - Aggregates `15.94M` CB-A rows to `1,386,273` `case_id` rows before joining 1:1 to `fact_application`, using `MAX` for applicant-level totals and `SUM` for per-slot totals.
6. **WHY:** Independent CTE pre-aggregation eliminates `1:N` Cartesian fan-out across 6 child tables; keeping historical detail tables as `VIEW`s avoids duplicating 22.8M rows on disk and keeps Power BI Import clean.
7. **Validation:** `sql/05_validation/03_validate_mart.sql` passed all checks (`0` unmatched/unknown FKs, `0` fan-out, exact `core`-to-`mart` reconciliation). Documented in `docs/architecture/03_mart_validation_report.md`.
8. **Interview Talking Points:** Star schema design, surrogate keys vs. natural keys, `NULL`-safe dimension joins, independent child CTE aggregation, and separating historical audit views from BI import tables.

---

## PART 5 — Data Quality and Data Anomaly Investigation

| Anomaly / Issue | How Identified | Root Cause / Domain Meaning | Handling in Pipeline | Consequence if Mishandled |
|---|---|---|---|---|
| **Repeated Applicant-Level CB-A Totals** | Row-level inspection of `credit_bureau_a_1` (`case_id` `1401457`, `1409155`) | `debtoutstand_525A` & `debtoverdue_47A` store applicant-level totals on slot `0`, while `totaloutstanddebtvalue_39A` & `totaldebtoverduevalue_178A` store per-slot amounts | Used `MAX()` for `cba_existing_debt_*` and `SUM()` for `cba_slot_active_*` in `05_fact_application.sql` | Using `SUM(debtoutstand_525A)` if repeated or misinterpreting slot fields inflates customer debt exposure |
| **10 Negative Deposit Balances** | `sql/05_validation/02_validate_relational_core.sql` (`deposit_amount < 0`) | 10 open accounts (`-40,000` to `-3,000`, all `target = 0`) representing overdrawn/reversal entries | Preserved in `core.deposit_account`; exposed `has_negative_deposit_flag`, `deposit_net_balance`, and `deposit_positive_balance = GREATEST(..., 0)` | Silently deleting or clamping hides negative balances and distorts liquidity totals |
| **26,183 Apps Without CB Summary** | `LEFT JOIN` coverage check (`1,526,659 - 1,500,476`) | All `26,183` lack `static_cb_0`, `cb_a`, and `cb_b` (`95.06%` concentrated in Jan–Feb 2019; `2.9752%` default rate) | Preserved via `LEFT JOIN`; flagged via `has_cb_summary_flag` and `cb_coverage_segment` | `INNER JOIN` would silently drop 26k applications and skew Jan–Feb 2019 KPIs |
| **±14-Day Competition Date Jitter** | `DATE_DIFF('day', date_decision, lastapplicationdate_877D)` & `refreshdate_3813885D` | Home Credit shifted dates by up to ±14 days for anonymization (max positive delta = `14` days) | Preserved as-is; documented in `dim_risk_profile` and validation reports | Mistakenly treating 1–14 day deltas as future target leakage or dropping valid history |
| **Partial Month `202010`** | Date range check (`2019-01-01` to `2020-10-05`) | October 2020 contains only 5 days of applications | Added `is_partial_month_flag` in `dim_date` and `fact_monthly_portfolio_snapshot` | Misreading Oct 2020's 5-day volume drop as a business collapse |
| **Previous App `status_219L` Codes** | Cross-tabbing `status_219L` vs. `approvaldate_319D`, `dateactivated_425D`, `rejectreason_755M` | `'K'` (`2.66M` rows) is 100% approved & closed, `'A'` (`716k`) is approved & active, `'D'` (`2.67M`) & `'T'` (`442k`) are denied/cancelled/terminated | Mapped `prev_approved_cnt` to `('A','K','N','Q','S','L','H')` and `prev_denied_cancelled_cnt` to `('D','T')` | Assuming `'A'` = all approved misses `2.66M` closed approved contracts (`'K'`) |
| **Masked Missing Sentinel `'a55475b1'`** | Distinct value profiling on `*M` columns | Home Credit's masked placeholder for missing categorical attributes | Converted to `NULL` in `staging` via `NULLIF(NULLIF(TRIM(col), ''), 'a55475b1')` | Treating `'a55475b1'` as a real category inflates cardinality and breaks NULL rates |

---

## PART 6 — Relational Modeling and Core Data Model

### Schema Responsibilities
- **`raw` (15 views):** Immutable `read_parquet` views over `data/raw/*.parquet`.
- **`staging` (10 views):** Partition consolidation (`UNION ALL`), date casting, sentinel `NULL` cleanup, lowercase column naming.
- **`core` (10 materialized tables):** Conformed relational entities with enforced `PRIMARY KEY` and `FOREIGN KEY (case_id)` constraints.

### Implemented CORE ERD

```mermaid
erDiagram
    CORE_APPLICATION ||--|| CORE_APPLICATION_STATIC : "1:1"
    CORE_APPLICATION ||--o| CORE_APPLICATION_CB_SUMMARY : "1:0..1 (98.28%)"
    CORE_APPLICATION ||--|{ CORE_PERSON : "1:1..N (ng1=0 primary)"
    CORE_APPLICATION ||--o{ CORE_PREVIOUS_APPLICATION : "1:0..N (80.01%)"
    CORE_APPLICATION ||--o{ CORE_CREDIT_BUREAU_A_RECORD : "1:0..N (90.80%)"
    CORE_APPLICATION ||--o{ CORE_CREDIT_BUREAU_B_RECORD : "1:0..N (2.39%)"
    CORE_APPLICATION ||--o{ CORE_DEPOSIT_ACCOUNT : "1:0..N (6.89%)"
    CORE_APPLICATION ||--o{ CORE_DEBIT_CARD : "1:0..N (7.32%)"
    CORE_APPLICATION ||--o| CORE_OTHER_PRODUCT : "1:0..1 (3.35%)"
```

| Entity | Grain | Primary Key | Foreign Keys | Purpose |
|---|---|---|---|---|
| `core.application` | 1 row per application | `case_id` | — | Core decision date, time keys, and `target` |
| `core.application_static` | 1 row per application (1:1) | `case_id` | `core.application(case_id)` | Internal product, pricing, debt, DPD & installment summaries |
| `core.application_cb_summary` | 1 row per CB-matched app (1:0..1) | `case_id` | `core.application(case_id)` | External CB queries, contract sums & tax deductions |
| `core.person` | 1 row per person/role per app | `(case_id, num_group1)` | `core.application(case_id)` | Primary applicant (`num_group1=0`) & contacts (`>0`) |
| `core.previous_application` | 1 row per prior HC app | `(case_id, num_group1)` | `core.application(case_id)` | Historical internal Home Credit applications |
| `core.credit_bureau_a_record` | 1 row per CB-A slot | `(case_id, num_group1)` | `core.application(case_id)` | Parallel active & closed external CB-A contract slots |
| `core.credit_bureau_b_record` | 1 row per CB-B contract | `(case_id, num_group1)` | `core.application(case_id)` | Secondary external CB-B contract records |
| `core.deposit_account` | 1 row per deposit account | `(case_id, num_group1)` | `core.application(case_id)` | Deposit balances and open/end dates |
| `core.debit_card` | 1 row per debit card | `(case_id, num_group1)` | `core.application(case_id)` | Debit card balances and 30d/180d turnover |
| `core.other_product` | 1 row per other-product summary | `(case_id, num_group1)` | `core.application(case_id)` | Incoming/outgoing debit and deposit flows |

---

## PART 7 — Data Mart and Star Schema Design

### Star Schema Objects (`mart` Schema)

| Object | Type | Grain | PK | Rows | Purpose |
|---|---|---|---|---:|---|
| `mart.dim_date` | `BASE TABLE` | 1 row per calendar day | `date_key` | 644 | Continuous calendar (`2019-01-01`..`2020-10-05`), `week_num` (0–91), `is_partial_month_flag` |
| `mart.dim_credit_product` | `BASE TABLE` | 1 row per coalesced product/channel + `-1` | `product_key` | 29 | Product type, disbursement, init tx, cross-sell, debit-card flag, `product_category` |
| `mart.dim_applicant_segment` | `BASE TABLE` | 1 row per primary-applicant segment + `-1` | `applicant_segment_key` | 4,699 | `sex`, `age_band` (20–76), `income_band` (quantile-aligned), `income_type`, `employment_length_band`, `family_state` + sort keys |
| `mart.dim_risk_profile` | `BASE TABLE` | 1 row per historical risk profile + `-1` | `risk_profile_key` | 103 | `cb_summary_status`, `hc_dpd_tier`, `last_prev_app_status_label`, `recent_reject_flag` + sort keys |
| `mart.fact_application` | `BASE TABLE` | 1 row per `case_id` | `case_id` | 1,526,659 | Core star fact: FKs, `target`, loan/debt/income measures, and 6 pre-aggregated `case_id` child rollups |
| `mart.fact_monthly_portfolio_snapshot` | `BASE TABLE` | `(decision_month, product_key)` | `(decision_month, product_key)` | 315 | Pre-aggregated monthly portfolio KPIs by product |
| 5 Historical Audit Views | `VIEW` | `(case_id, num_group1)` | `(case_id, num_group1)` | 85k–15.9M | Zero-copy SQL audit/drill-through views (`fact_previous_application`, `fact_credit_bureau_a`, `fact_credit_bureau_b`, `fact_deposit_account`, `fact_debit_card`) |

### Preventing Join Fan-Out (Example)
Suppose `case_id = 1001` has `credit_amount = 50,000`, `3` rows in `core.person`, and `5` rows in `core.previous_application`:
- **Wrong (Direct Join):** `application JOIN person JOIN previous_application` produces `3 × 5 = 15` rows for `case_id = 1001`. `SUM(credit_amount)` becomes `750,000` (15× inflated!).
- **Implemented Solution:** `05_fact_application.sql` filters `core.person` to `is_primary_applicant = TRUE` (`1:1`) and aggregates each `1:0..N` child table (`prev_agg`, `cba_agg`, `cbb_agg`, `dep_agg`, `deb_agg`, `oth_agg`) in an isolated `GROUP BY case_id` CTE before `LEFT JOIN`ing to `base_enriched`. Result: strictly `1,526,659` rows (`fanout_delta = 0`).
- **Power BI Rule:** Historical audit views are **excluded** from the Power BI star import so Power BI never introduces `1:N` fact-to-fact fan-out or exhausts VM RAM.

---

## PART 8 — SQL Knowledge Extracted from the Project

### 1. Zero-Copy External Parquet Views (`sql/01_raw/02_register_all_raw_views.sql`)
```sql
CREATE SCHEMA IF NOT EXISTS raw;
CREATE OR REPLACE VIEW raw.train_base AS
SELECT * FROM read_parquet('.../data/raw/train_base.parquet');
```
- **Why used:** Registers Parquet files as SQL views with zero disk duplication; `CREATE OR REPLACE` makes the script idempotent.

### 2. Partition Consolidation, Date Casting & Sentinel Normalization (`sql/02_staging/02_stg_static_0.sql`)
```sql
SELECT
    CAST(case_id AS BIGINT) AS case_id,
    TRY_CAST(lastapplicationdate_877D AS DATE) AS lastapplicationdate_877d,
    NULLIF(NULLIF(TRIM(lastrejectreason_759M), ''), 'a55475b1') AS lastrejectreason_759m,
    '0' AS source_partition
FROM raw.train_static_0_0
UNION ALL
SELECT ..., '1' AS source_partition
FROM raw.train_static_0_1;
```
- **Syntax explained:** `TRY_CAST` returns `NULL` instead of crashing on malformed dates; nested `NULLIF` converts blanks and Home Credit's `'a55475b1'` missing code to SQL `NULL`; `UNION ALL` avoids `UNION`'s expensive deduplication sort since partitions have disjoint `case_id`s.

### 3. Deterministic Surrogate Keys via Window Functions (`sql/04_mart/02_dim_credit_product.sql`)
```sql
INSERT INTO mart.dim_credit_product
WITH distinct_products AS (
    SELECT DISTINCT
        COALESCE(credit_type, 'Unknown') AS credit_type, ...
    FROM core.application_static
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY credit_type, disbursement_type, init_transaction_code,
                 application_process_type, is_cross_sell_flag, is_debit_card_flag
    )::INTEGER AS product_key,
    ...
FROM distinct_products;
```
- **Why used:** Ordering by all natural-key columns guarantees identical `product_key` assignments across rebuilds.

### 4. Conditional Aggregation & Safe Division (`sql/04_mart/05_fact_application.sql`)
```sql
COUNT(*) FILTER (WHERE status_code IN ('A', 'K', 'N', 'Q', 'S', 'L', 'H'))::INTEGER AS prev_approved_cnt,
CASE
    WHEN p.main_occupation_income > 0 AND s.monthly_annuity IS NOT NULL
    THEN s.monthly_annuity / p.main_occupation_income
    ELSE NULL
END AS annuity_to_income_ratio
```
- **Why used:** DuckDB's `FILTER (WHERE ...)` is cleaner than `SUM(CASE WHEN ... THEN 1 ELSE 0 END)`; guarding `> 0` prevents division-by-zero on the `9` zero-income records.

### 5. Date Series Generation & Temporal Math (`sql/04_mart/01_dim_date.sql`)
```sql
FROM GENERATE_SERIES(DATE '2019-01-01', DATE '2020-10-05', INTERVAL 1 DAY) AS t(gs)
...
FLOOR(DATE_DIFF('day', DATE '2019-01-01', d) / 7.0)::INTEGER AS week_num
```
- **Why used:** Generates a gapless 644-day calendar dimension and reproduces the competition's `WEEK_NUM` (`0–91`) with `0` mismatches.

### 6. Reconciliation & Fan-Out Validation (`sql/05_validation/03_validate_mart.sql`)
```sql
SELECT
    (SELECT COUNT(*) FROM mart.fact_application) AS fact_rows,
    COUNT(*) AS star_joined_rows,
    COUNT(*) - (SELECT COUNT(*) FROM mart.fact_application) AS fanout_delta
FROM mart.fact_application f
JOIN mart.dim_date d ON f.date_key = d.date_key
JOIN mart.dim_credit_product p ON f.product_key = p.product_key
JOIN mart.dim_applicant_segment a ON f.applicant_segment_key = a.applicant_segment_key
JOIN mart.dim_risk_profile r ON f.risk_profile_key = r.risk_profile_key;
```
- **Expected output:** `fact_rows = 1,526,659`, `star_joined_rows = 1,526,659`, `fanout_delta = 0`.

### 7. CSV Export (`COPY ... TO`)
```sql
COPY mart.dim_date TO 'exports/powerbi/dim_date.csv' (HEADER, DELIMITER ',', NULL '');
```
- **Note on Destructive SQL:** `sql/03_core/00_drop_core_tables.sql` and `sql/04_mart/00_drop_mart_objects.sql` use `DROP TABLE IF EXISTS` / `DROP VIEW IF EXISTS` in reverse FK-dependency order. They are scoped strictly to `core` or `mart` and never drop `raw` or `staging`.

### Additional Concepts for Further Study (Not Used in Repository)
- `RANK()`, `DENSE_RANK()`, `LAG()`, `LEAD()` for cohort/time-series delta analysis; `QUALIFY` for filtering window results; `ROLLUP` / `CUBE` for multi-level subtotals.

---

## PART 9 — Data Export and Power BI Preparation

### Actual CSV Export Inventory (`exports/powerbi/`)

| File | Source MART Table | Verified CSV Data Rows | File Size | Status |
|---|---|---:|---:|---|
| `dim_date.csv` | `mart.dim_date` | `644` | `64K` | Exported & verified |
| `dim_credit_product.csv` | `mart.dim_credit_product` | `29` | `1.7K` | Exported & verified |
| `dim_applicant_segment.csv` | `mart.dim_applicant_segment` | `4,699` | `342K` | Exported & verified |
| `dim_risk_profile.csv` | `mart.dim_risk_profile` | `103` | `7.9K` | Exported & verified |
| `fact_monthly_portfolio_snapshot.csv` | `mart.fact_monthly_portfolio_snapshot` | `315` | `29K` | Exported & verified |
| `fact_application.csv` | `mart.fact_application` | `1,526,659` (`1,526,660` lines w/ header) | `461M` | Exported (`4712b86`) |
| `exports/data_marts.zip` | Compressed bundle | — | `88M` | Archived (`3b13854`) |

> **Repository Observation:** `exports/powerbi/export_manifest.md` (timestamp `2026-12-08 08:51:09 UTC`) still contains the earlier warning that `fact_application.csv` was deferred due to the 2.5 GiB safeguard; however, commit `4712b86` subsequently added `fact_application.csv` (`461M`, `1,526,659` rows) and `3b13854` added `exports/data_marts.zip` (`88M`). Remaining disk space is `2.3 GiB`.

### Planned Power BI Model & 5-Page Dashboard (`docs/dashboard/01_powerbi_specification.md`)
- **Relationships:** All 4 dimensions (`dim_date`, `dim_credit_product`, `dim_applicant_segment`, `dim_risk_profile`) filter `fact_application` via `1:*` single-direction relationships; `dim_credit_product` filters `fact_monthly_portfolio_snapshot` via `1:*`. Never join `fact_application` directly to `fact_monthly_portfolio_snapshot`. If `fact_monthly_portfolio_snapshot` needs calendar slicing alongside `fact_application`, introduce a conformed `dim_month` bridge/dimension rather than joining `dim_date` (`DATE`) to `decision_month` (`INTEGER`) many-to-many.
- **Planned Pages (Not Yet Built in Power BI):**
  1. **Portfolio Overview** — Volume, observed historical default rate, credit exposure, product mix.
  2. **Credit Product Analysis** — Product categories, cross-sell vs. non-cross-sell, ticket size vs. default rate.
  3. **Applicant Segmentation** — Age bands (`20-25`: `5.582%` → `56-76`: `1.924%`), income bands, employment tenure.
  4. **Credit Risk Profile Analysis** — Historical DPD tiers, prior application status, external CB coverage (`26,183` unmatched).
  5. **Portfolio Trends & Credit Exposure** — Monthly trends (flagging partial `202010`), CB-A debt/overdue, deposit & debit liquidity.
- **Observed Historical Default Rate vs. Predicted PD:** Observed historical default rate (`SUM(target) / COUNT(*)`) measures **past realized outcomes** in historical cohorts; Predicted PD is a forward-looking model probability output. Never conflate the two.

---

## PART 10 — Business Metrics and Analytical Interpretation

| Metric | Formula | Grain / Required Columns | Status | Interpretation & Limitations |
|---|---|---|---|---|
| **Application Count** | `COUNT(*)` | Application (`case_id`) | Implemented (`1,526,659`) | Counts loan applications, not unique customers |
| **Observed Default Count** | `SUM(target)` | Application (`target`) | Implemented (`47,994`) | Historical realized defaults only |
| **Observed Historical Default Rate (%)** | `SUM(target) * 100.0 / COUNT(*)` | Portfolio / Segment (`target`) | Implemented (`3.1437%`) | Never average pre-computed rates; descriptive, non-causal |
| **Observed Repayment Rate (%)** | `100.0 - Observed Historical Default Rate (%)` | Portfolio / Segment | Implemented (`96.8563%`) | Complement of observed default rate |
| **Total Credit Amount** | `SUM(credit_amount)` | Application (`credit_amount`) | Implemented (`76,134,728,341.74`) | Sum of requested/approved credit amounts |
| **Average Credit Amount** | `AVG(credit_amount)` | Application (`credit_amount`) | Implemented (`49,870.16`) | Sensitive to product mix (`COL` vs `CAL`) |
| **Annuity-to-Income Ratio** | `monthly_annuity / NULLIF(primary_income_amount, 0)` | Application | Implemented in `fact_application` | Proxy for repayment burden; income capped at `200,000` |
| **CB-A Existing Debt / Overdue** | `MAX(existing_debt_outstanding)` / `MAX(existing_debt_overdue)` per `case_id` | Application (`cba_existing_debt_*`) | Implemented in `fact_application` | External bureau snapshot; `9.20%` of apps have no CB-A |
| **Deposit Net vs. Positive Balance** | `SUM(deposit_amount)` vs `SUM(GREATEST(deposit_amount, 0))` | Application | Implemented in `fact_application` | Only `6.89%` hold deposits; `10` negative-balance accounts preserved |

---

## PART 11 — Technical Decisions and Trade-offs

| Decision | Reason | Alternative | Why Not Selected | Trade-off |
|---|---|---|---|---|
| **DuckDB 2.0.1 local DB** | Vectorized columnar speed on 15.9M rows, native Parquet, zero server setup | PostgreSQL / Cloud DW | Higher setup/RAM/storage overhead on 16 GB M1 Mac | Single-writer file lock blocks concurrent IDE + Python writes |
| **View-based `raw` & `staging`** | Zero disk duplication on a tight 7.4 GiB → 2.3 GiB free disk budget | Materialized staging tables | Would add ~1–2 GB duplicate storage | Slightly slower `core` build reads vs. materialized staging |
| **Materialized `core` w/ PK/FK** | Enforces referential integrity & fast repeated `mart` queries | Views-only `core` | Repeated 15.9M-row Parquet scans and no enforced PK/FK | `database/home_credit.duckdb` grows to `2.5 GiB` |
| **Independent CTE rollups in `fact_application`** | Prevents `1:N` Cartesian fan-out across 6 child entities | Direct multi-table joins | Causes row multiplication and inflated sums | Historical detail requires separate drill-through views |
| **Historical tables as `VIEW`s in `mart`** | Preserves `(case_id, num_group1)` auditability at 0 extra disk | Materialized `mart` history tables | Would duplicate 22.8M rows on disk | Excluded from Power BI CSV export |
| **Surrogate keys + `-1` Unknown** | Deterministic joins; prevents `NULL = NULL` dropped rows | Natural composite keys in Power BI | Multi-column composite joins are unsupported/slow in Power BI | Requires `COALESCE` consistency between dim and fact |
| **CSV export for Power BI** | Cross-platform Mac → Windows VM handoff without ODBC driver issues | Direct DuckDB ODBC in VM | Harder to configure across macOS/Windows VM boundary | Uncompressed `fact_application.csv` takes `461 MB` |

---

## PART 12 — Project Limitations and Future Improvements

- **Completed:** Source profiling, `raw` (15 views), `staging` (10 views), `core` (10 PK/FK tables), `mart` (6 star tables + 5 audit views), full SQL validation (`02_validate_relational_core.sql`, `03_validate_mart.sql`), ERDs, data dictionaries, 6 Power BI CSVs + `data_marts.zip`, and Power BI specifications.
- **Data Limitations:** No persistent `customer_id` (`case_id` = application only); `±14`-day competition date jitter; `26,183` apps without CB data (`95.06%` in Jan–Feb 2019); `202010` partial 5-day month; `main_occupation_income` capped at `200,000`; Depth-2 tables (`credit_bureau_a_2_*`, etc.) excluded.
- **Pending / Next Steps:**
  1. Update `exports/powerbi/export_manifest.md` to reflect the committed `fact_application.csv` (`461M`).
  2. Build the 5-page Power BI Desktop `.pbix` report on Windows, design DAX measures, and add a `dim_month` table if slicing `fact_monthly_portfolio_snapshot` by month alongside `fact_application`.
  3. *(Optional Phase)* Out-of-time ML stability model (LightGBM/XGBoost, PR-AUC, calibration, SHAP) — strictly separate from BI.

---

## PART 13 — Interview Preparation

### A. 3-Minute Project Explanation
> "I built an end-to-end **Credit Risk & Product Intelligence Platform** on **1.53 million** consumer loan applications from Home Credit using **DuckDB, SQL, Parquet, and Python**, designed to feed a 5-page **Power BI** star schema. Because the raw Kaggle dataset spans 138 files and includes nested `1:N` histories—like 6.5 million previous applications and 15.9 million credit bureau slots—my first focus was progressive source selection and grain verification under strict 16 GB RAM and disk constraints. I architected a 4-layer warehouse: zero-copy `raw` and `staging` views for type casting and sentinel cleanup, a 10-table `core` relational layer with enforced primary and foreign keys, and a `mart` star schema where each `1:N` child entity is aggregated independently to `case_id` grain before joining, eliminating fan-out. Every layer passed automated SQL reconciliation—matching all `1,526,659` applications and `47,994` observed defaults (`3.1437%` historical default rate)—and exported to Power BI-ready CSVs."

### B. 5-Minute Technical Walkthrough
Walk through in order: (1) **Business Problem & Progressive Acquisition** (`15` Parquet files, `859.7 MB`); (2) **RAW & STAGING** (zero-copy views, `UNION ALL` partition consolidation, `TRY_CAST` dates, `'a55475b1'` → `NULL`); (3) **CORE** (10 tables, `PRIMARY KEY`/`FOREIGN KEY`, `num_group1 = 0` primary applicant discovery); (4) **Anomaly Investigation** (CB-A `MAX` vs `SUM`, `10` negative deposits preserved, `26,183` Jan–Feb 2019 missing CB records, `±14`-day jitter, `status_219L` `'K'` = approved & closed); (5) **MART Star Schema** (`dim_date`, `dim_credit_product`, `dim_applicant_segment`, `dim_risk_profile`, `fact_application`, `fact_monthly_portfolio_snapshot`, plus 5 historical audit views); (6) **Validation & Power BI Handoff** (`0` fan-out, exact `core`-to-`mart` reconciliation, 6 CSVs).

### C. Technical Questions & Answers (30 Project-Grounded Q&As)

#### 1. Data Engineering & ETL
1. **Why did you use a 4-layer (`raw` → `staging` → `core` → `mart`) architecture?**  
   To isolate immutable source registration (`raw`), technical cleaning/partition unioning (`staging`), normalized relational integrity (`core`), and BI-optimized star modeling (`mart`) so bugs in business logic never corrupt raw provenance.
2. **Why keep `raw` and `staging` as views instead of tables?**  
   On a macOS laptop with ~7.4 GiB free disk, materializing 15.9M-row staging tables would duplicate gigabytes unnecessarily; DuckDB views execute `read_parquet` pushdowns with zero extra storage.
3. **How did you handle multi-partition Parquet files like `train_credit_bureau_a_1_0..3`?**  
   I verified identical schemas across all partitions in `profile_raw_sources.py`, then consolidated them in `staging` using `UNION ALL` with a `source_partition` lineage column.
4. **How are your SQL scripts made idempotent?**  
   `raw` and `staging` use `CREATE OR REPLACE VIEW`; `core` and `mart` use dependency-ordered `DROP TABLE IF EXISTS` scripts (`00_drop_core_tables.sql`, `00_drop_mart_objects.sql`) before `CREATE TABLE` + `INSERT INTO`.
5. **How did you manage DuckDB's single-writer lock?**  
   Confirmed no IDE process held `database/home_credit.duckdb` via `lsof` before running Python/DuckDB writes, never killing IDE processes blindly.

#### 2. SQL
6. **How did you generate deterministic surrogate keys in SQL?**  
   Using `ROW_NUMBER() OVER (ORDER BY <all natural key columns>)` in `02_dim_credit_product.sql`, `03_dim_applicant_segment.sql`, and `04_dim_risk_profile.sql`.
7. **How did you prevent `NULL` join failures in dimension lookups?**  
   Coalesced all nullable natural keys to `'Unknown'` identically in both the dimension CTE and `fact_application`'s `base_enriched` CTE, plus `COALESCE(dp.product_key, -1)` fallback.
8. **Why use `TRY_CAST(col AS DATE)` instead of `CAST`?**  
   `TRY_CAST` safely returns `NULL` on unexpected strings instead of aborting a 15.9M-row pipeline.
9. **How does `FILTER (WHERE ...)` improve conditional aggregation?**  
   In `05_fact_application.sql`, `COUNT(*) FILTER (WHERE status_code = 'A')` is cleaner and more readable than `SUM(CASE WHEN ... THEN 1 ELSE 0 END)`.
10. **How did you guard ratio calculations like `annuity_to_income_ratio`?**  
    Wrapped in `CASE WHEN p.main_occupation_income > 0 AND s.monthly_annuity IS NOT NULL THEN s.monthly_annuity / p.main_occupation_income ELSE NULL END`, protecting against the `9` zero-income rows.

#### 3. Data Modeling
11. **What is the grain of `mart.fact_application`?**  
    Strictly one row per `case_id` (`1,526,659` rows).
12. **Why is `case_id` NOT a customer ID?**  
    Home Credit's Stability dataset provides no persistent `customer_id`; each `case_id` is a single loan application snapshot. Treating it as a customer key would miscount repeat borrowers.
13. **How did you prevent join fan-out when combining 6 `1:0..N` child tables?**  
    Aggregated each child table (`previous_application`, `credit_bureau_a_record`, `credit_bureau_b_record`, `deposit_account`, `debit_card`, `other_product`) independently by `case_id` in isolated CTEs before `LEFT JOIN`ing to `base_enriched`.
14. **What is the difference between a fact and a dimension in your `mart`?**  
    Facts (`fact_application`, `fact_monthly_portfolio_snapshot`) hold numeric measures and foreign keys; dimensions (`dim_date`, `dim_credit_product`, `dim_applicant_segment`, `dim_risk_profile`) hold descriptive attributes, bands, and sort keys.
15. **Why include `-1` Unknown members in dimensions?**  
    Ensures fact foreign keys are never `NULL` and prevents `INNER JOIN`s in Power BI or SQL from silently dropping applications if an unexpected attribute appears.
16. **Why separate `mart.fact_monthly_portfolio_snapshot` (`315` rows)?**  
    Pre-aggregates `(decision_month, product_key)` KPIs for instant executive trend visuals while reconciling `SUM(application_cnt) = 1,526,659` and `SUM(default_cnt) = 47,994`.

#### 4. Data Quality
17. **How did you validate primary keys across `core` and `mart`?**  
    Enforced `PRIMARY KEY` constraints in DuckDB DDL and verified `COUNT(*) - COUNT(DISTINCT pk) = 0` and `null_keys = 0` in `02_validate_relational_core.sql` and `03_validate_mart.sql`.
18. **Why must you NOT sum `existing_debt_outstanding` across Credit Bureau A slots?**  
    Profiling `case_id` `1401457` and `1409155` proved `debtoutstand_525A` is an applicant-level total on slot `0`, whereas `totaloutstanddebtvalue_39A` is per-slot. We use `MAX()` for applicant-level totals and `SUM()` for per-slot totals.
19. **How did you handle the `10` negative deposit records?**  
    Preserved them in `core.deposit_account` and `mart`, flagged them with `has_negative_deposit_flag`, and separated `deposit_net_balance` from `deposit_positive_balance = GREATEST(deposit_amount, 0)`.
20. **What did you discover about the `26,183` applications missing `static_cb_0`?**  
    All `26,183` also had `0` records in `credit_bureau_a` and `credit_bureau_b`, and `95.06%` occurred in Jan–Feb 2019 (`2.9752%` default rate). Using `LEFT JOIN` + `has_cb_summary_flag` preserved them transparently.
21. **How did you verify `applprev_1.status_219L` meanings?**  
    Cross-tabbed `status_219L` against `approvaldate_319D`, `dateactivated_425D`, and `rejectreason_755M`, proving `'K'` (`2.66M` rows) represents approved & closed contracts alongside `'A'` (`716k` active).

#### 5. DuckDB & Parquet
22. **Why use DuckDB instead of PostgreSQL for this project?**  
    DuckDB runs embedded in-process with vectorized columnar execution, reads Parquet directly without ETL loading, and built our 15.9M-row `core` table in `25.6s` on a Mac M1 without server admin.
23. **Why is Parquet superior to CSV for `data/raw/`?**  
    Parquet stores data in compressed columnar chunks (`859.7 MB` for all 15 train files vs. >20 GB CSVs), preserves types, and supports column pruning when reading via DuckDB.
24. **How did you optimize DuckDB memory on a 16 GB RAM Mac?**  
    Set `SET memory_limit='8GB';` and `SET preserve_insertion_order=false;` during heavy `core` and `mart` builds.

#### 6. Analytics & Business Intelligence
25. **Why never label `SUM(target) / COUNT(*)` as "Predicted PD"?**  
    `target` is a realized historical binary outcome (`47,994 / 1,526,659 = 3.1437%`), not a forward-looking probability from a calibrated credit scoring model.
26. **Why can't you average `observed_default_rate_pct` across rows of `fact_monthly_portfolio_snapshot`?**  
    Averaging pre-computed rates weights small segments equally with large ones; Power BI must always compute `SUM(default_cnt) / SUM(application_cnt)`.
27. **Why flag `202010` with `is_partial_month_flag`?**  
    Decision dates end on `2020-10-05` (only 5 days), so October 2020's volume drop is a calendar cutoff artifact, not a business downturn.
28. **Why exclude the 5 historical audit views from Power BI Import?**  
    Importing `15.9M` CB-A and `6.5M` previous-application rows into Power BI on a Windows VM would exhaust RAM and risk `1:N` fan-out.

#### 7. Engineering Decisions & Trade-offs
29. **Why exclude Depth-2 tables like `credit_bureau_a_2_*`?**  
    Downloading 11 Depth-2 files (`317 MB` compressed, tens of millions of monthly rows) would breach our `2.5 GiB` disk safety buffer for marginal BI gain over `credit_bureau_a_1`.
30. **Why build `fact_application` as one wide star fact instead of splitting a `1:1` `dim_application`?**  
    Splitting 1.53M rows into a `1:1` fact and `1:1` dimension adds Power BI relationship overhead without reducing grain; descriptive attributes were instead grouped into compact conformed dimensions (`29` to `4,699` rows).

### D. Scenario-Based Questions (10 Realistic Scenarios)

1. **A join unexpectedly increases row count from `1,526,659` to `4.2M`.**
   - *Investigation:* Run `SELECT case_id, COUNT(*) c FROM ... GROUP BY 1 HAVING c > 1` on each joined table.
   - *Root Cause:* Joining a `1:N` table (e.g., `core.person` without `is_primary_applicant = TRUE`) directly.
   - *Resolution:* Filter `core.person` to `num_group1 = 0` or aggregate child tables to `case_id` grain in an isolated CTE first.
2. **`fact_application` has duplicate `case_id`s.**
   - *Investigation:* `SELECT case_id, COUNT(*) FROM mart.fact_application GROUP BY 1 HAVING COUNT(*) > 1`.
   - *Root Cause:* Missing `GROUP BY case_id` in a child CTE or non-unique natural key in a dimension join.
   - *Resolution:* Enforce `PRIMARY KEY (case_id)` and deduplicate/verify dimension natural keys with `SELECT DISTINCT`.
3. **A dimension contains unexpected `-1` Unknown matches in `fact_application`.**
   - *Investigation:* `SELECT COUNT(*) FROM mart.fact_application WHERE product_key = -1` (or `applicant_segment_key = -1`).
   - *Root Cause:* Mismatched `COALESCE` logic between the dimension script and `05_fact_application.sql` (e.g., `NULL` vs `'Unknown'`).
   - *Resolution:* Align `COALESCE(..., 'Unknown')` expressions identically in both scripts.
4. **Monthly snapshot totals do not reconcile with `fact_application`.**
   - *Investigation:* Compare `SUM(application_cnt)` and `SUM(default_cnt)` per `decision_month` against `fact_application GROUP BY decision_month`.
   - *Root Cause:* `INNER JOIN` dropping `-1` Unknown `product_key`s or filtering out `202010`.
   - *Resolution:* Rebuild `fact_monthly_portfolio_snapshot` directly from `mart.fact_application` with no `WHERE` filters.
5. **`26,183` applications lack credit bureau records.**
   - *Investigation:* Check `date_decision` and `credit_type` distribution of missing `static_cb_0` rows.
   - *Root Cause:* Confirmed `95.06%` occur in Jan–Feb 2019 (early CB feed gap).
   - *Resolution:* Keep via `LEFT JOIN`, expose `has_cb_summary_flag` and `cb_coverage_segment`.
6. **`deposit_account.deposit_amount` has negative values (`-40,000`).**
   - *Investigation:* Inspect negative rows (`SELECT * FROM core.deposit_account WHERE deposit_amount < 0`).
   - *Root Cause:* Valid overdrawn/reversal records (`10` accounts, all `target = 0`).
   - *Resolution:* Preserve raw values; expose both `deposit_net_balance` and `deposit_positive_balance`, plus `has_negative_deposit_flag`.
7. **CSV export exceeds disk space budget (`< 2.5 GiB` free).**
   - *Investigation:* Sample 10,000 rows in memory to estimate uncompressed CSV size (`~435–461 MB` for `fact_application.csv`) and run `df -h .`.
   - *Resolution:* Stop export before breaching threshold, export compact dimensions first, and free external disk space (or compress via `exports/data_marts.zip`) before exporting `fact_application.csv`.
8. **A Power BI card shows an incorrect average default rate (`4.8%` instead of `3.14%`).**
   - *Investigation:* Check whether the visual is averaging `fact_monthly_portfolio_snapshot[observed_default_rate_pct]` instead of computing `SUM(default_cnt) / SUM(application_cnt)`.
   - *Resolution:* Never aggregate pre-computed percentages; use explicit numerator/denominator DAX measures.
9. **Credit Bureau A debt is 3× higher than expected for a `case_id`.**
   - *Investigation:* Inspect raw slots for that `case_id` (`SELECT num_group1, existing_debt_outstanding, total_active_outstand_debt FROM core.credit_bureau_a_record WHERE case_id = ...`).
   - *Root Cause:* Using `SUM()` on `existing_debt_outstanding` instead of `MAX()`.
   - *Resolution:* Use `MAX(existing_debt_outstanding)` for applicant-level totals and `SUM(total_active_outstand_debt)` for per-slot totals.
10. **A query slows down after adding another `1:N` source table.**
    - *Investigation:* Check `EXPLAIN ANALYZE` in DuckDB for Cartesian joins or full scans of `15.94M`-row Parquet views.
    - *Resolution:* Aggregate against materialized `core` tables in an isolated CTE first, set `memory_limit` and `preserve_insertion_order=false`, and push filters down before joins.

### E. Key Concepts Glossary
- **Grain:** What a single row in a table represents (e.g., 1 row per `case_id` in `fact_application`).
- **Fan-Out:** Unintended row multiplication caused by joining `1:N` tables without pre-aggregation.
- **Surrogate Key:** Deterministic integer key (`product_key`) generated in the warehouse to replace composite/nullable natural keys.
- **Unknown Member (`-1`):** Default dimension row ensuring fact foreign keys never contain `NULL`.
- **Sentinel Value (`a55475b1`):** Home Credit's masked placeholder for missing `*M` categorical values, normalized to `NULL` in `staging`.
- **Observed Historical Default Rate:** `SUM(target) / COUNT(*)` on historical applications (descriptive, not predictive PD).
- **Semi-Additive / Non-Additive Measure:** Measures like account balances or ratios/percentages that cannot be summed across all dimensions (e.g., `observed_default_rate_pct`).

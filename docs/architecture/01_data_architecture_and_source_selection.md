# Data Architecture & Progressive Source Selection

**Project:** Credit Risk & Product Intelligence Platform  
**Dataset:** Home Credit – Credit Risk Model Stability (Kaggle)  
**Database Engine:** DuckDB 2.0.1 (`database/home_credit.duckdb`)

---

## 1. End-to-End Platform Architecture

```mermaid
flowchart LR
    K["Kaggle Parquet Sources<br/>(data/raw/*.parquet)<br/>15 selected files · 859.7 MB"]
    R["DuckDB RAW Schema<br/>15 Zero-Copy Views<br/>Exact source schema & provenance"]
    S["DuckDB STAGING Schema<br/>10 Consolidated Views<br/>Partition union · Type casting · Sentinel NULLs"]
    C["DuckDB CORE Schema<br/>10 Normalized Relational Entities<br/>Validated PK/FK & exact grain"]
    M["DuckDB MART Schema<br/>(Milestone 3)<br/>Star Schema Facts & Dimensions"]
    P["Power BI Desktop<br/>(Milestone 4)<br/>6-Page Executive & Risk Narrative"]

    K --> R --> S --> C --> M --> P
```

### Architectural Layer Responsibilities

| Layer | DuckDB Object Type | Storage Strategy | Responsibilities |
|---|---|---|---|
| `raw` | `VIEW` (15 views) | Zero-copy over `data/raw/*.parquet` | Register original Parquet files without modifying or duplicating data; preserve original column names and partition boundaries. |
| `staging` | `VIEW` (10 views) | Zero-copy SQL transformations | Consolidate multi-part partitions (`static_0`, `applprev_1`, `credit_bureau_a_1`), cast `*D` strings to `DATE`, map masked missing sentinel `'a55475b1'` to `NULL`, normalize names, preserve source grain. |
| `core` | `TABLE` (10 tables) | Materialized curated columns | Implement clean relational entities with documented grain, validated PK/FK relationships, and zero accidental row multiplication. |
| `mart` | `TABLE` / `VIEW` | Pre-aggregated star schema | *(Milestone 3)* BI-ready facts and dimensions at application/history grains optimized for Power BI. |

---

## 2. Environment & Storage Constraints

- **Hardware:** Apple M1, 16 GB RAM.
- **Initial Free Disk:** `7.4 GiB` prior to Milestone 1 downloads (`data/raw/train_base.parquet` = `6.72 MB`).
- **Download Budget Policy:** Avoid downloading all 138 competition files (`csv_files/` + `test/` + depth-2 `credit_bureau_a_2_*` would exceed safe disk limits and duplicate data). Keep at least `2–3 GiB` free disk at all times.
- **Actual Milestone 1 Download Footprint:** `15` selected `parquet_files/train/*.parquet` files totaling **`859.7 MB`** (`0.84 GiB`), leaving **`6.6 GiB`** free disk after extraction and cleanup of temporary `.zip` archives.
- **No Test Data Downloaded:** `test_*` files lack `target` labels and are excluded from the BI analytical warehouse.

---

## 3. Complete Kaggle Train Parquet Inventory & Selection Matrix

> Note on competition schema vs. 2018 Home Credit Default Risk: The 2024 *Home Credit – Credit Risk Model Stability* dataset uses `depth=0`, `depth=1`, and `depth=2` Parquet tables indexed by `(case_id, num_group1, num_group2)`. Unlike the 2018 competition, there is **no separate installment history file**; installment payment behavior is pre-aggregated inside `train_static_0` (e.g., `numinstls_657L`, `numinstpaid_4499208L`, `pctinstlsallpaidlate1d_3546856L`).

### 3.1 Selected Sources (10 Logical Entities · 15 Files · 859.72 MB)

| Logical Table | Physical File(s) | File Size | Depth | Grain (1 row =) | Candidate Key | Relationship to `base` | BI Value | ML Value | Priority |
|---|---|---:|---:|---|---|---|---|---|---|
| `train_base` | `train_base.parquet` | 6.72 MB | 0 | One credit application | `case_id` | Root entity (`1,526,659` rows) | Portfolio volume, decision timeline, default rate (`target`) | Target label, time split (`MONTH`, `WEEK_NUM`) | **Required** |
| `train_static_0` | `train_static_0_0.parquet`, `train_static_0_1.parquet` | 179.81 MB | 0 | One credit application (internal static profile) | `case_id` | `1:1` (`1,526,659` rows, 100.00% cov) | Loan amount, annuity, EIR, debt, DPD & installment summaries, CRM/phone counts | Core internal application & behavioral predictors | **Required** |
| `train_static_cb_0` | `train_static_cb_0.parquet` | 29.23 MB | 0 | One credit application (external CB/tax summary) | `case_id` | `1:0..1` (`1,500,476` rows, 98.28% cov) | Credit bureau query velocity (30d–360d), external risk bands, tax deductions | External inquiry & risk assessment features | **Required** |
| `train_person_1` | `train_person_1.parquet` | 41.86 MB | 1 | One person/role entry linked to an application (`num_group1=0` is primary applicant) | `(case_id, num_group1)` | `1:1..N` (`2,973,991` rows, 100.00% cov) | Demographics (sex, birth date, education, family), employment, income, references | Applicant & co-person demographic/income features | **Required** |
| `train_applprev_1` | `train_applprev_1_0.parquet`, `train_applprev_1_1.parquet` | 171.49 MB | 1 | One previous Home Credit application linked to `case_id` | `(case_id, num_group1)` | `1:0..N` (`6,525,979` rows, 80.01% cov) | Repeat borrowing, prior approvals/rejections, prior DPD, tenor & credit limits | Historical internal application sequence features | **Required** |
| `train_credit_bureau_a_1` | `train_credit_bureau_a_1_0..3.parquet` | 422.89 MB | 1 | One indexed Credit Bureau A slot (`num_group1`) per application (parallel active/closed slots) | `(case_id, num_group1)` | `1:0..N` (`15,940,537` rows, 90.80% cov) | External debt exposure, active vs. closed contracts, overdue & max DPD | External credit leverage & delinquency features | **Required** |
| `train_credit_bureau_b_1` | `train_credit_bureau_b_1.parquet` | 4.30 MB | 1 | One Credit Bureau B contract record per application | `(case_id, num_group1)` | `1:0..N` (`85,791` rows, 2.39% cov) | Secured/guaranteed external contracts, creditor exposure, overdue amounts | Secondary bureau delinquency features | **Optional (Included)** |
| `train_deposit_1` | `train_deposit_1.parquet` | 1.52 MB | 1 | One deposit account record per application | `(case_id, num_group1)` | `1:0..N` (`145,086` rows, 6.89% cov) | Deposit ownership, deposit balances, account tenure | Savings/liquidity buffer signal | **Optional (Included)** |
| `train_debitcard_1` | `train_debitcard_1.parquet` | 1.13 MB | 1 | One debit card record per application | `(case_id, num_group1)` | `1:0..N` (`157,302` rows, 7.32% cov) | Debit card adoption, 30d/180d turnover, 180d average balance | Transactional activity & cashflow features | **Optional (Included)** |
| `train_other_1` | `train_other_1.parquet` | 0.77 MB | 1 | One other-product summary record per application | `(case_id, num_group1)` | `1:0..1` (`51,109` rows, 3.35% cov; `ng1=0`) | Incoming/outgoing debit & deposit flows | Cross-product cashflow balance features | **Optional (Included)** |

### 3.2 Deferred / Excluded Sources (Remaining 17 Train Parquet Files · ~407.2 MB + CSVs/Test)

| Logical Table | Physical File(s) | File Size | Depth | Grain | Exclusion / Deferral Rationale |
|---|---|---:|---:|---|---|
| `train_credit_bureau_a_2` | `train_credit_bureau_a_2_0..10.parquet` (11 files) | 317.30 MB | 2 | Monthly CB-A contract payment snapshot `(case_id, num_group1, num_group2)` | **Excluded (Phase 1–2):** 11 partitions (~317 MB compressed; tens of millions of rows uncompressed) would strain 16 GB RAM and disk budget; contract-level summaries are already captured in `credit_bureau_a_1`. |
| `train_applprev_2` | `train_applprev_2.parquet` | 27.17 MB | 2 | Sub-details of previous applications `(case_id, num_group1, num_group2)` | **Excluded (Phase 1–2):** Depth-2 auxiliary attributes (contact/channel detail) add minimal BI value over `applprev_1`. |
| `train_person_2` | `train_person_2.parquet` | 7.21 MB | 2 | Detailed sub-records per person `(case_id, num_group1, num_group2)` | **Excluded (Phase 1–2):** Depth-2 address/employment sub-rows; primary demographics, income, and employment are complete in `person_1`. |
| `train_credit_bureau_b_2` | `train_credit_bureau_b_2.parquet` | 1.97 MB | 2 | Monthly CB-B payment snapshot `(case_id, num_group1, num_group2)` | **Excluded (Phase 1–2):** Depth-2 extension of a 2.39%-coverage source (`credit_bureau_b_1`). |
| `train_tax_registry_a/b/c_1` | `train_tax_registry_a_1.parquet`, `b_1.parquet`, `c_1.parquet` | 58.58 MB | 1 | Monthly tax deduction record per registry provider `(case_id, num_group1)` | **Deferred (Optional ML):** Summary tax deduction counts/sums (`pmtscount_423L`, `pmtssum_45A`) are already present at depth=0 in `static_cb_0`. |
| `csv_files/train/*` | 32 CSV files | >20 GB | 0–2 | Identical content to Parquet in uncompressed CSV | **Excluded:** Redundant uncompressed format; violates storage constraint. |
| `parquet_files/test/*` & `csv_files/test/*` | 72 test files | <2 MB | 0–2 | Unlabeled competition test rows | **Excluded:** No `target` column; only relevant if generating Kaggle submission in optional ML phase. |

---

## 4. Key Architecture & Limitation Notes

1. **`case_id` is an Application Key, NOT a Customer Key:** Every row in `train_base` is a distinct loan application (`case_id`). No persistent `customer_id` exists in the competition dataset; therefore, analysts must never treat `COUNT(DISTINCT case_id)` as unique customers or assume historical records in `applprev_1` / `credit_bureau_a_1` share a global customer dimension across different `case_id`s.
2. **Primary Applicant vs. Related Persons (`person_1`):** Verified profiling confirms `num_group1 = 0` holds exactly `1,526,659` rows (100% of applications) with primary applicant attributes (`birth_259D`, `sex_738L`, `incometype_1044T`, `mainoccupationinc_384A`), while `num_group1 > 0` (`1,447,332` rows) holds secondary contacts/employers/references where those four primary fields are `NULL`.
3. **Parallel Active/Closed Slots in `credit_bureau_a_1`:** Profiling confirmed that `1,825,871` of `15,940,537` rows have both active contract status (`contractst_545M`) and closed contract status (`contractst_964M`) populated on the same `(case_id, num_group1)` row, while `8,365,029` rows have neither status populated (carrying summary/refresh fields). Therefore `core.credit_bureau_a_record` preserves the exact `(case_id, num_group1)` grain rather than artificially unpivoting.
4. **Masked Sentinels (`a55475b1`) & Feature Suffixes:** Official feature suffixes (`P` = DPD, `A` = amount, `D` = date, `M` = masked category, `L`/`T` = transformed categorical/numeric) include `'a55475b1'` as a masked missing sentinel in `*M` columns, which is normalized to SQL `NULL` in `staging`.

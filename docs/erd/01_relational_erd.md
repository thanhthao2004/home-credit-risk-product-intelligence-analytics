# Relational Entity Relationship Diagram (ERD)

**Schema Implemented:** DuckDB `core` schema (`database/home_credit.duckdb`)  
**Visual SVG Diagram:** [01_relational_erd.svg](file:///Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/docs/erd/01_relational_erd.svg)  
**Mermaid Source:** [01_relational_erd.mmd](file:///Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/docs/erd/01_relational_erd.mmd)

---

## 1. High-Resolution Vector Diagram

![Home Credit Relational ERD](file:///Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/docs/erd/01_relational_erd.svg)

---

## 2. Mermaid ER Diagram

```mermaid
erDiagram
    CORE_APPLICATION ||--|| CORE_APPLICATION_STATIC : "1:1 internal profile"
    CORE_APPLICATION ||--o| CORE_APPLICATION_CB_SUMMARY : "1:0..1 external CB summary (98.28%)"
    CORE_APPLICATION ||--|{ CORE_PERSON : "1:1..N persons & contacts"
    CORE_APPLICATION ||--o{ CORE_PREVIOUS_APPLICATION : "1:0..N prior Home Credit apps (80.01%)"
    CORE_APPLICATION ||--o{ CORE_CREDIT_BUREAU_A_RECORD : "1:0..N CB-A records (90.80%)"
    CORE_APPLICATION ||--o{ CORE_CREDIT_BUREAU_B_RECORD : "1:0..N CB-B records (2.39%)"
    CORE_APPLICATION ||--o{ CORE_DEPOSIT_ACCOUNT : "1:0..N deposit accounts (6.89%)"
    CORE_APPLICATION ||--o{ CORE_DEBIT_CARD : "1:0..N debit cards (7.32%)"
    CORE_APPLICATION ||--o| CORE_OTHER_PRODUCT : "1:0..1 other flows (3.35%)"
```

*(Full column-level Mermaid definition is maintained in [01_relational_erd.mmd](file:///Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/docs/erd/01_relational_erd.mmd).)*

---

## 3. Architectural Design Decisions & Unresolved Limitations

1. **Root Grain (`core.application`):** Every entity connects to `core.application(case_id)` via enforced `FOREIGN KEY (case_id)` constraints. `case_id` represents a single loan application (`1,526,659` rows), **not** a persistent customer identifier.
2. **Separation of `application`, `application_static`, and `application_cb_summary`:**
   - `core.application` (`1:1`) keeps decision metadata and `target` compact for fast temporal and portfolio slicing.
   - `core.application_static` (`1:1`, 72 columns) preserves Home Credit internal application terms, debt balances, pre-aggregated installment metrics, and fraud/contact network counts.
   - `core.application_cb_summary` (`1:0..1`, 98.28% coverage) preserves the partial coverage of external credit bureau & tax summary matches (`26,183` applications have no `static_cb_0` record).
3. **Installment History Representation:** Unlike the 2018 Home Credit Default Risk dataset, the 2024 *Credit Risk Model Stability* dataset has **no separate installment-level table**. Pre-aggregated installment metrics (`num_installments`, `num_installments_paid`, `pct_installments_paid_late_1d`, etc.) are modeled inside `core.application_static`.
4. **Person Role Hierarchy (`core.person`):** `num_group1 = 0` (`is_primary_applicant = TRUE`) maps `1:1` to all `1,526,659` applications and holds primary applicant demographics (`birth_date`, `sex`, `income_type`, `main_occupation_income`). Rows with `num_group1 > 0` (`1,447,332` rows) represent related contacts/references/employer records.
5. **Credit Bureau A Parallel Slots (`core.credit_bureau_a_record`):** Profiling proved that `1,825,871` rows carry both active-contract and closed-contract attributes on the same `(case_id, num_group1)` index, while `8,365,029` rows carry slot-level summaries with neither status populated. Preserving `(case_id, num_group1)` avoids data loss and row-multiplication distortion.
6. **Masked Categorical Codes (`*M`):** Home Credit masks high-cardinality categorical strings (e.g., `education_927m`, `reject_reason_code`, `active_institution`) as hashed identifiers. The universal missing sentinel `'a55475b1'` is converted to SQL `NULL` in `staging`, while valid masked hashes are preserved for segmentation and frequency analysis without fabricating unmasked labels.

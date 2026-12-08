# Relationship & Cardinality Matrix

All metrics below were empirically verified directly against the 15 downloaded Parquet files in `data/raw/` using `python/profiling/profile_raw_sources.py` (zero assumptions).

---

## 1. Verified Entity Cardinality Matrix (`core` Schema)

| Parent Entity | Child Entity | Join Key | Expected Cardinality | Verified Observed Cardinality | Child Rows | Distinct `case_id` | Base Coverage | Orphan Keys | Max Rows / `case_id` | Avg Rows / `case_id` |
|---|---|---|---:|---|---:|---:|---:|---:|---:|---:|
| `core.application` | `core.application_static` | `case_id` | `1 : 1` | **Strict `1 : 1`** | 1,526,659 | 1,526,659 | 100.00% | 0 | 1 | 1.00 |
| `core.application` | `core.application_cb_summary` | `case_id` | `1 : 0..1` | **Strict `1 : 0..1`** | 1,500,476 | 1,500,476 | 98.28% | 0 | 1 | 1.00 |
| `core.application` | `core.person` | `case_id` | `1 : 1..N` | **`1 : 1..N`** (`num_group1=0` is 1:1) | 2,973,991 | 1,526,659 | 100.00% | 0 | 10 | 1.95 |
| `core.application` | `core.previous_application` | `case_id` | `1 : 0..N` | **`1 : 0..N`** | 6,525,979 | 1,221,522 | 80.01% | 0 | 20 | 5.34 |
| `core.application` | `core.credit_bureau_a_record` | `case_id` | `1 : 0..N` | **`1 : 0..N`** | 15,940,537 | 1,386,273 | 90.80% | 0 | 529 | 11.50 |
| `core.application` | `core.credit_bureau_b_record` | `case_id` | `1 : 0..N` | **`1 : 0..N`** | 85,791 | 36,500 | 2.39% | 0 | 21 | 2.35 |
| `core.application` | `core.deposit_account` | `case_id` | `1 : 0..N` | **`1 : 0..N`** | 145,086 | 105,111 | 6.89% | 0 | 65 | 1.38 |
| `core.application` | `core.debit_card` | `case_id` | `1 : 0..N` | **`1 : 0..N`** | 157,302 | 111,772 | 7.32% | 0 | 66 | 1.41 |
| `core.application` | `core.other_product` | `case_id` | `1 : 0..N` | **`1 : 0..1`** (`num_group1=0` only) | 51,109 | 51,109 | 3.35% | 0 | 1 | 1.00 |

---

## 2. Primary Key Uniqueness Verification

| `core` Table | Grain | Primary Key | Duplicate Key Count |
|---|---|---|---:|
| `core.application` | 1 row per credit application | `(case_id)` | 0 |
| `core.application_static` | 1 row per credit application | `(case_id)` | 0 |
| `core.application_cb_summary` | 1 row per credit application (when CB match exists) | `(case_id)` | 0 |
| `core.person` | 1 row per person/role per application | `(case_id, num_group1)` | 0 |
| `core.previous_application` | 1 row per prior Home Credit application per current `case_id` | `(case_id, num_group1)` | 0 |
| `core.credit_bureau_a_record` | 1 row per CB-A indexed record per current `case_id` | `(case_id, num_group1)` | 0 |
| `core.credit_bureau_b_record` | 1 row per CB-B contract record per current `case_id` | `(case_id, num_group1)` | 0 |
| `core.deposit_account` | 1 row per deposit account per current `case_id` | `(case_id, num_group1)` | 0 |
| `core.debit_card` | 1 row per debit card per current `case_id` | `(case_id, num_group1)` | 0 |
| `core.other_product` | 1 row per other-product summary per current `case_id` | `(case_id, num_group1)` | 0 |

---

## 3. Critical Join & Fan-Out Guardrails

1. **Never join two `1 : N` child tables directly on `case_id`** (e.g., `core.person JOIN core.previous_application USING (case_id)`): doing so produces a Cartesian product (`persons_per_case * prev_apps_per_case`), silently inflating financial totals and row counts.
2. **Use `LEFT JOIN` from `core.application`** for all `1 : 0..1` and `1 : 0..N` entities (`application_cb_summary`, `previous_application`, `credit_bureau_a_record`, `credit_bureau_b_record`, `deposit_account`, `debit_card`, `other_product`) so applications without prior history (`19.99%` have no prior Home Credit apps; `9.20%` have no CB-A records) are never dropped.
3. **Filter `core.person` by `is_primary_applicant = TRUE` (`num_group1 = 0`)** whenever joining applicant demographics (`birth_date`, `sex`, `income_type`, `main_occupation_income`) to `core.application` at `1:1` grain.
4. **Aggregate depth-1 entities to `case_id` grain** inside `mart` (Milestone 3) before combining with application-level facts.

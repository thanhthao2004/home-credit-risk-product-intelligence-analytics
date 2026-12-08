# Windows Power BI Desktop — CSV Import & Star Schema Guide

**Scope:** Manual CSV handoff from macOS DuckDB (`exports/powerbi/`) to Windows Power BI Desktop.  
**Testing Status:** **Documented only — not yet tested on Windows.**

---

## 1. Transferring CSV Files to Windows
1. Copy the `exports/powerbi/` folder (containing the 6 star-schema CSVs and `export_manifest.md`) to your Windows laptop via USB, OneDrive, or local network share.
2. Do **not** transfer `data/raw/*.parquet`, `database/home_credit.duckdb`, or historical audit views (`fact_previous_application`, `fact_credit_bureau_a`, etc.).

## 2. Importing Each CSV into Power BI Desktop
For each of the 6 CSV files (`dim_date.csv`, `dim_credit_product.csv`, `dim_applicant_segment.csv`, `dim_risk_profile.csv`, `fact_application.csv`, `fact_monthly_portfolio_snapshot.csv`):
1. Open **Power BI Desktop** → **Home** → **Get data** → **Text/CSV**.
2. Set **File Origin** = `65001: Unicode (UTF-8)`, **Delimiter** = `Comma`.
3. Click **Transform Data** (Power Query) to verify:
   - First row is promoted to headers.
   - Blank cells are recognized as `null` (not literal `"NULL"` strings).
   - Data types match `export_manifest.md` (`Whole Number` for keys/`target`/`decision_month`, `Date` for `date_key`/`week_start_date`/`week_end_date`, `Decimal Number` for monetary/rate columns, `True/False` for boolean flags).
4. Click **Close & Apply**.

## 3. Configuring Star Schema Relationships
In **Model view**, verify or create **Many-to-One (`*:1`), Single-direction** relationships:
- `fact_application[date_key]` → `dim_date[date_key]`
- `fact_application[product_key]` → `dim_credit_product[product_key]`
- `fact_application[applicant_segment_key]` → `dim_applicant_segment[applicant_segment_key]`
- `fact_application[risk_profile_key]` → `dim_risk_profile[risk_profile_key]`
- `fact_monthly_portfolio_snapshot[product_key]` → `dim_credit_product[product_key]`

**Guardrails:**
- Never create a direct relationship between `fact_application` and `fact_monthly_portfolio_snapshot`.
- Never enable bi-directional cross-filtering unless explicitly justified.
- Set **Sort by Column** on `dim_applicant_segment[age_band]` → `age_band_sort`, `dim_applicant_segment[income_band]` → `income_band_sort`, and `dim_risk_profile[hc_dpd_tier]` → `hc_dpd_tier_sort`.

## 4. Validating Imported Row Counts
After **Close & Apply**, verify in **Data view**:
- `dim_date`: `644` rows
- `dim_credit_product`: `29` rows
- `dim_applicant_segment`: `4,699` rows
- `dim_risk_profile`: `103` rows
- `fact_application`: `1,526,659` rows (`SUM(target) = 47,994`)
- `fact_monthly_portfolio_snapshot`: `315` rows (`SUM(application_cnt) = 1,526,659`)

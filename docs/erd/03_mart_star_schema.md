# MART Star Schema & Power BI Relationship Design

**Visual SVG Diagram:** [03_mart_star_schema.svg](file:///Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/docs/erd/03_mart_star_schema.svg)

---

## 1. Star Schema Mermaid Diagram

```mermaid
erDiagram
    DIM_DATE ||--o{ FACT_APPLICATION : "date_key (1:N)"
    DIM_CREDIT_PRODUCT ||--o{ FACT_APPLICATION : "product_key (1:N)"
    DIM_APPLICANT_SEGMENT ||--o{ FACT_APPLICATION : "applicant_segment_key (1:N)"
    DIM_RISK_PROFILE ||--o{ FACT_APPLICATION : "risk_profile_key (1:N)"
    DIM_CREDIT_PRODUCT ||--o{ FACT_MONTHLY_PORTFOLIO_SNAPSHOT : "product_key (1:N)"
```

---

## 2. Power BI Relationship Configuration (Import Mode)

| From Table (Many) | Column | To Table (One) | Column | Cardinality | Cross-Filter Direction |
|---|---|---|---|---|---|
| `fact_application` | `date_key` | `dim_date` | `date_key` | `Many-to-One (*:1)` | Single (`dim_date` → `fact_application`) |
| `fact_application` | `product_key` | `dim_credit_product` | `product_key` | `Many-to-One (*:1)` | Single (`dim_credit_product` → `fact_application`) |
| `fact_application` | `applicant_segment_key` | `dim_applicant_segment` | `applicant_segment_key` | `Many-to-One (*:1)` | Single (`dim_applicant_segment` → `fact_application`) |
| `fact_application` | `risk_profile_key` | `dim_risk_profile` | `risk_profile_key` | `Many-to-One (*:1)` | Single (`dim_risk_profile` → `fact_application`) |
| `fact_monthly_portfolio_snapshot` | `product_key` | `dim_credit_product` | `product_key` | `Many-to-One (*:1)` | Single (`dim_credit_product` → `fact_monthly_portfolio_snapshot`) |

- **Historical Audit Views Excluded from Import:** `mart.fact_previous_application`, `mart.fact_credit_bureau_a`, `mart.fact_credit_bureau_b`, `mart.fact_deposit_account`, and `mart.fact_debit_card` remain in DuckDB for SQL drill-through and auditability, preventing `1:N` fan-out in Power BI.
- **Data Limitations:** `case_id` is an application identifier (not a persistent customer ID); dates carry Home Credit's verified `±14`-day anonymization jitter; `202010` is a 5-day partial month; `26,183` applications (`95.06%` in Jan–Feb 2019) lack external CB records.

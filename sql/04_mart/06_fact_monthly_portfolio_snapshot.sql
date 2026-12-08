-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: MART
-- TABLE: mart.fact_monthly_portfolio_snapshot
-- GRAIN: 1 row per (decision_month, product_key)
-- PK: (decision_month, product_key) | FK: (product_key) -> mart.dim_credit_product(product_key)
-- NOTES: Reconciles SUM(application_cnt) = 1,526,659 and SUM(default_cnt) = 47,994.
--        202010 is a 5-day partial month (is_partial_month_flag = TRUE).
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS mart;

DROP TABLE IF EXISTS mart.fact_monthly_portfolio_snapshot;

CREATE TABLE mart.fact_monthly_portfolio_snapshot (
    decision_month              INTEGER NOT NULL,
    product_key                 INTEGER NOT NULL,
    is_partial_month_flag       BOOLEAN NOT NULL,
    application_cnt             BIGINT NOT NULL,
    default_cnt                 BIGINT NOT NULL,
    observed_default_rate_pct   DOUBLE NOT NULL,
    observed_repayment_rate_pct DOUBLE NOT NULL,
    total_credit_amount         DOUBLE NOT NULL,
    avg_credit_amount           DOUBLE,
    total_monthly_annuity       DOUBLE NOT NULL,
    avg_applicant_income        DOUBLE,
    PRIMARY KEY (decision_month, product_key),
    FOREIGN KEY (product_key) REFERENCES mart.dim_credit_product(product_key)
);

INSERT INTO mart.fact_monthly_portfolio_snapshot
SELECT
    f.decision_month,
    f.product_key,
    (f.decision_month = 202010) AS is_partial_month_flag,
    COUNT(*)::BIGINT AS application_cnt,
    SUM(f.target)::BIGINT AS default_cnt,
    ROUND(SUM(f.target) * 100.0 / COUNT(*), 4) AS observed_default_rate_pct,
    ROUND(100.0 - (SUM(f.target) * 100.0 / COUNT(*)), 4) AS observed_repayment_rate_pct,
    COALESCE(SUM(f.credit_amount), 0.0) AS total_credit_amount,
    AVG(f.credit_amount) AS avg_credit_amount,
    COALESCE(SUM(f.monthly_annuity), 0.0) AS total_monthly_annuity,
    AVG(f.primary_income_amount) AS avg_applicant_income
FROM mart.fact_application f
GROUP BY f.decision_month, f.product_key
ORDER BY f.decision_month, f.product_key;

-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: CORE
-- TABLE: core.application_cb_summary
-- GRAIN: 1 row per application with external CB match (case_id) — 1:0..1 with core.application
-- PK: (case_id) | FK: (case_id) -> core.application(case_id)
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS core;

DROP TABLE IF EXISTS core.application_cb_summary;

CREATE TABLE core.application_cb_summary (
    case_id                     BIGINT PRIMARY KEY,
    cb_birth_date               DATE,
    cb_education_code           VARCHAR,
    cb_marital_status_code      VARCHAR,
    cb_description_code         VARCHAR,
    cb_contracts_sum            DOUBLE,
    cb_queries_30d              DOUBLE,
    cb_queries_90d              DOUBLE,
    cb_queries_120d             DOUBLE,
    cb_queries_180d             DOUBLE,
    cb_queries_360d             DOUBLE,
    cb_queries_total            DOUBLE,
    cb_results_q1               DOUBLE,
    cb_results_q2               DOUBLE,
    cb_results_q3               DOUBLE,
    cb_results_q4               DOUBLE,
    tax_request_type            VARCHAR,
    tax_deductions_count        DOUBLE,
    tax_deductions_sum          DOUBLE,
    tax_response_date           DATE,
    cb_risk_assessment_band     VARCHAR,
    cb_creditworthiness_score   DOUBLE,
    cb_rejections_3y            DOUBLE,
    cb_cancellations_3y         DOUBLE,
    FOREIGN KEY (case_id) REFERENCES core.application(case_id)
);

INSERT INTO core.application_cb_summary
SELECT
    case_id,
    dateofbirth_337d,
    education_1103m,
    maritalst_385m,
    description_5085714m,
    contractssum_5085716l,
    days30_165l,
    days90_310l,
    days120_123l,
    days180_256l,
    days360_512l,
    numberofqueries_373l,
    firstquarter_103l,
    secondquarter_766l,
    thirdquarter_1082l,
    fourthquarter_440l,
    requesttype_4525192l,
    pmtscount_423l,
    pmtssum_45a,
    responsedate_1012d,
    riskassesment_302t,
    riskassesment_940t,
    for3years_128l,
    for3years_584l
FROM staging.stg_static_cb_0;

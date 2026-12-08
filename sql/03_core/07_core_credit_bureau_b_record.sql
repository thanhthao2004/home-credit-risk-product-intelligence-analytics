-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: CORE
-- TABLE: core.credit_bureau_b_record
-- GRAIN: 1 row per Credit Bureau B contract record per application (case_id, num_group1)
-- PK: (case_id, num_group1) | FK: (case_id) -> core.application(case_id)
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS core;

DROP TABLE IF EXISTS core.credit_bureau_b_record;

CREATE TABLE core.credit_bureau_b_record (
    case_id                         BIGINT NOT NULL,
    num_group1                      BIGINT NOT NULL,
    contract_date                   DATE,
    contract_maturity_date          DATE,
    last_update_date                DATE,
    contract_status_code            VARCHAR,
    contract_type_code              VARCHAR,
    contract_classification_code    VARCHAR,
    purpose_code                    VARCHAR,
    creditor_code                   VARCHAR,
    payment_method_code             VARCHAR,
    subject_role_active             VARCHAR,
    subject_role_closed             VARCHAR,
    credit_amount                   DOUBLE,
    credit_limit_active             DOUBLE,
    debt_value                      DOUBLE,
    debt_past_due_value             DOUBLE,
    residual_amount                 DOUBLE,
    installment_amount              DOUBLE,
    dpd_max                         DOUBLE,
    pmt_days_overdue                DOUBLE,
    overdue_amount_max              DOUBLE,
    interest_rate_yearly            DOUBLE,
    pmt_num_pending                 DOUBLE,
    number_of_installments          DOUBLE,
    total_amount_active             DOUBLE,
    total_amount_closed             DOUBLE,
    PRIMARY KEY (case_id, num_group1),
    FOREIGN KEY (case_id) REFERENCES core.application(case_id)
);

INSERT INTO core.credit_bureau_b_record
SELECT
    case_id,
    num_group1,
    contractdate_551d,
    contractmaturitydate_151d,
    lastupdate_260d,
    contractst_516m,
    contracttype_653m,
    classificationofcontr_1114m,
    purposeofcred_722m,
    credor_3940957m,
    pmtmethod_731m,
    subjectrole_326m,
    subjectrole_43m,
    amount_1115a,
    COALESCE(credlmt_3940954a, credlmt_1052a),
    debtvalue_227a,
    debtpastduevalue_732a,
    COALESCE(residualamount_3940956a, residualamount_127a),
    instlamount_892a,
    dpdmax_851p,
    pmtdaysoverdue_1135p,
    overdueamountmax_950a,
    interestrateyearly_538l,
    pmtnumpending_403l,
    numberofinstls_810l,
    totalamount_503a,
    totalamount_881a
FROM staging.stg_credit_bureau_b_1;

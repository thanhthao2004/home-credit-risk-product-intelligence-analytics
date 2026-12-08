-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: CORE
-- TABLE: core.previous_application
-- GRAIN: 1 row per previous Home Credit application per current case_id
-- PK: (case_id, num_group1) | FK: (case_id) -> core.application(case_id)
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS core;

DROP TABLE IF EXISTS core.previous_application;

CREATE TABLE core.previous_application (
    case_id                         BIGINT NOT NULL,
    num_group1                      BIGINT NOT NULL,
    creation_date                   DATE,
    approval_date                   DATE,
    activation_date                 DATE,
    first_nonzero_inst_date         DATE,
    last_payment_date               DATE,
    last_payment_all_date           DATE,
    status_code                     VARCHAR,
    credit_type                     VARCHAR,
    init_transaction_code           VARCHAR,
    is_cross_sell                   BOOLEAN,
    is_debit_card                   BOOLEAN,
    credit_amount                   DOUBLE,
    downpayment_amount              DOUBLE,
    monthly_annuity                 DOUBLE,
    current_debt                    DOUBLE,
    outstanding_debt                DOUBLE,
    credit_card_limit               DOUBLE,
    credit_account_status           VARCHAR,
    credit_account_actual_balance   DOUBLE,
    revolving_account_amount        DOUBLE,
    tenor_months                    DOUBLE,
    payment_count                   DOUBLE,
    actual_dpd                      DOUBLE,
    max_dpd_tolerance               DOUBLE,
    main_occupation_income          DOUBLE,
    family_state                    VARCHAR,
    education_code                  VARCHAR,
    child_count                     DOUBLE,
    reject_reason_code              VARCHAR,
    cancel_reason_code              VARCHAR,
    pos_type_code                   VARCHAR,
    district_code                   VARCHAR,
    source_partition                VARCHAR NOT NULL,
    PRIMARY KEY (case_id, num_group1),
    FOREIGN KEY (case_id) REFERENCES core.application(case_id)
);

INSERT INTO core.previous_application
SELECT
    case_id,
    num_group1,
    creationdate_885d,
    approvaldate_319d,
    dateactivated_425d,
    firstnonzeroinstldate_307d,
    dtlastpmt_581d,
    dtlastpmtallstes_3545839d,
    status_219l,
    credtype_587l,
    inittransactioncode_279l,
    isbidproduct_390l,
    isdebitcard_527l,
    credamount_590a,
    downpmt_134a,
    annuity_853a,
    currdebt_94a,
    outstandingdebt_522a,
    credacc_credlmt_575a,
    credacc_status_367l,
    credacc_actualbalance_314a,
    revolvingaccount_394a,
    tenor_203l,
    pmtnum_8l,
    actualdpd_943p,
    maxdpdtolerance_577p,
    mainoccupationinc_437a,
    familystate_726l,
    education_1138m,
    childnum_21l,
    rejectreason_755m,
    cancelreason_3545846m,
    postype_4733339m,
    district_544m,
    source_partition
FROM staging.stg_applprev_1;

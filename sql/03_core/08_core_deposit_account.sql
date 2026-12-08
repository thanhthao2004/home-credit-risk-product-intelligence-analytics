-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: CORE
-- TABLE: core.deposit_account
-- GRAIN: 1 row per deposit account per application (case_id, num_group1)
-- PK: (case_id, num_group1) | FK: (case_id) -> core.application(case_id)
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS core;

DROP TABLE IF EXISTS core.deposit_account;

CREATE TABLE core.deposit_account (
    case_id             BIGINT NOT NULL,
    num_group1          BIGINT NOT NULL,
    deposit_amount      DOUBLE,
    opening_date        DATE,
    contract_end_date   DATE,
    PRIMARY KEY (case_id, num_group1),
    FOREIGN KEY (case_id) REFERENCES core.application(case_id)
);

INSERT INTO core.deposit_account
SELECT
    case_id,
    num_group1,
    amount_416a,
    openingdate_313d,
    contractenddate_991d
FROM staging.stg_deposit_1;

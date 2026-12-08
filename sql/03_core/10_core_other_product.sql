-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: CORE
-- TABLE: core.other_product
-- GRAIN: 1 row per other-product financial flow summary per application (case_id, num_group1)
-- PK: (case_id, num_group1) | FK: (case_id) -> core.application(case_id)
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS core;

DROP TABLE IF EXISTS core.other_product;

CREATE TABLE core.other_product (
    case_id                 BIGINT NOT NULL,
    num_group1              BIGINT NOT NULL,
    debit_incoming_amount   DOUBLE,
    debit_outgoing_amount   DOUBLE,
    deposit_balance         DOUBLE,
    deposit_incoming_amount DOUBLE,
    deposit_outgoing_amount DOUBLE,
    PRIMARY KEY (case_id, num_group1),
    FOREIGN KEY (case_id) REFERENCES core.application(case_id)
);

INSERT INTO core.other_product
SELECT
    case_id,
    num_group1,
    amtdebitincoming_4809443a,
    amtdebitoutgoing_4809440a,
    amtdepositbalance_4809441a,
    amtdepositincoming_4809444a,
    amtdepositoutgoing_4809442a
FROM staging.stg_other_1;

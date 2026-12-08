-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: CORE
-- TABLE: core.debit_card
-- GRAIN: 1 row per debit card per application (case_id, num_group1)
-- PK: (case_id, num_group1) | FK: (case_id) -> core.application(case_id)
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS core;

DROP TABLE IF EXISTS core.debit_card;

CREATE TABLE core.debit_card (
    case_id             BIGINT NOT NULL,
    num_group1          BIGINT NOT NULL,
    opening_date        DATE,
    avg_balance_180d    DOUBLE,
    turnover_180d       DOUBLE,
    turnover_30d        DOUBLE,
    PRIMARY KEY (case_id, num_group1),
    FOREIGN KEY (case_id) REFERENCES core.application(case_id)
);

INSERT INTO core.debit_card
SELECT
    case_id,
    num_group1,
    openingdate_857d,
    last180dayaveragebalance_704a,
    last180dayturnover_1134a,
    last30dayturnover_651a
FROM staging.stg_debitcard_1;

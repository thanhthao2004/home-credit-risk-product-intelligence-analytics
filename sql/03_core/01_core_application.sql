-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: CORE
-- TABLE: core.application
-- GRAIN: 1 row per credit application (case_id)
-- PK: (case_id)
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS core;

DROP TABLE IF EXISTS core.application;

CREATE TABLE core.application (
    case_id             BIGINT PRIMARY KEY,
    date_decision       DATE NOT NULL,
    decision_month      INTEGER NOT NULL,
    decision_year       INTEGER NOT NULL,
    decision_quarter    INTEGER NOT NULL,
    decision_week_num   INTEGER NOT NULL,
    target              SMALLINT NOT NULL,
    is_default          BOOLEAN NOT NULL
);

INSERT INTO core.application
SELECT
    case_id,
    date_decision,
    month_id AS decision_month,
    EXTRACT(YEAR FROM date_decision)::INTEGER AS decision_year,
    EXTRACT(QUARTER FROM date_decision)::INTEGER AS decision_quarter,
    week_num AS decision_week_num,
    target,
    (target = 1) AS is_default
FROM staging.stg_base;

-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: CORE (Dependency-Safe Master Drop Order)
-- PURPOSE: Drop child tables before parent core.application so individual
--          01..10 CORE scripts can be re-executed cleanly without FK errors.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS core;

DROP TABLE IF EXISTS core.other_product;
DROP TABLE IF EXISTS core.debit_card;
DROP TABLE IF EXISTS core.deposit_account;
DROP TABLE IF EXISTS core.credit_bureau_b_record;
DROP TABLE IF EXISTS core.credit_bureau_a_record;
DROP TABLE IF EXISTS core.previous_application;
DROP TABLE IF EXISTS core.person;
DROP TABLE IF EXISTS core.application_cb_summary;
DROP TABLE IF EXISTS core.application_static;
DROP TABLE IF EXISTS core.application;

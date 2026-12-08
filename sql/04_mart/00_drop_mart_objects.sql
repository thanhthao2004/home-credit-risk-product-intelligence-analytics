-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: MART (Controlled Idempotent Drop)
-- PURPOSE: Drop only MART views and tables in dependency order without ever
--          affecting RAW, STAGING, or CORE objects.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS mart;

-- Drop historical audit views first
DROP VIEW IF EXISTS mart.fact_debit_card;
DROP VIEW IF EXISTS mart.fact_deposit_account;
DROP VIEW IF EXISTS mart.fact_credit_bureau_b;
DROP VIEW IF EXISTS mart.fact_credit_bureau_a;
DROP VIEW IF EXISTS mart.fact_previous_application;

-- Drop materialized fact tables before dimension tables (FK dependency order)
DROP TABLE IF EXISTS mart.fact_monthly_portfolio_snapshot;
DROP TABLE IF EXISTS mart.fact_application;

-- Drop dimension tables
DROP TABLE IF EXISTS mart.dim_risk_profile;
DROP TABLE IF EXISTS mart.dim_applicant_segment;
DROP TABLE IF EXISTS mart.dim_credit_product;
DROP TABLE IF EXISTS mart.dim_date;

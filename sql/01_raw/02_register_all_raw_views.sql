-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: RAW (Zero-copy views over original Parquet files)
-- PURPOSE: Register all 15 prioritized Parquet files in raw schema without
--          modifying or duplicating source files.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS raw;

-- Depth 0: Base Application
CREATE OR REPLACE VIEW raw.train_base AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_base.parquet');

-- Depth 0: Internal Static Application (2 partitions)
CREATE OR REPLACE VIEW raw.train_static_0_0 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_static_0_0.parquet');

CREATE OR REPLACE VIEW raw.train_static_0_1 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_static_0_1.parquet');

-- Depth 0: External Credit Bureau Static Summary
CREATE OR REPLACE VIEW raw.train_static_cb_0 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_static_cb_0.parquet');

-- Depth 1: Person & Related Contacts
CREATE OR REPLACE VIEW raw.train_person_1 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_person_1.parquet');

-- Depth 1: Previous Home Credit Applications (2 partitions)
CREATE OR REPLACE VIEW raw.train_applprev_1_0 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_applprev_1_0.parquet');

CREATE OR REPLACE VIEW raw.train_applprev_1_1 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_applprev_1_1.parquet');

-- Depth 1: Credit Bureau A Records (4 partitions)
CREATE OR REPLACE VIEW raw.train_credit_bureau_a_1_0 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_credit_bureau_a_1_0.parquet');

CREATE OR REPLACE VIEW raw.train_credit_bureau_a_1_1 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_credit_bureau_a_1_1.parquet');

CREATE OR REPLACE VIEW raw.train_credit_bureau_a_1_2 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_credit_bureau_a_1_2.parquet');

CREATE OR REPLACE VIEW raw.train_credit_bureau_a_1_3 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_credit_bureau_a_1_3.parquet');

-- Depth 1: Credit Bureau B Records
CREATE OR REPLACE VIEW raw.train_credit_bureau_b_1 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_credit_bureau_b_1.parquet');

-- Depth 1: Deposit Accounts
CREATE OR REPLACE VIEW raw.train_deposit_1 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_deposit_1.parquet');

-- Depth 1: Debit Cards
CREATE OR REPLACE VIEW raw.train_debitcard_1 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_debitcard_1.parquet');

-- Depth 1: Other Products
CREATE OR REPLACE VIEW raw.train_other_1 AS
SELECT *
FROM read_parquet('/Users/tranthithanhthao/Documents/GitHub/home-credit-risk-product-intelligence-analytics/data/raw/train_other_1.parquet');

-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: MART
-- TABLE: mart.dim_credit_product
-- GRAIN: 1 row per distinct coalesced product/channel combination + Unknown (-1)
-- PK: (product_key)
-- NOTES: All nullable natural-key attributes are coalesced to 'Unknown' so
--        joins never drop applications due to NULL = NULL comparisons.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS mart;

DROP TABLE IF EXISTS mart.dim_credit_product;

CREATE TABLE mart.dim_credit_product (
    product_key                 INTEGER PRIMARY KEY,
    credit_type                 VARCHAR NOT NULL,
    disbursement_type           VARCHAR NOT NULL,
    init_transaction_code       VARCHAR NOT NULL,
    application_process_type    VARCHAR NOT NULL,
    is_cross_sell_flag          VARCHAR NOT NULL,
    is_debit_card_flag          VARCHAR NOT NULL,
    product_category            VARCHAR NOT NULL,
    is_unknown_member           BOOLEAN NOT NULL
);

INSERT INTO mart.dim_credit_product
SELECT
    -1 AS product_key,
    'Unknown' AS credit_type,
    'Unknown' AS disbursement_type,
    'Unknown' AS init_transaction_code,
    'Unknown' AS application_process_type,
    'Unknown' AS is_cross_sell_flag,
    'Unknown' AS is_debit_card_flag,
    'Unknown' AS product_category,
    TRUE AS is_unknown_member;

INSERT INTO mart.dim_credit_product
WITH distinct_products AS (
    SELECT DISTINCT
        COALESCE(credit_type, 'Unknown') AS credit_type,
        COALESCE(disbursement_type, 'Unknown') AS disbursement_type,
        COALESCE(init_transaction_code, 'Unknown') AS init_transaction_code,
        COALESCE(application_process_type, 'Unknown') AS application_process_type,
        COALESCE(CAST(is_cross_sell AS VARCHAR), 'Unknown') AS is_cross_sell_flag,
        COALESCE(CAST(is_debit_card AS VARCHAR), 'Unknown') AS is_debit_card_flag
    FROM core.application_static
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY
            credit_type,
            disbursement_type,
            init_transaction_code,
            application_process_type,
            is_cross_sell_flag,
            is_debit_card_flag
    )::INTEGER AS product_key,
    credit_type,
    disbursement_type,
    init_transaction_code,
    application_process_type,
    is_cross_sell_flag,
    is_debit_card_flag,
    CASE credit_type
        WHEN 'COL' THEN 'Consumer POS Loan'
        WHEN 'CAL' THEN 'Cash Loan'
        WHEN 'REL' THEN 'Revolving Credit'
        ELSE 'Unknown'
    END AS product_category,
    FALSE AS is_unknown_member
FROM distinct_products;

-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: MART
-- TABLE: mart.dim_date
-- GRAIN: 1 row per calendar day (2019-01-01 to 2020-10-05; 644 days)
-- PK: (date_key)
-- NOTES: Competition WEEK_NUM (0..91) maps 1:1 to 7-day buckets starting
--        2019-01-01. Month 202010 has 5 days only (is_partial_month_flag = TRUE).
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS mart;

DROP TABLE IF EXISTS mart.dim_date;

CREATE TABLE mart.dim_date (
    date_key                DATE PRIMARY KEY,
    year                    INTEGER NOT NULL,
    quarter                 INTEGER NOT NULL,
    year_quarter            VARCHAR NOT NULL,
    month_num               INTEGER NOT NULL,
    month_name              VARCHAR NOT NULL,
    month_short             VARCHAR NOT NULL,
    decision_month          INTEGER NOT NULL,
    year_month_label        VARCHAR NOT NULL,
    week_num                INTEGER NOT NULL,
    week_start_date         DATE NOT NULL,
    week_end_date           DATE NOT NULL,
    day_of_week_num         INTEGER NOT NULL,
    day_name                VARCHAR NOT NULL,
    is_weekend              BOOLEAN NOT NULL,
    is_partial_month_flag   BOOLEAN NOT NULL
);

INSERT INTO mart.dim_date
WITH dates AS (
    SELECT CAST(gs AS DATE) AS d
    FROM GENERATE_SERIES(DATE '2019-01-01', DATE '2020-10-05', INTERVAL 1 DAY) AS t(gs)
),
enriched AS (
    SELECT
        d AS date_key,
        EXTRACT(YEAR FROM d)::INTEGER AS year,
        EXTRACT(QUARTER FROM d)::INTEGER AS quarter,
        CAST(EXTRACT(YEAR FROM d) AS VARCHAR) || '-Q' || CAST(EXTRACT(QUARTER FROM d) AS VARCHAR) AS year_quarter,
        EXTRACT(MONTH FROM d)::INTEGER AS month_num,
        strftime(d, '%B') AS month_name,
        strftime(d, '%b') AS month_short,
        CAST(strftime(d, '%Y%m') AS INTEGER) AS decision_month,
        strftime(d, '%Y-%m') AS year_month_label,
        FLOOR(DATE_DIFF('day', DATE '2019-01-01', d) / 7.0)::INTEGER AS week_num,
        EXTRACT(ISODOW FROM d)::INTEGER AS day_of_week_num,
        strftime(d, '%A') AS day_name
    FROM dates
)
SELECT
    date_key,
    year,
    quarter,
    year_quarter,
    month_num,
    month_name,
    month_short,
    decision_month,
    year_month_label,
    week_num,
    (DATE '2019-01-01' + (week_num * 7) * INTERVAL 1 DAY)::DATE AS week_start_date,
    LEAST((DATE '2019-01-01' + (week_num * 7 + 6) * INTERVAL 1 DAY)::DATE, DATE '2020-10-05') AS week_end_date,
    day_of_week_num,
    day_name,
    (day_of_week_num IN (6, 7)) AS is_weekend,
    (decision_month = 202010) AS is_partial_month_flag
FROM enriched
ORDER BY date_key;

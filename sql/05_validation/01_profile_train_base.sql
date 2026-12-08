
-- ============================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE
-- PHASE 2: DATA QUALITY ASSESSMENT
-- SOURCE: raw.train_base
-- GRAIN: One row per application (to be validated)
-- ============================================================


-- 1. Dataset overview
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT case_id) AS unique_applications,
    COUNT(*) - COUNT(DISTINCT case_id) AS duplicate_records
FROM raw.train_base;


-- 2. Missing values
SELECT
    COUNT(*) FILTER (WHERE case_id IS NULL) AS missing_case_id,
    COUNT(*) FILTER (WHERE date_decision IS NULL) AS missing_date,
    COUNT(*) FILTER (WHERE MONTH IS NULL) AS missing_month,
    COUNT(*) FILTER (WHERE WEEK_NUM IS NULL) AS missing_week,
    COUNT(*) FILTER (WHERE target IS NULL) AS missing_target
FROM raw.train_base;


-- 3. Target distribution
SELECT
    target,
    COUNT(*) AS application_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM raw.train_base
GROUP BY target
ORDER BY target;


-- 4. Date range
SELECT
    MIN(TRY_CAST(date_decision AS DATE)) AS first_date,
    MAX(TRY_CAST(date_decision AS DATE)) AS last_date,
    COUNT(*) FILTER (
        WHERE TRY_CAST(date_decision AS DATE) IS NULL
    ) AS invalid_dates
FROM raw.train_base;


-- 5. Validate MONTH against decision date
SELECT
    COUNT(*) FILTER (
        WHERE CAST(
            strftime(
                TRY_CAST(date_decision AS DATE),
                '%Y%m'
            ) AS BIGINT
        ) <> MONTH
    ) AS inconsistent_months
FROM raw.train_base;


-- 6. Weekly application distribution
SELECT
    WEEK_NUM,
    COUNT(*) AS application_count
FROM raw.train_base
GROUP BY WEEK_NUM
ORDER BY WEEK_NUM;


-- 7. Check unexpected target values
SELECT
    target,
    COUNT(*) AS record_count
FROM raw.train_base
WHERE target NOT IN (0, 1)
   OR target IS NULL
GROUP BY target
ORDER BY target;

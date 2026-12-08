-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: MART
-- TABLE: mart.dim_risk_profile
-- GRAIN: 1 row per distinct historical risk-profile combination + Unknown (-1)
-- PK: (risk_profile_key)
-- NOTES: All attributes reflect pre-decision historical state. Note that Home
--        Credit competition dates carry a verified +/-14-day anonymization jitter
--        relative to date_decision (max observed positive delta = 14 days).
--        Missing CB summary records (26,183 apps, 95.06% in Jan-Feb 2019) are
--        modeled explicitly as 'No CB Summary'.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS mart;

DROP TABLE IF EXISTS mart.dim_risk_profile;

CREATE TABLE mart.dim_risk_profile (
    risk_profile_key            INTEGER PRIMARY KEY,
    cb_summary_status           VARCHAR NOT NULL,
    hc_dpd_tier                 VARCHAR NOT NULL,
    hc_dpd_tier_sort            INTEGER NOT NULL,
    last_prev_app_status        VARCHAR NOT NULL,
    last_prev_app_status_label  VARCHAR NOT NULL,
    recent_reject_flag          VARCHAR NOT NULL,
    recent_reject_sort          INTEGER NOT NULL,
    is_unknown_member           BOOLEAN NOT NULL
);

INSERT INTO mart.dim_risk_profile
SELECT
    -1 AS risk_profile_key,
    'Unknown' AS cb_summary_status,
    'Unknown' AS hc_dpd_tier,
    99 AS hc_dpd_tier_sort,
    'Unknown' AS last_prev_app_status,
    'Unknown' AS last_prev_app_status_label,
    'Unknown' AS recent_reject_flag,
    99 AS recent_reject_sort,
    TRUE AS is_unknown_member;

INSERT INTO mart.dim_risk_profile
WITH risk_attrs AS (
    SELECT
        CASE WHEN cb.case_id IS NULL THEN 'No CB Summary' ELSE 'CB Summary Matched' END AS cb_summary_status,
        CASE
            WHEN s.max_dpd_tolerance IS NULL THEN 'No Prior HC DPD'
            WHEN s.max_dpd_tolerance = 0 THEN '0 DPD'
            WHEN s.max_dpd_tolerance <= 30 THEN '1-30 DPD'
            ELSE '> 30 DPD'
        END AS hc_dpd_tier,
        COALESCE(s.last_prev_app_status, 'No Prior HC App') AS last_prev_app_status,
        CASE
            WHEN s.num_rejects_9m IS NULL THEN 'Unknown'
            WHEN s.num_rejects_9m > 0 THEN 'Prior Rejects (9m)'
            ELSE 'No Rejects (9m)'
        END AS recent_reject_flag
    FROM core.application a
    JOIN core.application_static s USING (case_id)
    LEFT JOIN core.application_cb_summary cb USING (case_id)
),
distinct_profiles AS (
    SELECT DISTINCT
        cb_summary_status,
        hc_dpd_tier,
        last_prev_app_status,
        recent_reject_flag
    FROM risk_attrs
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY
            cb_summary_status,
            hc_dpd_tier,
            last_prev_app_status,
            recent_reject_flag
    )::INTEGER AS risk_profile_key,
    cb_summary_status,
    hc_dpd_tier,
    CASE hc_dpd_tier
        WHEN 'No Prior HC DPD' THEN 1
        WHEN '0 DPD' THEN 2
        WHEN '1-30 DPD' THEN 3
        WHEN '> 30 DPD' THEN 4
        ELSE 99
    END AS hc_dpd_tier_sort,
    last_prev_app_status,
    CASE last_prev_app_status
        WHEN 'A' THEN 'A - Approved & Active'
        WHEN 'K' THEN 'K - Approved & Closed'
        WHEN 'D' THEN 'D - Denied / Cancelled'
        WHEN 'T' THEN 'T - Terminated'
        WHEN 'N' THEN 'N - Approved, Not Activated'
        WHEN 'No Prior HC App' THEN 'No Prior HC App'
        ELSE last_prev_app_status || ' - Other'
    END AS last_prev_app_status_label,
    recent_reject_flag,
    CASE recent_reject_flag
        WHEN 'No Rejects (9m)' THEN 1
        WHEN 'Prior Rejects (9m)' THEN 2
        ELSE 99
    END AS recent_reject_sort,
    FALSE AS is_unknown_member
FROM distinct_profiles;

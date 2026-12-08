-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: MART
-- TABLE: mart.dim_applicant_segment
-- GRAIN: 1 row per distinct primary-applicant demographic/income segment + Unknown (-1)
-- PK: (applicant_segment_key)
-- NOTES: Derived strictly from primary applicant (core.person.is_primary_applicant = TRUE).
--        Income bands align to observed quantiles (p25=36k, p50=50k, p75=70k, p90=100k, cap=200k).
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS mart;

DROP TABLE IF EXISTS mart.dim_applicant_segment;

CREATE TABLE mart.dim_applicant_segment (
    applicant_segment_key   INTEGER PRIMARY KEY,
    sex                     VARCHAR NOT NULL,
    age_band                VARCHAR NOT NULL,
    age_band_sort           INTEGER NOT NULL,
    income_band             VARCHAR NOT NULL,
    income_band_sort        INTEGER NOT NULL,
    income_type             VARCHAR NOT NULL,
    employment_length_band  VARCHAR NOT NULL,
    employment_length_sort  INTEGER NOT NULL,
    family_state            VARCHAR NOT NULL,
    is_unknown_member       BOOLEAN NOT NULL
);

INSERT INTO mart.dim_applicant_segment
SELECT
    -1 AS applicant_segment_key,
    'Unknown' AS sex,
    'Unknown' AS age_band,
    99 AS age_band_sort,
    'Unknown' AS income_band,
    99 AS income_band_sort,
    'Unknown' AS income_type,
    'Unknown' AS employment_length_band,
    99 AS employment_length_sort,
    'Unknown' AS family_state,
    TRUE AS is_unknown_member;

INSERT INTO mart.dim_applicant_segment
WITH primary_applicants AS (
    SELECT
        COALESCE(p.sex, 'Unknown') AS sex,
        CASE
            WHEN p.birth_date IS NULL THEN 'Unknown'
            WHEN DATE_DIFF('year', p.birth_date, a.date_decision) < 26 THEN '20-25'
            WHEN DATE_DIFF('year', p.birth_date, a.date_decision) < 36 THEN '26-35'
            WHEN DATE_DIFF('year', p.birth_date, a.date_decision) < 46 THEN '36-45'
            WHEN DATE_DIFF('year', p.birth_date, a.date_decision) < 56 THEN '46-55'
            ELSE '56-76'
        END AS age_band,
        CASE
            WHEN p.main_occupation_income IS NULL THEN 'Unknown'
            WHEN p.main_occupation_income <= 0 THEN '<= 0 / Unspecified'
            WHEN p.main_occupation_income <= 25000 THEN '1 - 25,000'
            WHEN p.main_occupation_income <= 45000 THEN '25,001 - 45,000'
            WHEN p.main_occupation_income <= 70000 THEN '45,001 - 70,000'
            WHEN p.main_occupation_income <= 100000 THEN '70,001 - 100,000'
            ELSE '> 100,000'
        END AS income_band,
        COALESCE(p.income_type, 'Unknown') AS income_type,
        COALESCE(p.employment_length_band, 'Unknown') AS employment_length_band,
        COALESCE(p.family_state, 'Unknown') AS family_state
    FROM core.application a
    LEFT JOIN core.person p
        ON a.case_id = p.case_id
       AND p.is_primary_applicant = TRUE
),
distinct_segments AS (
    SELECT DISTINCT
        sex,
        age_band,
        income_band,
        income_type,
        employment_length_band,
        family_state
    FROM primary_applicants
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY
            sex,
            age_band,
            income_band,
            income_type,
            employment_length_band,
            family_state
    )::INTEGER AS applicant_segment_key,
    sex,
    age_band,
    CASE age_band
        WHEN '20-25' THEN 1
        WHEN '26-35' THEN 2
        WHEN '36-45' THEN 3
        WHEN '46-55' THEN 4
        WHEN '56-76' THEN 5
        ELSE 99
    END AS age_band_sort,
    income_band,
    CASE income_band
        WHEN '<= 0 / Unspecified' THEN 1
        WHEN '1 - 25,000' THEN 2
        WHEN '25,001 - 45,000' THEN 3
        WHEN '45,001 - 70,000' THEN 4
        WHEN '70,001 - 100,000' THEN 5
        WHEN '> 100,000' THEN 6
        ELSE 99
    END AS income_band_sort,
    income_type,
    employment_length_band,
    CASE employment_length_band
        WHEN 'LESS_ONE' THEN 1
        WHEN 'MORE_ONE' THEN 2
        WHEN 'MORE_FIVE' THEN 3
        ELSE 99
    END AS employment_length_sort,
    family_state,
    FALSE AS is_unknown_member
FROM distinct_segments;

-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: STAGING
-- VIEW: staging.stg_static_cb_0
-- Grain: 1 row per application with external CB match (case_id).
-- Cleaning rules:
--   1. Normalize column names to lowercase snake_case.
--   2. Cast date strings (*D, date_decision) via TRY_CAST(... AS DATE).
--   3. Convert masked missing sentinel 'a55475b1' in *M columns and blanks to NULL.
--   4. Consolidate partitioned raw views without altering source grain.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS staging;

CREATE OR REPLACE VIEW staging.stg_static_cb_0 AS
    SELECT
        CAST(case_id AS BIGINT) AS case_id,
        TRY_CAST(assignmentdate_238D AS DATE) AS assignmentdate_238d,
        TRY_CAST(assignmentdate_4527235D AS DATE) AS assignmentdate_4527235d,
        TRY_CAST(assignmentdate_4955616D AS DATE) AS assignmentdate_4955616d,
        TRY_CAST(birthdate_574D AS DATE) AS birthdate_574d,
        contractssum_5085716L AS contractssum_5085716l,
        TRY_CAST(dateofbirth_337D AS DATE) AS dateofbirth_337d,
        TRY_CAST(dateofbirth_342D AS DATE) AS dateofbirth_342d,
        days120_123L AS days120_123l,
        days180_256L AS days180_256l,
        days30_165L AS days30_165l,
        days360_512L AS days360_512l,
        days90_310L AS days90_310l,
        NULLIF(NULLIF(TRIM(description_5085714M), ''), 'a55475b1') AS description_5085714m,
        NULLIF(NULLIF(TRIM(education_1103M), ''), 'a55475b1') AS education_1103m,
        NULLIF(NULLIF(TRIM(education_88M), ''), 'a55475b1') AS education_88m,
        firstquarter_103L AS firstquarter_103l,
        for3years_128L AS for3years_128l,
        for3years_504L AS for3years_504l,
        for3years_584L AS for3years_584l,
        formonth_118L AS formonth_118l,
        formonth_206L AS formonth_206l,
        formonth_535L AS formonth_535l,
        forquarter_1017L AS forquarter_1017l,
        forquarter_462L AS forquarter_462l,
        forquarter_634L AS forquarter_634l,
        fortoday_1092L AS fortoday_1092l,
        forweek_1077L AS forweek_1077l,
        forweek_528L AS forweek_528l,
        forweek_601L AS forweek_601l,
        foryear_618L AS foryear_618l,
        foryear_818L AS foryear_818l,
        foryear_850L AS foryear_850l,
        fourthquarter_440L AS fourthquarter_440l,
        NULLIF(NULLIF(TRIM(maritalst_385M), ''), 'a55475b1') AS maritalst_385m,
        NULLIF(NULLIF(TRIM(maritalst_893M), ''), 'a55475b1') AS maritalst_893m,
        numberofqueries_373L AS numberofqueries_373l,
        pmtaverage_3A AS pmtaverage_3a,
        pmtaverage_4527227A AS pmtaverage_4527227a,
        pmtaverage_4955615A AS pmtaverage_4955615a,
        pmtcount_4527229L AS pmtcount_4527229l,
        pmtcount_4955617L AS pmtcount_4955617l,
        pmtcount_693L AS pmtcount_693l,
        pmtscount_423L AS pmtscount_423l,
        pmtssum_45A AS pmtssum_45a,
        NULLIF(TRIM(requesttype_4525192L), '') AS requesttype_4525192l,
        TRY_CAST(responsedate_1012D AS DATE) AS responsedate_1012d,
        TRY_CAST(responsedate_4527233D AS DATE) AS responsedate_4527233d,
        TRY_CAST(responsedate_4917613D AS DATE) AS responsedate_4917613d,
        NULLIF(TRIM(riskassesment_302T), '') AS riskassesment_302t,
        riskassesment_940T AS riskassesment_940t,
        secondquarter_766L AS secondquarter_766l,
        thirdquarter_1082L AS thirdquarter_1082l
    FROM raw.train_static_cb_0;

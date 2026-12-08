-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: STAGING
-- VIEW: staging.stg_credit_bureau_b_1
-- Grain: 1 row per CB-B contract record per application (case_id, num_group1).
-- Cleaning rules:
--   1. Normalize column names to lowercase snake_case.
--   2. Cast date strings (*D, date_decision) via TRY_CAST(... AS DATE).
--   3. Convert masked missing sentinel 'a55475b1' in *M columns and blanks to NULL.
--   4. Consolidate partitioned raw views without altering source grain.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS staging;

CREATE OR REPLACE VIEW staging.stg_credit_bureau_b_1 AS
    SELECT
        CAST(case_id AS BIGINT) AS case_id,
        amount_1115A AS amount_1115a,
        NULLIF(NULLIF(TRIM(classificationofcontr_1114M), ''), 'a55475b1') AS classificationofcontr_1114m,
        TRY_CAST(contractdate_551D AS DATE) AS contractdate_551d,
        TRY_CAST(contractmaturitydate_151D AS DATE) AS contractmaturitydate_151d,
        NULLIF(NULLIF(TRIM(contractst_516M), ''), 'a55475b1') AS contractst_516m,
        NULLIF(NULLIF(TRIM(contracttype_653M), ''), 'a55475b1') AS contracttype_653m,
        credlmt_1052A AS credlmt_1052a,
        credlmt_228A AS credlmt_228a,
        credlmt_3940954A AS credlmt_3940954a,
        NULLIF(NULLIF(TRIM(credor_3940957M), ''), 'a55475b1') AS credor_3940957m,
        credquantity_1099L AS credquantity_1099l,
        credquantity_984L AS credquantity_984l,
        debtpastduevalue_732A AS debtpastduevalue_732a,
        debtvalue_227A AS debtvalue_227a,
        dpd_550P AS dpd_550p,
        dpd_733P AS dpd_733p,
        dpdmax_851P AS dpdmax_851p,
        dpdmaxdatemonth_804T AS dpdmaxdatemonth_804t,
        dpdmaxdateyear_742T AS dpdmaxdateyear_742t,
        installmentamount_644A AS installmentamount_644a,
        installmentamount_833A AS installmentamount_833a,
        instlamount_892A AS instlamount_892a,
        interesteffectiverate_369L AS interesteffectiverate_369l,
        interestrateyearly_538L AS interestrateyearly_538l,
        TRY_CAST(lastupdate_260D AS DATE) AS lastupdate_260d,
        maxdebtpduevalodued_3940955A AS maxdebtpduevalodued_3940955a,
        CAST(num_group1 AS BIGINT) AS num_group1,
        numberofinstls_810L AS numberofinstls_810l,
        overdueamountmax_950A AS overdueamountmax_950a,
        overdueamountmaxdatemonth_494T AS overdueamountmaxdatemonth_494t,
        overdueamountmaxdateyear_432T AS overdueamountmaxdateyear_432t,
        NULLIF(TRIM(periodicityofpmts_997L), '') AS periodicityofpmts_997l,
        NULLIF(NULLIF(TRIM(periodicityofpmts_997M), ''), 'a55475b1') AS periodicityofpmts_997m,
        pmtdaysoverdue_1135P AS pmtdaysoverdue_1135p,
        NULLIF(NULLIF(TRIM(pmtmethod_731M), ''), 'a55475b1') AS pmtmethod_731m,
        pmtnumpending_403L AS pmtnumpending_403l,
        NULLIF(NULLIF(TRIM(purposeofcred_722M), ''), 'a55475b1') AS purposeofcred_722m,
        residualamount_1093A AS residualamount_1093a,
        residualamount_127A AS residualamount_127a,
        residualamount_3940956A AS residualamount_3940956a,
        NULLIF(NULLIF(TRIM(subjectrole_326M), ''), 'a55475b1') AS subjectrole_326m,
        NULLIF(NULLIF(TRIM(subjectrole_43M), ''), 'a55475b1') AS subjectrole_43m,
        totalamount_503A AS totalamount_503a,
        totalamount_881A AS totalamount_881a
    FROM raw.train_credit_bureau_b_1;

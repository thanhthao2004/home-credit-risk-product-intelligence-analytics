-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: STAGING
-- VIEW: staging.stg_applprev_1
-- Grain: 1 row per previous application per case_id (case_id, num_group1); consolidates 2 partitions.
-- Cleaning rules:
--   1. Normalize column names to lowercase snake_case.
--   2. Cast date strings (*D, date_decision) via TRY_CAST(... AS DATE).
--   3. Convert masked missing sentinel 'a55475b1' in *M columns and blanks to NULL.
--   4. Consolidate partitioned raw views without altering source grain.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS staging;

CREATE OR REPLACE VIEW staging.stg_applprev_1 AS
    SELECT
        CAST(case_id AS BIGINT) AS case_id,
        actualdpd_943P AS actualdpd_943p,
        annuity_853A AS annuity_853a,
        TRY_CAST(approvaldate_319D AS DATE) AS approvaldate_319d,
        byoccupationinc_3656910L AS byoccupationinc_3656910l,
        NULLIF(NULLIF(TRIM(cancelreason_3545846M), ''), 'a55475b1') AS cancelreason_3545846m,
        childnum_21L AS childnum_21l,
        TRY_CAST(creationdate_885D AS DATE) AS creationdate_885d,
        credacc_actualbalance_314A AS credacc_actualbalance_314a,
        credacc_credlmt_575A AS credacc_credlmt_575a,
        credacc_maxhisbal_375A AS credacc_maxhisbal_375a,
        credacc_minhisbal_90A AS credacc_minhisbal_90a,
        NULLIF(TRIM(credacc_status_367L), '') AS credacc_status_367l,
        credacc_transactions_402L AS credacc_transactions_402l,
        credamount_590A AS credamount_590a,
        NULLIF(TRIM(credtype_587L), '') AS credtype_587l,
        currdebt_94A AS currdebt_94a,
        TRY_CAST(dateactivated_425D AS DATE) AS dateactivated_425d,
        NULLIF(NULLIF(TRIM(district_544M), ''), 'a55475b1') AS district_544m,
        downpmt_134A AS downpmt_134a,
        TRY_CAST(dtlastpmt_581D AS DATE) AS dtlastpmt_581d,
        TRY_CAST(dtlastpmtallstes_3545839D AS DATE) AS dtlastpmtallstes_3545839d,
        NULLIF(NULLIF(TRIM(education_1138M), ''), 'a55475b1') AS education_1138m,
        TRY_CAST(employedfrom_700D AS DATE) AS employedfrom_700d,
        NULLIF(TRIM(familystate_726L), '') AS familystate_726l,
        TRY_CAST(firstnonzeroinstldate_307D AS DATE) AS firstnonzeroinstldate_307d,
        NULLIF(TRIM(inittransactioncode_279L), '') AS inittransactioncode_279l,
        isbidproduct_390L AS isbidproduct_390l,
        isdebitcard_527L AS isdebitcard_527l,
        mainoccupationinc_437A AS mainoccupationinc_437a,
        maxdpdtolerance_577P AS maxdpdtolerance_577p,
        CAST(num_group1 AS BIGINT) AS num_group1,
        outstandingdebt_522A AS outstandingdebt_522a,
        pmtnum_8L AS pmtnum_8l,
        NULLIF(NULLIF(TRIM(postype_4733339M), ''), 'a55475b1') AS postype_4733339m,
        NULLIF(NULLIF(TRIM(profession_152M), ''), 'a55475b1') AS profession_152m,
        NULLIF(NULLIF(TRIM(rejectreason_755M), ''), 'a55475b1') AS rejectreason_755m,
        NULLIF(NULLIF(TRIM(rejectreasonclient_4145042M), ''), 'a55475b1') AS rejectreasonclient_4145042m,
        revolvingaccount_394A AS revolvingaccount_394a,
        NULLIF(TRIM(status_219L), '') AS status_219l,
        tenor_203L AS tenor_203l,
        '0' AS source_partition
    FROM raw.train_applprev_1_0
    UNION ALL
    SELECT
        CAST(case_id AS BIGINT) AS case_id,
        actualdpd_943P AS actualdpd_943p,
        annuity_853A AS annuity_853a,
        TRY_CAST(approvaldate_319D AS DATE) AS approvaldate_319d,
        byoccupationinc_3656910L AS byoccupationinc_3656910l,
        NULLIF(NULLIF(TRIM(cancelreason_3545846M), ''), 'a55475b1') AS cancelreason_3545846m,
        childnum_21L AS childnum_21l,
        TRY_CAST(creationdate_885D AS DATE) AS creationdate_885d,
        credacc_actualbalance_314A AS credacc_actualbalance_314a,
        credacc_credlmt_575A AS credacc_credlmt_575a,
        credacc_maxhisbal_375A AS credacc_maxhisbal_375a,
        credacc_minhisbal_90A AS credacc_minhisbal_90a,
        NULLIF(TRIM(credacc_status_367L), '') AS credacc_status_367l,
        credacc_transactions_402L AS credacc_transactions_402l,
        credamount_590A AS credamount_590a,
        NULLIF(TRIM(credtype_587L), '') AS credtype_587l,
        currdebt_94A AS currdebt_94a,
        TRY_CAST(dateactivated_425D AS DATE) AS dateactivated_425d,
        NULLIF(NULLIF(TRIM(district_544M), ''), 'a55475b1') AS district_544m,
        downpmt_134A AS downpmt_134a,
        TRY_CAST(dtlastpmt_581D AS DATE) AS dtlastpmt_581d,
        TRY_CAST(dtlastpmtallstes_3545839D AS DATE) AS dtlastpmtallstes_3545839d,
        NULLIF(NULLIF(TRIM(education_1138M), ''), 'a55475b1') AS education_1138m,
        TRY_CAST(employedfrom_700D AS DATE) AS employedfrom_700d,
        NULLIF(TRIM(familystate_726L), '') AS familystate_726l,
        TRY_CAST(firstnonzeroinstldate_307D AS DATE) AS firstnonzeroinstldate_307d,
        NULLIF(TRIM(inittransactioncode_279L), '') AS inittransactioncode_279l,
        isbidproduct_390L AS isbidproduct_390l,
        isdebitcard_527L AS isdebitcard_527l,
        mainoccupationinc_437A AS mainoccupationinc_437a,
        maxdpdtolerance_577P AS maxdpdtolerance_577p,
        CAST(num_group1 AS BIGINT) AS num_group1,
        outstandingdebt_522A AS outstandingdebt_522a,
        pmtnum_8L AS pmtnum_8l,
        NULLIF(NULLIF(TRIM(postype_4733339M), ''), 'a55475b1') AS postype_4733339m,
        NULLIF(NULLIF(TRIM(profession_152M), ''), 'a55475b1') AS profession_152m,
        NULLIF(NULLIF(TRIM(rejectreason_755M), ''), 'a55475b1') AS rejectreason_755m,
        NULLIF(NULLIF(TRIM(rejectreasonclient_4145042M), ''), 'a55475b1') AS rejectreasonclient_4145042m,
        revolvingaccount_394A AS revolvingaccount_394a,
        NULLIF(TRIM(status_219L), '') AS status_219l,
        tenor_203L AS tenor_203l,
        '1' AS source_partition
    FROM raw.train_applprev_1_1;

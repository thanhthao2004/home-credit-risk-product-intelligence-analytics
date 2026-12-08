-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: STAGING
-- VIEW: staging.stg_person_1
-- Grain: 1 row per person/role entry per application (case_id, num_group1).
-- Cleaning rules:
--   1. Normalize column names to lowercase snake_case.
--   2. Cast date strings (*D, date_decision) via TRY_CAST(... AS DATE).
--   3. Convert masked missing sentinel 'a55475b1' in *M columns and blanks to NULL.
--   4. Consolidate partitioned raw views without altering source grain.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS staging;

CREATE OR REPLACE VIEW staging.stg_person_1 AS
    SELECT
        CAST(case_id AS BIGINT) AS case_id,
        TRY_CAST(birth_259D AS DATE) AS birth_259d,
        TRY_CAST(birthdate_87D AS DATE) AS birthdate_87d,
        childnum_185L AS childnum_185l,
        NULLIF(NULLIF(TRIM(contaddr_district_15M), ''), 'a55475b1') AS contaddr_district_15m,
        contaddr_matchlist_1032L AS contaddr_matchlist_1032l,
        contaddr_smempladdr_334L AS contaddr_smempladdr_334l,
        NULLIF(NULLIF(TRIM(contaddr_zipcode_807M), ''), 'a55475b1') AS contaddr_zipcode_807m,
        NULLIF(NULLIF(TRIM(education_927M), ''), 'a55475b1') AS education_927m,
        TRY_CAST(empl_employedfrom_271D AS DATE) AS empl_employedfrom_271d,
        NULLIF(TRIM(empl_employedtotal_800L), '') AS empl_employedtotal_800l,
        NULLIF(TRIM(empl_industry_691L), '') AS empl_industry_691l,
        NULLIF(NULLIF(TRIM(empladdr_district_926M), ''), 'a55475b1') AS empladdr_district_926m,
        NULLIF(NULLIF(TRIM(empladdr_zipcode_114M), ''), 'a55475b1') AS empladdr_zipcode_114m,
        NULLIF(TRIM(familystate_447L), '') AS familystate_447l,
        NULLIF(TRIM(gender_992L), '') AS gender_992l,
        NULLIF(TRIM(housetype_905L), '') AS housetype_905l,
        NULLIF(TRIM(housingtype_772L), '') AS housingtype_772l,
        NULLIF(TRIM(incometype_1044T), '') AS incometype_1044t,
        isreference_387L AS isreference_387l,
        NULLIF(NULLIF(TRIM(language1_981M), ''), 'a55475b1') AS language1_981m,
        mainoccupationinc_384A AS mainoccupationinc_384a,
        NULLIF(TRIM(maritalst_703L), '') AS maritalst_703l,
        CAST(num_group1 AS BIGINT) AS num_group1,
        personindex_1023L AS personindex_1023l,
        persontype_1072L AS persontype_1072l,
        persontype_792L AS persontype_792l,
        NULLIF(NULLIF(TRIM(registaddr_district_1083M), ''), 'a55475b1') AS registaddr_district_1083m,
        NULLIF(NULLIF(TRIM(registaddr_zipcode_184M), ''), 'a55475b1') AS registaddr_zipcode_184m,
        NULLIF(TRIM(relationshiptoclient_415T), '') AS relationshiptoclient_415t,
        NULLIF(TRIM(relationshiptoclient_642T), '') AS relationshiptoclient_642t,
        remitter_829L AS remitter_829l,
        NULLIF(TRIM(role_1084L), '') AS role_1084l,
        NULLIF(TRIM(role_993L), '') AS role_993l,
        safeguarantyflag_411L AS safeguarantyflag_411l,
        NULLIF(TRIM(sex_738L), '') AS sex_738l,
        NULLIF(TRIM(type_25L), '') AS type_25l
    FROM raw.train_person_1;

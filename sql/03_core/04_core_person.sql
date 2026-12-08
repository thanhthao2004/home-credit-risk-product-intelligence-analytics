-- ============================================================================
-- HOME CREDIT RISK & PRODUCT INTELLIGENCE PLATFORM
-- LAYER: CORE
-- TABLE: core.person
-- GRAIN: 1 row per person/contact/role entry per application (case_id, num_group1)
--        Note: num_group1 = 0 is the primary applicant (100% of applications).
-- PK: (case_id, num_group1) | FK: (case_id) -> core.application(case_id)
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS core;

DROP TABLE IF EXISTS core.person;

CREATE TABLE core.person (
    case_id                     BIGINT NOT NULL,
    num_group1                  BIGINT NOT NULL,
    is_primary_applicant        BOOLEAN NOT NULL,
    person_index                DOUBLE,
    person_type_code            DOUBLE,
    role_code                   VARCHAR,
    contact_type_code           VARCHAR,
    is_reference                BOOLEAN,
    relationship_to_client      VARCHAR,
    is_remitter                 BOOLEAN,
    birth_date                  DATE,
    alt_birth_date              DATE,
    sex                         VARCHAR,
    education_code              VARCHAR,
    family_state                VARCHAR,
    housing_type                VARCHAR,
    language_code               VARCHAR,
    income_type                 VARCHAR,
    main_occupation_income      DOUBLE,
    employed_from_date          DATE,
    employment_length_band      VARCHAR,
    employment_industry         VARCHAR,
    regist_district_code        VARCHAR,
    contact_district_code       VARCHAR,
    empl_district_code          VARCHAR,
    contact_same_as_empl_addr   BOOLEAN,
    safeguard_guaranty_flag     BOOLEAN,
    child_count                 DOUBLE,
    PRIMARY KEY (case_id, num_group1),
    FOREIGN KEY (case_id) REFERENCES core.application(case_id)
);

INSERT INTO core.person
SELECT
    case_id,
    num_group1,
    (num_group1 = 0) AS is_primary_applicant,
    personindex_1023l,
    persontype_1072l,
    role_1084l,
    type_25l,
    isreference_387l,
    COALESCE(relationshiptoclient_415t, relationshiptoclient_642t),
    remitter_829l,
    birth_259d,
    birthdate_87d,
    COALESCE(sex_738l, gender_992l),
    education_927m,
    COALESCE(familystate_447l, maritalst_703l),
    COALESCE(housingtype_772l, housetype_905l),
    language1_981m,
    incometype_1044t,
    mainoccupationinc_384a,
    empl_employedfrom_271d,
    empl_employedtotal_800l,
    empl_industry_691l,
    registaddr_district_1083m,
    contaddr_district_15m,
    empladdr_district_926m,
    contaddr_smempladdr_334l,
    safeguarantyflag_411l,
    childnum_185l
FROM staging.stg_person_1;

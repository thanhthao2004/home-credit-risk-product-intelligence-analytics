# CORE Relational Data Dictionary

**Database:** `database/home_credit.duckdb` (`core` schema)
**Total Tables:** 10 | **Cleaning Rules Applied in `staging`:** Date strings cast via `TRY_CAST(... AS DATE)`, masked missing sentinel `'a55475b1'` converted to `NULL`, partitions unioned cleanly.

## `core.application`
- **Grain:** 1 row per credit application
- **Primary Key:** `case_id` | **Source:** `staging.stg_base` | **Rows:** `1,526,659`

| Column | Type | Nullable | Source Expression | Description |
|---|---|---|---|---|
| `case_id` | `BIGINT` | NO | `case_id` | Unique credit application identifier (PK/FK). |
| `date_decision` | `DATE` | NO | `date_decision` | Loan decision date (YYYY-MM-DD). |
| `decision_month` | `INTEGER` | NO | `month_id AS decision_month` | Decision year-month (YYYYMM). |
| `decision_year` | `INTEGER` | NO | `EXTRACT(YEAR FROM date_decision)::INTEGER AS decision_year` | Calendar year extracted from date_decision. |
| `decision_quarter` | `INTEGER` | NO | `EXTRACT(QUARTER FROM date_decision)::INTEGER AS decision_quarter` | Calendar quarter (1-4) extracted from date_decision. |
| `decision_week_num` | `INTEGER` | NO | `week_num AS decision_week_num` | Competition relative week index. |
| `target` | `SMALLINT` | NO | `target` | Observed binary default label (1 = default, 0 = non-default). |
| `is_default` | `BOOLEAN` | NO | `(target = 1) AS is_default` | Boolean indicator (target = 1). |

## `core.application_static`
- **Grain:** 1 row per credit application (1:1)
- **Primary Key:** `case_id` | **Source:** `staging.stg_static_0` | **Rows:** `1,526,659`

| Column | Type | Nullable | Source Expression | Description |
|---|---|---|---|---|
| `case_id` | `BIGINT` | NO | `case_id` | Unique credit application identifier (PK/FK). |
| `credit_type` | `VARCHAR` | YES | `credtype_322l` | Type of credit. |
| `disbursement_type` | `VARCHAR` | YES | `disbursementtype_67l` | Type of disbursement. |
| `init_transaction_code` | `VARCHAR` | YES | `inittransactioncode_186l` | Transaction type of the initial credit transaction. |
| `bank_account_type` | `VARCHAR` | YES | `bankacctype_710l` | Type of applicant's bank account. |
| `card_type` | `VARCHAR` | YES | `cardtype_51l` | Type of credit card. |
| `application_process_type` | `VARCHAR` | YES | `twobodfilling_608l` | Type of application process. |
| `is_cross_sell` | `BOOLEAN` | YES | `isbidproduct_1095l` | Flag indicating if the product is a cross-sell. |
| `is_debit_card` | `BOOLEAN` | YES | `isdebitcard_729l` | Flag indicating if the product is a debit card. |
| `credit_amount` | `DOUBLE` | YES | `credamount_770a` | Loan amount or credit card limit. |
| `disbursed_credit_amount` | `DOUBLE` | YES | `disbursedcredamount_1113a` | Disbursed credit amount after consolidation. |
| `downpayment_amount` | `DOUBLE` | YES | `downpmt_116a` | Amount of downpayment. |
| `monthly_annuity` | `DOUBLE` | YES | `annuity_780a` | Monthly annuity amount. |
| `next_month_annuity` | `DOUBLE` | YES | `annuitynextmonth_57a` | Next month's amount of annuity. |
| `credit_price` | `DOUBLE` | YES | `price_1097a` | Credit price. |
| `effective_interest_rate` | `DOUBLE` | YES | `eir_270l` | Interest rate. |
| `active_interest_rate` | `DOUBLE` | YES | `interestrate_311l` | The interest rate of the active credit contract. |
| `payment_count` | `DOUBLE` | YES | `pmtnum_254l` | Total number of loan payments made by the client. |
| `deferred_months` | `DOUBLE` | YES | `deferredmnthsnum_166l` | Number of deferred months. |
| `primary_income_amount` | `DOUBLE` | YES | `maininc_215a` | Client's primary income amount. |
| `current_debt` | `DOUBLE` | YES | `currdebt_22a` | Current debt amount of the client. |
| `current_debt_credit_type_range` | `DOUBLE` | YES | `currdebtcredtyperange_828a` | Current amount of debt of the applicant. |
| `total_debt` | `DOUBLE` | YES | `totaldebt_9a` | Total amount of debt. |
| `total_settled` | `DOUBLE` | YES | `totalsettled_863a` | Sum of all payments made by the client. |
| `sum_outstanding_total` | `DOUBLE` | YES | `sumoutstandtotal_3546847a` | Sum of total outstanding amount. |
| `max_principal_debt_gt4m` | `DOUBLE` | YES | `maxdebt4_972a` | Maximal principal debt of the client in the history older than 4 months. |
| `avg_outstanding_balance_6m` | `DOUBLE` | YES | `avgoutstandbalancel6m_4187114a` | Average outstanding balance of applicant for the last 6 months. |
| `max_outstanding_balance_12m` | `DOUBLE` | YES | `maxoutstandbalancel12m_4187113a` | Maximum outstanding balance in the last 12 months. |
| `num_active_credits` | `DOUBLE` | YES | `numactivecreds_622l` | Number of active credits. |
| `num_active_revolving_credits` | `DOUBLE` | YES | `numactiverelcontr_750l` | Number of active revolving credits. |
| `num_contracts_3m` | `DOUBLE` | YES | `numcontrs3months_479l` | Number of contracts in last 3 months. |
| `num_rejects_9m` | `DOUBLE` | YES | `numrejects9m_859l` | Number of credit applications that were rejected in the last 9 months. |
| `applications_30d` | `DOUBLE` | YES | `applications30d_658l` | Number of applications made by the client in the last 30 days. |
| `last_prev_app_status` | `VARCHAR` | YES | `lastst_736l` | Status of the client's previous credit application. |
| `last_application_date` | `DATE` | YES | `lastapplicationdate_877d` | Date of previous customer's application. |
| `last_approval_date` | `DATE` | YES | `lastapprdate_640d` | Date of approval on client's most recent previous application. |
| `last_approved_credit_amount` | `DOUBLE` | YES | `lastapprcredamount_781a` | Credit amount from the client's last application. |
| `last_rejection_date` | `DATE` | YES | `lastrejectdate_50d` | Date of most recent rejected application by the applicant. |
| `last_rejected_credit_amount` | `DOUBLE` | YES | `lastrejectcredamount_222a` | Credit amount on last rejected application. |
| `last_rejection_reason` | `VARCHAR` | YES | `lastrejectreason_759m` | Reason for rejection on the most recent rejected application. |
| `last_delinquency_date` | `DATE` | YES | `lastdelinqdate_224d` | Date of the last delinquency occurrence. |
| `actual_dpd_tolerance` | `DOUBLE` | YES | `actualdpdtolerance_344p` | DPD of client with tolerance. |
| `max_dpd_tolerance` | `DOUBLE` | YES | `maxdpdtolerance_374p` | Maximum number of days past due (with tolerance). |
| `max_dpd_3m` | `DOUBLE` | YES | `maxdpdlast3m_392p` | Maximum number of days past due in last 3 months. |
| `max_dpd_6m` | `DOUBLE` | YES | `maxdpdlast6m_474p` | Maximum days past due in the last 6 months. |
| `max_dpd_12m` | `DOUBLE` | YES | `maxdpdlast12m_727p` | Maximum days past due in the past 12 months. |
| `max_dpd_24m` | `DOUBLE` | YES | `maxdpdlast24m_143p` | Maximal days past due in the last 24 months. |
| `avg_dbd_dpd_24m` | `DOUBLE` | YES | `avgdbddpdlast24m_3658932p` | Average days past or before due of payment during the last 24 months. |
| `pos_fpd10_last_month` | `DOUBLE` | YES | `posfpd10lastmonth_333p` | Average FPD10 (Share of contracts with first installment past due more than 10 days) from point of sales that processed contract in the previous month. |
| `pos_fpd30_last_month` | `DOUBLE` | YES | `posfpd30lastmonth_3976960p` | Average FPD30 (Share of contracts with first installment past due more than 30 days) from point of sales that processed contract in the previous month. |
| `pos_fstqpd30_last_month` | `DOUBLE` | YES | `posfstqpd30lastmonth_3976962p` | Average FSTPD30 (share of contracts with first, second, or third installment past due more than 30 days) from point of sale that processed contract in the last month. |
| `num_installments` | `DOUBLE` | YES | `numinstls_657l` | Number of instalments. |
| `num_installments_paid` | `DOUBLE` | YES | `numinstlsallpaid_934l` | Number of paid instalments. |
| `num_regular_installments_paid` | `DOUBLE` | YES | `numinstregularpaid_973l` | Number of fully paid regular installments in the client's previous contracts. |
| `num_installments_paid_early` | `DOUBLE` | YES | `numinstpaidearly_338l` | Number of installments paid prior to the due date. |
| `num_installments_paid_late_1d` | `DOUBLE` | YES | `numinstpaidlate1d_3546852l` | Number of instalments paid more than 1 day past their due date. |
| `num_installments_dpd5` | `DOUBLE` | YES | `numinstlswithdpd5_4187116l` | Number of instalments that were overdue by at least 5 days. |
| `num_installments_dpd10` | `DOUBLE` | YES | `numinstlswithdpd10_728l` | Number of instalments that were overdue for 10 or more days. |
| `num_installments_unpaid` | `DOUBLE` | YES | `numinsttopaygr_769l` | Number of unpaid instalments. |
| `pct_installments_paid_early_3d` | `DOUBLE` | YES | `pctinstlsallpaidearl3d_427l` | Percentage of installments paid at least 3 days prior to the due date. |
| `pct_installments_paid_late_1d` | `DOUBLE` | YES | `pctinstlsallpaidlate1d_3546856l` | Percentage of installments that are paid 1 or more days after the due date. |
| `pct_installments_paid_late_10d` | `DOUBLE` | YES | `pctinstlsallpaidlat10d_839l` | Percentage of installments that were paid 10 or more days after the due date. |
| `months_with_payment_24m` | `DOUBLE` | YES | `cntpmts24_3658933l` | Number of months with any incoming payment in last 24 months. |
| `avg_installment_24m` | `DOUBLE` | YES | `avginstallast24m_3658937a` | Average instalments paid by the client over the past 24 months. |
| `avg_payment_12m` | `DOUBLE` | YES | `avgpmtlast12m_4525200a` | Average of payments made by the client in the last 12 months. |
| `apps_same_mobile_cnt` | `DOUBLE` | YES | `applicationscnt_867l` | Number of applications associated with the same mobile phone. |
| `apps_same_phone_cnt` | `DOUBLE` | YES | `applicationscnt_1086l` | Number of applications associated with the same phone number. |
| `persons_same_mobile_cnt` | `DOUBLE` | YES | `mobilephncnt_593l` | Number of persons with the same mobile phone number. |
| `distinct_home_phones_cnt` | `DOUBLE` | YES | `homephncnt_628l` | Number of distinct home phones on client's application. |
| `clients_sharing_mobile_cnt` | `DOUBLE` | YES | `clientscnt_1022l` | Number of clients sharing the same mobile phone. |
| `sellerplaces_same_mobile_cnt` | `DOUBLE` | YES | `sellerplacescnt_216l` | Number of sellerplaces where the same client's mobile phone was used. |
| `source_partition` | `VARCHAR` | NO | `source_partition` | Source Parquet file partition index for lineage. |

## `core.application_cb_summary`
- **Grain:** 1 row per application with CB match (1:0..1)
- **Primary Key:** `case_id` | **Source:** `staging.stg_static_cb_0` | **Rows:** `1,500,476`

| Column | Type | Nullable | Source Expression | Description |
|---|---|---|---|---|
| `case_id` | `BIGINT` | NO | `case_id` | Unique credit application identifier (PK/FK). |
| `cb_birth_date` | `DATE` | YES | `dateofbirth_337d` | Client's date of birth. |
| `cb_education_code` | `VARCHAR` | YES | `education_1103m` | Level of education of the client provided by external source. |
| `cb_marital_status_code` | `VARCHAR` | YES | `maritalst_385m` | Marital status of the client. |
| `cb_description_code` | `VARCHAR` | YES | `description_5085714m` | Categorization of clients by credit bureau. |
| `cb_contracts_sum` | `DOUBLE` | YES | `contractssum_5085716l` | Total sum of values of contracts retrieved from external credit bureau. |
| `cb_queries_30d` | `DOUBLE` | YES | `days30_165l` | Number of credit bureau queries for the last 30 days. |
| `cb_queries_90d` | `DOUBLE` | YES | `days90_310l` | Number of credit bureau queries for the last 90 days. |
| `cb_queries_120d` | `DOUBLE` | YES | `days120_123l` | Number of credit bureau queries for the last 120 days. |
| `cb_queries_180d` | `DOUBLE` | YES | `days180_256l` | Number of credit bureau queries for last 180 days. |
| `cb_queries_360d` | `DOUBLE` | YES | `days360_512l` | Number of Credit Bureau queries for last 360 days. |
| `cb_queries_total` | `DOUBLE` | YES | `numberofqueries_373l` | Number of queries to credit bureau. |
| `cb_results_q1` | `DOUBLE` | YES | `firstquarter_103l` | Number of results obtained from credit bureau in the first quarter. |
| `cb_results_q2` | `DOUBLE` | YES | `secondquarter_766l` | Number of results in second quarter. |
| `cb_results_q3` | `DOUBLE` | YES | `thirdquarter_1082l` | Number of results in third quarter. |
| `cb_results_q4` | `DOUBLE` | YES | `fourthquarter_440l` | Number of results in fourth quarter. |
| `tax_request_type` | `VARCHAR` | YES | `requesttype_4525192l` | Tax authority request type. |
| `tax_deductions_count` | `DOUBLE` | YES | `pmtscount_423l` | Number of tax deduction payments. |
| `tax_deductions_sum` | `DOUBLE` | YES | `pmtssum_45a` | Sum of tax deductions for the client. |
| `tax_response_date` | `DATE` | YES | `responsedate_1012d` | Tax authority's response date. |
| `cb_risk_assessment_band` | `VARCHAR` | YES | `riskassesment_302t` | Estimated probability that the client will default on their credit obligation within the next year. |
| `cb_creditworthiness_score` | `DOUBLE` | YES | `riskassesment_940t` | Estimate of client's creditworthiness. |
| `cb_rejections_3y` | `DOUBLE` | YES | `for3years_128l` | Number of rejected applications in the past 3 years. |
| `cb_cancellations_3y` | `DOUBLE` | YES | `for3years_584l` | Number of cancellations in the last 3 years. |

## `core.person`
- **Grain:** 1 row per person/role per application (num_group1=0 primary)
- **Primary Key:** `(case_id, num_group1)` | **Source:** `staging.stg_person_1` | **Rows:** `2,973,991`

| Column | Type | Nullable | Source Expression | Description |
|---|---|---|---|---|
| `case_id` | `BIGINT` | NO | `case_id` | Unique credit application identifier (PK/FK). |
| `num_group1` | `BIGINT` | NO | `num_group1` | Depth-1 sequence index within application. |
| `is_primary_applicant` | `BOOLEAN` | NO | `(num_group1 = 0) AS is_primary_applicant` | TRUE when num_group1 = 0 (primary applicant). |
| `person_index` | `DOUBLE` | YES | `personindex_1023l` | Order of the person specified on the application form. |
| `person_type_code` | `DOUBLE` | YES | `persontype_1072l` | Person type. |
| `role_code` | `VARCHAR` | YES | `role_1084l` | Type of contact role. |
| `contact_type_code` | `VARCHAR` | YES | `type_25l` | Contact type of a person. |
| `is_reference` | `BOOLEAN` | YES | `isreference_387l` | Flag indicating whether the person is a reference contact. |
| `relationship_to_client` | `VARCHAR` | YES | `COALESCE(relationshiptoclient_415t, relationshiptoclient_642t)` | Relationship to the client. |
| `is_remitter` | `BOOLEAN` | YES | `remitter_829l` | Flag indicating whether the client is a remitter. |
| `birth_date` | `DATE` | YES | `birth_259d` | Date of birth of the person. |
| `alt_birth_date` | `DATE` | YES | `birthdate_87d` | Birth date of the person. |
| `sex` | `VARCHAR` | YES | `COALESCE(sex_738l, gender_992l)` | Gender of the client. |
| `education_code` | `VARCHAR` | YES | `education_927m` | Education level of the person. |
| `family_state` | `VARCHAR` | YES | `COALESCE(familystate_447l, maritalst_703l)` | Family state of the person. |
| `housing_type` | `VARCHAR` | YES | `COALESCE(housingtype_772l, housetype_905l)` | Type of housing of the person. |
| `language_code` | `VARCHAR` | YES | `language1_981m` | The primary language of the person. |
| `income_type` | `VARCHAR` | YES | `incometype_1044t` | Type of income of the person |
| `main_occupation_income` | `DOUBLE` | YES | `mainoccupationinc_384a` | Amount of the main income of the client. |
| `employed_from_date` | `DATE` | YES | `empl_employedfrom_271d` | Start date of employment. |
| `employment_length_band` | `VARCHAR` | YES | `empl_employedtotal_800l` | Employment length of a person. |
| `employment_industry` | `VARCHAR` | YES | `empl_industry_691l` | Employment Industry of the person. |
| `regist_district_code` | `VARCHAR` | YES | `registaddr_district_1083m` | District of person's registered address. |
| `contact_district_code` | `VARCHAR` | YES | `contaddr_district_15m` | Zip code of a contact person's address. |
| `empl_district_code` | `VARCHAR` | YES | `empladdr_district_926m` | District where the employer's address is located. |
| `contact_same_as_empl_addr` | `BOOLEAN` | YES | `contaddr_smempladdr_334l` | Indicates whether the contact address is the same as the employment address. |
| `safeguard_guaranty_flag` | `BOOLEAN` | YES | `safeguarantyflag_411l` | Flag indicating if client is using a flexible product with additional safeguard garanty. |
| `child_count` | `DOUBLE` | YES | `childnum_185l` | Number of children of the applicant. |

## `core.previous_application`
- **Grain:** 1 row per prior Home Credit application
- **Primary Key:** `(case_id, num_group1)` | **Source:** `staging.stg_applprev_1` | **Rows:** `6,525,979`

| Column | Type | Nullable | Source Expression | Description |
|---|---|---|---|---|
| `case_id` | `BIGINT` | NO | `case_id` | Unique credit application identifier (PK/FK). |
| `num_group1` | `BIGINT` | NO | `num_group1` | Depth-1 sequence index within application. |
| `creation_date` | `DATE` | YES | `creationdate_885d` | Date when previous application was created. |
| `approval_date` | `DATE` | YES | `approvaldate_319d` | Approval Date of Previous Application |
| `activation_date` | `DATE` | YES | `dateactivated_425d` | Contract activation date of the applicant's previous application. |
| `first_nonzero_inst_date` | `DATE` | YES | `firstnonzeroinstldate_307d` | Date of first instalment in the previous application. |
| `last_payment_date` | `DATE` | YES | `dtlastpmt_581d` | Date of last payment made by the applicant. |
| `last_payment_all_date` | `DATE` | YES | `dtlastpmtallstes_3545839d` | Date of the applicant's last payment. |
| `status_code` | `VARCHAR` | YES | `status_219l` | Previous application status. |
| `credit_type` | `VARCHAR` | YES | `credtype_587l` | Credit type of previous application. |
| `init_transaction_code` | `VARCHAR` | YES | `inittransactioncode_279l` | Type of the initial transaction made in the previous application of the client. |
| `is_cross_sell` | `BOOLEAN` | YES | `isbidproduct_390l` | Flag for determining if the product is a cross-sell in previous applications. |
| `is_debit_card` | `BOOLEAN` | YES | `isdebitcard_527l` | Previous application flag indicating if product being applied for is a debit card. |
| `credit_amount` | `DOUBLE` | YES | `credamount_590a` | Loan amount or card limit of previous applications. |
| `downpayment_amount` | `DOUBLE` | YES | `downpmt_134a` | Previous application downpayment amount. |
| `monthly_annuity` | `DOUBLE` | YES | `annuity_853a` | Monthly annuity for previous applications. |
| `current_debt` | `DOUBLE` | YES | `currdebt_94a` | Previous application's current debt. |
| `outstanding_debt` | `DOUBLE` | YES | `outstandingdebt_522a` | Amount of outstanding debt on the client's previous application. |
| `credit_card_limit` | `DOUBLE` | YES | `credacc_credlmt_575a` | Credit card credit limit provided for previous applications. |
| `credit_account_status` | `VARCHAR` | YES | `credacc_status_367l` | Account status of previous credit applications. |
| `credit_account_actual_balance` | `DOUBLE` | YES | `credacc_actualbalance_314a` | Actual balance on credit account. |
| `revolving_account_amount` | `DOUBLE` | YES | `revolvingaccount_394a` | Revolving account that was present in the applicant's previous application. |
| `tenor_months` | `DOUBLE` | YES | `tenor_203l` | Number of instalments in the previous application. |
| `payment_count` | `DOUBLE` | YES | `pmtnum_8l` | Number of payments made for the previous application. |
| `actual_dpd` | `DOUBLE` | YES | `actualdpd_943p` | Days Past Due (DPD) of previous contract (actual). |
| `max_dpd_tolerance` | `DOUBLE` | YES | `maxdpdtolerance_577p` | Maximum DPD with tolerance (on previous application/s). |
| `main_occupation_income` | `DOUBLE` | YES | `mainoccupationinc_437a` | Client's main income amount in their previous application. |
| `family_state` | `VARCHAR` | YES | `familystate_726l` | Family State in previous application of applicant. |
| `education_code` | `VARCHAR` | YES | `education_1138m` | Applicant's education level from their previous application. |
| `child_count` | `DOUBLE` | YES | `childnum_21l` | Number of children in the previous application. |
| `reject_reason_code` | `VARCHAR` | YES | `rejectreason_755m` | Reason for previous application rejection. |
| `cancel_reason_code` | `VARCHAR` | YES | `cancelreason_3545846m` | Application cancellation reason. |
| `pos_type_code` | `VARCHAR` | YES | `postype_4733339m` | Type of point of sale. |
| `district_code` | `VARCHAR` | YES | `district_544m` | District of the address used in the previous loan application. |
| `source_partition` | `VARCHAR` | NO | `source_partition` | Source Parquet file partition index for lineage. |

## `core.credit_bureau_a_record`
- **Grain:** 1 row per CB-A indexed record (parallel active/closed slots)
- **Primary Key:** `(case_id, num_group1)` | **Source:** `staging.stg_credit_bureau_a_1` | **Rows:** `15,940,537`

| Column | Type | Nullable | Source Expression | Description |
|---|---|---|---|---|
| `case_id` | `BIGINT` | NO | `case_id` | Unique credit application identifier (PK/FK). |
| `num_group1` | `BIGINT` | NO | `num_group1` | Depth-1 sequence index within application. |
| `refresh_date` | `DATE` | YES | `refreshdate_3813885d` | Date when the credit bureau's public sources have been last updated. |
| `active_contract_status` | `VARCHAR` | YES | `contractst_545m` | Contract status. |
| `active_classification` | `VARCHAR` | YES | `classificationofcontr_13m` | Classificiation of the active contract. |
| `active_purpose` | `VARCHAR` | YES | `purposeofcred_426m` | Purpose of credit for active contract. |
| `active_institution` | `VARCHAR` | YES | `financialinstitution_591m` | Financial institution name of the active contract. |
| `active_subject_role` | `VARCHAR` | YES | `subjectrole_182m` | Subject role in active credit contract. |
| `active_start_date` | `DATE` | YES | `dateofcredstart_739d` | Date of credit start (active slot; note Kaggle feature_definitions.csv mislabels dateofcredstart_739D vs 181D). |
| `active_end_date` | `DATE` | YES | `dateofcredend_289d` | End date of an active credit contract. |
| `active_last_update_date` | `DATE` | YES | `lastupdate_1112d` | Date of last update for an active contract from credit bureau. |
| `active_total_amount` | `DOUBLE` | YES | `totalamount_996a` | Total amount of active contracts in the credit bureau. |
| `active_credit_limit` | `DOUBLE` | YES | `credlmt_935a` | Credit limit for active loan. |
| `active_outstanding_amount` | `DOUBLE` | YES | `outstandingamount_362a` | Active contract's outstanding amount. |
| `active_overdue_amount` | `DOUBLE` | YES | `overdueamount_659a` | Past due amount for active contract. |
| `active_overdue_amount_max` | `DOUBLE` | YES | `overdueamountmax_155a` | Maximal past due amount for active contract. |
| `active_residual_amount` | `DOUBLE` | YES | `residualamount_856a` | Residual amount for the active contract. |
| `active_monthly_installment` | `DOUBLE` | YES | `monthlyinstlamount_332a` | Monthly instalment amount for active contract. |
| `active_installment_amount` | `DOUBLE` | YES | `instlamount_768a` | Instalment amount for the active contract in credit bureau. |
| `active_dpd_max` | `DOUBLE` | YES | `dpdmax_139p` | Maximal days past due for active contract. |
| `active_num_installments` | `DOUBLE` | YES | `numberofinstls_320l` | Number of instalments of the active contract. |
| `active_num_outstand_instls` | `DOUBLE` | YES | `numberofoutstandinstls_59l` | Number of outstanding instalments for the active contracts. |
| `active_num_overdue_instls` | `DOUBLE` | YES | `numberofoverdueinstls_725l` | Maximum number of past due instalments for an active contract. |
| `active_nominal_rate` | `DOUBLE` | YES | `nominalrate_281l` | Interest rate of the active contract. |
| `active_effective_rate` | `DOUBLE` | YES | `annualeffectiverate_63l` | Interest rate for the active contracts. |
| `active_prolongation_count` | `DOUBLE` | YES | `prolongationcount_599l` | Count of active contract prolongations. |
| `closed_contract_status` | `VARCHAR` | YES | `contractst_964m` | Contract status of terminated credit contract. |
| `closed_classification` | `VARCHAR` | YES | `classificationofcontr_400m` | Classificiation of the closed contract. |
| `closed_purpose` | `VARCHAR` | YES | `purposeofcred_874m` | Purpose of credit on a closed contract. |
| `closed_institution` | `VARCHAR` | YES | `financialinstitution_382m` | Name of financial institution that is linked to a closed contract. |
| `closed_subject_role` | `VARCHAR` | YES | `subjectrole_93m` | Subject role in closed credit contract. |
| `closed_start_date` | `DATE` | YES | `dateofcredstart_181d` | Date of credit start/closure (closed slot; dateofcredstart_181D). |
| `closed_end_date` | `DATE` | YES | `dateofcredend_353d` | End date of a closed credit contract. |
| `closed_real_repayment_date` | `DATE` | YES | `dateofrealrepmt_138d` | Date of credit's closure (contract termination date). |
| `closed_last_update_date` | `DATE` | YES | `lastupdate_388d` | Date of last update for a closed contract in the credit bureau. |
| `closed_total_amount` | `DOUBLE` | YES | `totalamount_6a` | Total amount of closed contracts. |
| `closed_credit_limit` | `DOUBLE` | YES | `credlmt_230a` | Credit limit of the closed credit contracts from credit bureau. |
| `closed_outstanding_amount` | `DOUBLE` | YES | `outstandingamount_354a` | Outstanding amount for closed credit contract in credit bureau. |
| `closed_overdue_amount` | `DOUBLE` | YES | `overdueamount_31a` | Past due amount for a closed contract. |
| `closed_overdue_amount_max` | `DOUBLE` | YES | `overdueamountmax_35a` | Maximal past due amount for a closed contract. |
| `closed_residual_amount` | `DOUBLE` | YES | `residualamount_488a` | Residual amount of a closed contract. |
| `closed_monthly_installment` | `DOUBLE` | YES | `monthlyinstlamount_674a` | Monthly amount of instalment payment on a closed contract. |
| `closed_dpd_max` | `DOUBLE` | YES | `dpdmax_757p` | Maximum days past due for a closed contract. |
| `closed_num_installments` | `DOUBLE` | YES | `numberofinstls_229l` | Number of instalments on closed contract. |
| `closed_num_overdue_instls` | `DOUBLE` | YES | `numberofoverdueinstls_834l` | Number of past due instalments for a closed contract. |
| `closed_nominal_rate` | `DOUBLE` | YES | `nominalrate_498l` | Interest rate for closed contract. |
| `closed_effective_rate` | `DOUBLE` | YES | `annualeffectiverate_199l` | Interest rate of the closed contracts. |
| `closed_prolongation_count` | `DOUBLE` | YES | `prolongationcount_1120l` | Count of prolongations on terminated contract according to credit bureau. |
| `existing_debt_outstanding` | `DOUBLE` | YES | `debtoutstand_525a` | Outstanding amount of existing contract. |
| `existing_debt_overdue` | `DOUBLE` | YES | `debtoverdue_47a` | Amount that is currently past due on a client's existing credit contract. |
| `active_contracts_count` | `DOUBLE` | YES | `numberofcontrsvalue_258l` | Number of active contracts in credit bureau. |
| `closed_contracts_count` | `DOUBLE` | YES | `numberofcontrsvalue_358l` | Number of closed credit contracts. |
| `total_active_outstand_debt` | `DOUBLE` | YES | `totaloutstanddebtvalue_39a` | Total outstanding debt for active contracts in the credit bureau. |
| `total_active_overdue_debt` | `DOUBLE` | YES | `totaldebtoverduevalue_178a` | Total amount of past due debt on active contracts. |
| `total_closed_outstand_debt` | `DOUBLE` | YES | `totaloutstanddebtvalue_668a` | Total outstanding debt for the closed contracts in the credit bureau. |
| `total_closed_overdue_debt` | `DOUBLE` | YES | `totaldebtoverduevalue_718a` | Total overdue debt amount for closed credit contracts. |
| `source_partition` | `VARCHAR` | NO | `source_partition` | Source Parquet file partition index for lineage. |

## `core.credit_bureau_b_record`
- **Grain:** 1 row per CB-B contract record
- **Primary Key:** `(case_id, num_group1)` | **Source:** `staging.stg_credit_bureau_b_1` | **Rows:** `85,791`

| Column | Type | Nullable | Source Expression | Description |
|---|---|---|---|---|
| `case_id` | `BIGINT` | NO | `case_id` | Unique credit application identifier (PK/FK). |
| `num_group1` | `BIGINT` | NO | `num_group1` | Depth-1 sequence index within application. |
| `contract_date` | `DATE` | YES | `contractdate_551d` | Contract date of the active contract |
| `contract_maturity_date` | `DATE` | YES | `contractmaturitydate_151d` | End date of active contract. |
| `last_update_date` | `DATE` | YES | `lastupdate_260d` | Last update date for the active contracts. |
| `contract_status_code` | `VARCHAR` | YES | `contractst_516m` | Contract status. |
| `contract_type_code` | `VARCHAR` | YES | `contracttype_653m` | Contract Type |
| `contract_classification_code` | `VARCHAR` | YES | `classificationofcontr_1114m` | Classificiation of the active contract. |
| `purpose_code` | `VARCHAR` | YES | `purposeofcred_722m` | Purpose of credit for active contracts. |
| `creditor_code` | `VARCHAR` | YES | `credor_3940957m` | Creditor's name |
| `payment_method_code` | `VARCHAR` | YES | `pmtmethod_731m` | Instalment payment method for existing contract in credit bureau. |
| `subject_role_active` | `VARCHAR` | YES | `subjectrole_326m` | Subject role in active credit contract. |
| `subject_role_closed` | `VARCHAR` | YES | `subjectrole_43m` | Subject role in closed credit contract. |
| `credit_amount` | `DOUBLE` | YES | `amount_1115a` | Credit amount of the active contract provided by the credit bureau. |
| `credit_limit_active` | `DOUBLE` | YES | `COALESCE(credlmt_3940954a, credlmt_1052a)` | Credit limit for active loan. |
| `debt_value` | `DOUBLE` | YES | `debtvalue_227a` | Outstanding amount for existing debt contracts. |
| `debt_past_due_value` | `DOUBLE` | YES | `debtpastduevalue_732a` | Amount of unpaid debt for existing contracts. |
| `residual_amount` | `DOUBLE` | YES | `COALESCE(residualamount_3940956a, residualamount_127a)` | Residual amount for the active contract. |
| `installment_amount` | `DOUBLE` | YES | `instlamount_892a` | Instalment amount for active credit contract. |
| `dpd_max` | `DOUBLE` | YES | `dpdmax_851p` | Maximal past due days for active contracts in the credit bureau. |
| `pmt_days_overdue` | `DOUBLE` | YES | `pmtdaysoverdue_1135p` | Number of days past due for existing contracts in the credit bureau. |
| `overdue_amount_max` | `DOUBLE` | YES | `overdueamountmax_950a` | Maximal past due amount for active contract. |
| `interest_rate_yearly` | `DOUBLE` | YES | `interestrateyearly_538l` | Annual interest rate for existing contract obtained from credit bureau. |
| `pmt_num_pending` | `DOUBLE` | YES | `pmtnumpending_403l` | Number of pending payments for active contract. |
| `number_of_installments` | `DOUBLE` | YES | `numberofinstls_810l` | Number of instalments for the active contract. |
| `total_amount_active` | `DOUBLE` | YES | `totalamount_503a` | Total amount of active secured credit for a client. |
| `total_amount_closed` | `DOUBLE` | YES | `totalamount_881a` | Total amount of secured credit from closed contracts. |

## `core.deposit_account`
- **Grain:** 1 row per deposit account
- **Primary Key:** `(case_id, num_group1)` | **Source:** `staging.stg_deposit_1` | **Rows:** `145,086`

| Column | Type | Nullable | Source Expression | Description |
|---|---|---|---|---|
| `case_id` | `BIGINT` | NO | `case_id` | Unique credit application identifier (PK/FK). |
| `num_group1` | `BIGINT` | NO | `num_group1` | Depth-1 sequence index within application. |
| `deposit_amount` | `DOUBLE` | YES | `amount_416a` | Deposit amount. |
| `opening_date` | `DATE` | YES | `openingdate_313d` | Deposit account opening date. |
| `contract_end_date` | `DATE` | YES | `contractenddate_991d` | End date of deposit contract. |

## `core.debit_card`
- **Grain:** 1 row per debit card
- **Primary Key:** `(case_id, num_group1)` | **Source:** `staging.stg_debitcard_1` | **Rows:** `157,302`

| Column | Type | Nullable | Source Expression | Description |
|---|---|---|---|---|
| `case_id` | `BIGINT` | NO | `case_id` | Unique credit application identifier (PK/FK). |
| `num_group1` | `BIGINT` | NO | `num_group1` | Depth-1 sequence index within application. |
| `opening_date` | `DATE` | YES | `openingdate_857d` | Debit card opening date. |
| `avg_balance_180d` | `DOUBLE` | YES | `last180dayaveragebalance_704a` | Average balance on debit card in the last 180 days. |
| `turnover_180d` | `DOUBLE` | YES | `last180dayturnover_1134a` | Debit card's turnover within the last 180 days. |
| `turnover_30d` | `DOUBLE` | YES | `last30dayturnover_651a` | Debit card turnover for the last 30 days. |

## `core.other_product`
- **Grain:** 1 row per other-product summary
- **Primary Key:** `(case_id, num_group1)` | **Source:** `staging.stg_other_1` | **Rows:** `51,109`

| Column | Type | Nullable | Source Expression | Description |
|---|---|---|---|---|
| `case_id` | `BIGINT` | NO | `case_id` | Unique credit application identifier (PK/FK). |
| `num_group1` | `BIGINT` | NO | `num_group1` | Depth-1 sequence index within application. |
| `debit_incoming_amount` | `DOUBLE` | YES | `amtdebitincoming_4809443a` | Incoming debit card transactions amount. |
| `debit_outgoing_amount` | `DOUBLE` | YES | `amtdebitoutgoing_4809440a` | Outgoing debit card transactions amount. |
| `deposit_balance` | `DOUBLE` | YES | `amtdepositbalance_4809441a` | Deposit balance of client. |
| `deposit_incoming_amount` | `DOUBLE` | YES | `amtdepositincoming_4809444a` | Amount of incoming deposits to client's account. |
| `deposit_outgoing_amount` | `DOUBLE` | YES | `amtdepositoutgoing_4809442a` | Amount of outgoing deposits from client's account. |

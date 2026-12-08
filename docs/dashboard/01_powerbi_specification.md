# Power BI Dashboard Specification (5 Pages)

**Source Model:** `mart` Star Schema (`dim_date`, `dim_credit_product`, `dim_applicant_segment`, `dim_risk_profile`, `fact_application`, `fact_monthly_portfolio_snapshot`).  
**Note:** DAX measures will be designed in a separate milestone. All default metrics represent **observed historical outcomes**, never predicted PD.

---

## Page 1 — Portfolio Overview
- **Business Objective:** Provide executives with a high-level view of application volume, observed historical default performance, and total credit exposure.
- **Business Questions:** How many applications were processed? What is the overall observed historical default rate and repayment rate? How is credit exposure distributed across product categories?
- **KPIs:** Application Count, Observed Default Count, Observed Historical Default Rate (%), Observed Repayment Rate (%), Total Credit Amount, Average Credit Amount.
- **Recommended Visuals:** KPI cards; Line/Area chart (Monthly Applications & Observed Default Rate %); Donut/Bar chart (Applications & Credit Amount by `product_category`).
- **Required MART Fields:** `fact_application[target]`, `fact_application[credit_amount]`, `dim_date[year_month_label]`, `dim_date[is_partial_month_flag]`, `dim_credit_product[product_category]`.
- **Slicers:** `dim_date[year]`, `dim_date[year_quarter]`, `dim_credit_product[product_category]`.
- **Expected Interpretation & Limitations:** `2020-10` is a 5-day partial month (`is_partial_month_flag = TRUE`); `case_id` counts applications, not unique customers.

## Page 2 — Credit Product Analysis
- **Business Objective:** Compare volume, ticket size, and observed historical default rates across lending products, disbursement channels, and cross-sell flags.
- **Business Questions:** Which products drive the highest volume vs. highest observed default rate? How do cross-sell (`is_cross_sell_flag`) and debit-card-linked products perform?
- **KPIs:** Application Count, Share of Portfolio (%), Total Credit Amount, Average Credit Amount, Average Monthly Annuity, Observed Historical Default Rate (%).
- **Recommended Visuals:** Clustered Bar chart (Volume vs. Observed Default Rate % by `product_category` & `credit_type`); Matrix (`product_category`, `disbursement_type`, `is_cross_sell_flag`); Scatter plot (Avg Credit Amount vs. Observed Default Rate % by `product_key`).
- **Required MART Fields:** `dim_credit_product[*]`, `fact_application[credit_amount, monthly_annuity, effective_interest_rate, target]`.
- **Slicers:** `dim_date[year]`, `dim_credit_product[is_cross_sell_flag]`, `dim_credit_product[init_transaction_code]`.
- **Expected Interpretation & Limitations:** Observational differences across products reflect underwriting/channel mix, not causal product effects.

## Page 3 — Applicant Segmentation
- **Business Objective:** Understand demographic, income, and employment characteristics of primary applicants (`num_group1 = 0`) and how observed outcomes vary across segments.
- **Business Questions:** How do observed default rates vary by age band, income band, and income type? What is the annuity-to-income burden across segments?
- **KPIs:** Application Count, Observed Historical Default Rate (%), Average Primary Income, Median/Average Annuity-to-Income Ratio.
- **Recommended Visuals:** Column chart (Observed Default Rate % & Volume by `age_band` sorted by `age_band_sort`); Bar chart (Observed Default Rate % by `income_band` sorted by `income_band_sort`); Table/Matrix by `income_type` and `employment_length_band`.
- **Required MART Fields:** `dim_applicant_segment[*]`, `fact_application[primary_income_amount, annuity_to_income_ratio, age_years, target]`.
- **Slicers:** `dim_credit_product[product_category]`, `dim_applicant_segment[sex]`, `dim_applicant_segment[income_type]`.
- **Expected Interpretation & Limitations:** Age, sex, and family state are descriptive only; `employment_length_band` (`34.6%` non-null) and `family_state` (`47.7%` non-null) have `'Unknown'` segments.

## Page 4 — Credit Risk Profile Analysis
- **Business Objective:** Evaluate how historical delinquency (`hc_dpd_tier`), prior Home Credit application outcomes, and external credit bureau coverage relate to observed default rates.
- **Business Questions:** How strongly does prior DPD tier separate observed default rates? What is the volume and default rate of the `26,183` applications lacking external CB records?
- **KPIs:** Application Count, Observed Historical Default Rate (%), Average Prior Approved Apps, Average CB Queries (30d/360d).
- **Recommended Visuals:** Bar chart (Observed Default Rate % by `hc_dpd_tier` sorted by `hc_dpd_tier_sort`); Bar chart by `last_prev_app_status_label`; Stacked Bar by `cb_coverage_segment`.
- **Required MART Fields:** `dim_risk_profile[*]`, `fact_application[cb_coverage_segment, prev_app_cnt, prev_approved_cnt, prev_denied_cancelled_cnt, cb_queries_30d, target]`.
- **Slicers:** `dim_date[year_month_label]`, `dim_credit_product[product_category]`, `dim_risk_profile[cb_summary_status]`.
- **Expected Interpretation & Limitations:** `95.06%` of `'No CB Summary'` records occur in Jan–Feb 2019; historical dates carry a `±14`-day anonymization jitter.

## Page 5 — Portfolio Trends & Credit Exposure
- **Business Objective:** Track monthly portfolio evolution, credit exposure, and external/internal debt & liquidity indicators over `2019-01` to `2020-10`.
- **Business Questions:** How did application volume, credit amount, and observed default rate evolve across 2019–2020? What is the external CB-A debt and overdue exposure?
- **KPIs:** Monthly Application Count, Monthly Observed Default Rate (%), Total Credit Amount, Total CB-A Existing Debt Outstanding, Total CB-A Overdue Debt, Net vs. Positive Deposit Balance.
- **Recommended Visuals:** Dual-axis Line/Column chart (`fact_monthly_portfolio_snapshot` over `decision_month`); Area chart (Total Credit Amount by `product_category`); Summary cards for CB-A debt/overdue and Deposit/Debit liquidity.
- **Required MART Fields:** `fact_monthly_portfolio_snapshot[*]`, `dim_date[*]`, `fact_application[cba_existing_debt_outstanding, cba_existing_debt_overdue, deposit_net_balance, deposit_positive_balance, debit_turnover_180d]`.
- **Slicers:** `dim_credit_product[product_category]`, `dim_date[is_partial_month_flag]`.
- **Expected Interpretation & Limitations:** Exclude or flag `202010` (`is_partial_month_flag = TRUE`) when comparing monthly volume totals.

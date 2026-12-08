---
name: home-credit-analytics
description: Data architecture, DuckDB SQL, credit risk, data quality and business analysis rules for the Home Credit project. Use for any work on RAW/STAGING/CORE/MART SQL, star schema design, validation, KPI definitions, CSV exports or Power BI planning, including small SQL fixes.
---

# Home Credit Analytics

Read `CLAUDE.md` first for constraints and current status.

## A. Data architecture
- RAW: source as landed. STAGING: typing, renaming, standardization. CORE: conformed entities at declared grain. MART: star schema for consumption.
- Write the grain of every fact and dimension before writing SQL. `fact_application`: one row per `case_id`. Monthly snapshot: confirm grain and meaning of its measures before building.
- Surrogate keys must be deterministic across rebuilds: order by the full natural key, never by an arbitrary row order.
- Each dimension has an unknown member (default key `-1`; follow the repository if it differs). Fact foreign keys are never NULL.
- Every fact key must resolve to exactly one dimension row.
- Never join facts or one-to-many children to each other directly. Aggregate each to the target grain first.

## B. SQL engineering (DuckDB)
- CTE pipeline: filter, aggregate each child separately, then left join to the application spine.
- Aggregate nested children level by level (deepest group first).
- Scripts are re-runnable. Drops are limited to explicitly named MART objects; no schema-level cascade.
- Use `COUNT(*)` and `COUNT(DISTINCT key)` before and after materialization.
- `LEFT JOIN` from the application spine; filters on the right table go in `ON` or a CTE, not `WHERE`.
- Guard ratios with `NULLIF(denominator, 0)`. Use DECIMAL for exported money values where the source allows.

## C. Credit risk
- Observed default rate = `SUM(target) / COUNT(target)` at application grain. Not a predicted PD. Never average pre-computed rates.
- DPD tiers: define boundaries once, state the source column and its time window, keep "no data" separate from zero DPD. Reuse existing tiers if present.
- Previous application statuses: map from actual values found in CORE with a documented mapping; unmapped values stay visible.
- Bureau coverage: distinguish "no record", "record with null value" and "value is zero".
- Debt and exposure: confirm whether a column is contract-level or applicant-level. Applicant totals repeated across slots use `MAX` after confirming they agree within a `case_id`. Do not add totals from different bureaus without checking overlap.
- Never build risk segments from `target`; that makes the segment's default rate circular.
- No causal claims from observational data.

## D. Data quality
- Check PK uniqueness, FK integrity, duplicates and row-count/amount reconciliation between layers.
- Preserve nulls and anomalies, including negative deposit balances. Flag; do not silently fix.
- Document the 14-day temporal limitation and any possible post-decision information.
- Record each check with query, expected value, actual value, pass/fail and run date. Unrun checks are "not run".
- Keep a list of assumptions and unresolved issues.

## E. Business analysis
- Order: business question, decision it informs, KPI definition, visual.
- Each KPI states formula, grain, filter population, null handling and additivity.
- Label statements as finding (with evidence) or hypothesis (with the test needed).
- Show application counts next to rates and flag small segments.
- Recommendations cite evidence and limits. Drop visuals that answer no question or repeat another.
- Treat age, gender and similar attributes as descriptive only; flag fairness concerns before suggesting policy use.

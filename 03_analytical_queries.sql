-- ============================================================
-- FILE: 03_analytical_queries.sql
-- DESC: All Power BI import-mode SQL queries + analytical views
-- TIP:  In Power BI Desktop → Get Data → SQL Server → paste
--       each query as a "native query" or create a named view
-- ============================================================


-- ─────────────────────────────────────────────────────────────
-- VIEW 1: District Export Performance Summary
-- Page: District Snapshot | Used by: Map visual + bar chart
-- ─────────────────────────────────────────────────────────────
CREATE OR REPLACE VIEW vw_district_export_summary AS
SELECT
    d.district_id,
    d.district_name,
    d.division,
    d.agro_zone,
    d.irrigated_pct,
    d.apmc_count,
    d.cold_storage_count,
    d.fpo_count,
    dt.fiscal_year,

    -- Volume & Value
    SUM(f.quantity_mt)                              AS total_export_mt,
    SUM(f.fob_value_inr) / 1e7                     AS total_fob_cr,   -- in Crore INR
    SUM(f.fob_value_usd) / 1e6                     AS total_fob_usd_mn,

    -- Efficiency metrics
    AVG(f.rejection_pct)                            AS avg_rejection_pct,
    AVG(f.market_price_gap)                         AS avg_price_gap_inr,
    AVG(f.transport_cost_inr)                       AS avg_transport_cost,

    -- Scale
    SUM(f.farmer_count)                             AS total_farmers_engaged,

    -- Crop diversity (number of distinct crops exported)
    COUNT(DISTINCT f.crop_id)                       AS crop_diversity_count

FROM fact_export f
JOIN dim_district d  ON f.district_id = d.district_id
JOIN dim_date    dt  ON f.date_id     = dt.date_id
GROUP BY
    d.district_id, d.district_name, d.division, d.agro_zone,
    d.irrigated_pct, d.apmc_count, d.cold_storage_count, d.fpo_count,
    dt.fiscal_year;


-- ─────────────────────────────────────────────────────────────
-- VIEW 2: Crop-Level Export Trend (for line/area chart)
-- Page: Crop Intelligence | Used by: Multi-year trend visual
-- ─────────────────────────────────────────────────────────────
CREATE OR REPLACE VIEW vw_crop_export_trend AS
SELECT
    c.crop_id,
    c.crop_name,
    c.crop_category,
    c.is_perishable,
    c.gi_tag,
    dt.fiscal_year,
    dt.quarter,
    dt.season,

    SUM(f.quantity_mt)                              AS export_qty_mt,
    SUM(f.fob_value_inr) / 1e7                     AS fob_value_cr,
    AVG(f.price_per_mt_inr)                         AS avg_fob_price_mt,
    AVG(f.mandi_price_inr)                          AS avg_mandi_price_mt,
    AVG(f.rejection_pct)                            AS avg_rejection_pct,

    -- Price realisation ratio: how much of export price the farmer sees
    AVG(f.mandi_price_inr / NULLIF(f.price_per_mt_inr, 0)) AS farmer_price_realisation_ratio

FROM fact_export f
JOIN dim_crop c  ON f.crop_id  = c.crop_id
JOIN dim_date dt ON f.date_id  = dt.date_id
GROUP BY
    c.crop_id, c.crop_name, c.crop_category, c.is_perishable, c.gi_tag,
    dt.fiscal_year, dt.quarter, dt.season;


-- ─────────────────────────────────────────────────────────────
-- VIEW 3: Barrier Severity Matrix (from primary survey data)
-- Page: Barrier Analysis | Used by: Heatmap + survey KPIs
-- KEY DIFFERENTIATOR: Your 520-farmer primary data lives here
-- ─────────────────────────────────────────────────────────────
CREATE OR REPLACE VIEW vw_barrier_severity_matrix AS
SELECT
    d.district_name,
    d.division,
    d.agro_zone,
    b.barrier_name,
    b.barrier_category,
    b.severity_level                                AS expert_severity,
    c.crop_name,
    c.crop_category,

    -- Survey-derived metrics
    COUNT(s.survey_id)                              AS farmer_responses,
    ROUND(AVG(s.barrier_severity), 2)               AS avg_severity_score,   -- 1-5
    ROUND(AVG(s.awareness_score), 2)                AS avg_awareness_score,
    SUM(s.income_loss_est_inr) / 1e4                AS total_income_loss_lakh,
    ROUND(AVG(s.income_loss_est_inr), 0)            AS avg_income_loss_farmer,

    -- Infrastructure access rates
    ROUND(AVG(CASE WHEN s.cold_chain_access = 'Y' THEN 1.0 ELSE 0 END) * 100, 1) AS cold_chain_access_pct,
    ROUND(AVG(CASE WHEN s.uses_fpo        = 'Y' THEN 1.0 ELSE 0 END) * 100, 1) AS fpo_adoption_pct,
    ROUND(AVG(CASE WHEN s.uses_e_nam      = 'Y' THEN 1.0 ELSE 0 END) * 100, 1) AS e_nam_adoption_pct,
    ROUND(AVG(CASE WHEN s.bank_credit_access = 'Y' THEN 1.0 ELSE 0 END) * 100, 1) AS credit_access_pct,

    -- Land holding segmentation
    ROUND(AVG(s.land_holding_ha), 2)                AS avg_land_holding_ha,
    SUM(CASE WHEN s.land_holding_ha < 1    THEN 1 ELSE 0 END) AS marginal_farmers,
    SUM(CASE WHEN s.land_holding_ha BETWEEN 1 AND 4 THEN 1 ELSE 0 END) AS small_farmers,
    SUM(CASE WHEN s.land_holding_ha > 4    THEN 1 ELSE 0 END) AS medium_large_farmers

FROM fact_barrier_survey s
JOIN dim_district    d ON s.district_id = d.district_id
JOIN dim_barrier_type b ON s.barrier_id  = b.barrier_id
JOIN dim_crop        c ON s.crop_id     = c.crop_id
GROUP BY
    d.district_name, d.division, d.agro_zone,
    b.barrier_name, b.barrier_category, b.severity_level,
    c.crop_name, c.crop_category;


-- ─────────────────────────────────────────────────────────────
-- VIEW 4: APMC Price Volatility Analysis
-- Page: Market Intelligence | Used by: Box plot + volatility map
-- ─────────────────────────────────────────────────────────────
CREATE OR REPLACE VIEW vw_apmc_price_volatility AS
SELECT
    m.market_name,
    m.market_type,
    m.is_e_nam,
    d.district_name,
    d.division,
    c.crop_name,
    c.crop_category,
    dt.fiscal_year,
    dt.month_name,
    dt.season,

    ROUND(AVG(p.modal_price_inr), 2)                AS avg_modal_price,
    ROUND(MIN(p.min_price_inr), 2)                  AS min_price,
    ROUND(MAX(p.max_price_inr), 2)                  AS max_price,
    ROUND(MAX(p.max_price_inr) - MIN(p.min_price_inr), 2) AS price_range,
    ROUND(AVG(p.price_volatility_cv) * 100, 2)      AS avg_cv_pct,           -- % volatility
    SUM(p.arrival_qty_mt)                           AS total_arrival_mt,

    -- e-NAM premium: do e-NAM markets fetch higher prices?
    CASE WHEN m.is_e_nam = 'Y' THEN 'e-NAM' ELSE 'Traditional' END AS market_type_label

FROM fact_apmc_price p
JOIN dim_market  m  ON p.market_id = m.market_id
JOIN dim_district d  ON m.district_id = d.district_id
JOIN dim_crop    c  ON p.crop_id   = c.crop_id
JOIN dim_date    dt ON p.date_id   = dt.date_id
GROUP BY
    m.market_name, m.market_type, m.is_e_nam,
    d.district_name, d.division,
    c.crop_name, c.crop_category,
    dt.fiscal_year, dt.month_name, dt.season;


-- ─────────────────────────────────────────────────────────────
-- VIEW 5: Export Destination Mix (for treemap / donut)
-- Page: Destination Analysis
-- ─────────────────────────────────────────────────────────────
CREATE OR REPLACE VIEW vw_export_destination AS
SELECT
    b.country,
    COALESCE(b.country, 'Domestic')                 AS destination,
    b.buyer_type,
    b.certification,
    c.crop_name,
    c.crop_category,
    d.district_name,
    dt.fiscal_year,

    SUM(f.quantity_mt)                              AS export_qty_mt,
    SUM(f.fob_value_usd) / 1e6                     AS fob_usd_mn,
    AVG(f.rejection_pct)                            AS avg_rejection_pct,
    COUNT(DISTINCT f.crop_id)                       AS crop_variety_count

FROM fact_export f
JOIN dim_buyer   b  ON f.buyer_id    = b.buyer_id
JOIN dim_crop    c  ON f.crop_id     = c.crop_id
JOIN dim_district d  ON f.district_id = d.district_id
JOIN dim_date    dt ON f.date_id     = dt.date_id
WHERE b.is_export = 'Y'
GROUP BY
    b.country, b.buyer_type, b.certification,
    c.crop_name, c.crop_category,
    d.district_name, dt.fiscal_year;


-- ─────────────────────────────────────────────────────────────
-- QUERY 6: YoY Growth Calculation (use in Power BI via LAG)
-- For KPI cards on Overview page
-- ─────────────────────────────────────────────────────────────
CREATE OR REPLACE VIEW vw_yoy_growth AS
WITH annual AS (
    SELECT
        d.district_name,
        dt.fiscal_year,
        SUM(f.fob_value_inr) / 1e7             AS fob_cr,
        SUM(f.quantity_mt)                      AS qty_mt
    FROM fact_export f
    JOIN dim_district d  ON f.district_id = d.district_id
    JOIN dim_date    dt  ON f.date_id     = dt.date_id
    GROUP BY d.district_name, dt.fiscal_year
)
SELECT
    district_name,
    fiscal_year,
    fob_cr,
    qty_mt,
    LAG(fob_cr) OVER (PARTITION BY district_name ORDER BY fiscal_year) AS prev_fob_cr,
    LAG(qty_mt) OVER (PARTITION BY district_name ORDER BY fiscal_year) AS prev_qty_mt,
    ROUND(
        (fob_cr - LAG(fob_cr) OVER (PARTITION BY district_name ORDER BY fiscal_year))
        / NULLIF(LAG(fob_cr) OVER (PARTITION BY district_name ORDER BY fiscal_year), 0) * 100,
        2
    )                                                                   AS fob_yoy_growth_pct
FROM annual;


-- ─────────────────────────────────────────────────────────────
-- QUERY 7: Infrastructure Gap Index (composite score)
-- Ranks districts by infrastructure readiness for export
-- ─────────────────────────────────────────────────────────────
CREATE OR REPLACE VIEW vw_infra_gap_index AS
SELECT
    d.district_name,
    d.division,
    d.agro_zone,
    d.cold_storage_count,
    d.apmc_count,
    d.fpo_count,
    d.irrigated_pct,

    -- Normalised scores 0–100 using window functions
    ROUND(100.0 * d.cold_storage_count / MAX(d.cold_storage_count) OVER (), 1) AS cold_storage_score,
    ROUND(100.0 * d.fpo_count          / MAX(d.fpo_count)          OVER (), 1) AS fpo_score,
    ROUND(d.irrigated_pct,             1)                                      AS irrigation_score,

    -- Composite: equal weights (you can tune in DAX too)
    ROUND(
        (100.0 * d.cold_storage_count / MAX(d.cold_storage_count) OVER ()
       + 100.0 * d.fpo_count          / MAX(d.fpo_count)          OVER ()
       + d.irrigated_pct) / 3.0,
    1) AS infra_readiness_score,

    -- Survey overlay
    ROUND(AVG(s.barrier_severity), 2) AS avg_survey_barrier_score,
    COUNT(s.survey_id)                AS survey_respondents

FROM dim_district d
LEFT JOIN fact_barrier_survey s ON d.district_id = s.district_id
GROUP BY
    d.district_id, d.district_name, d.division, d.agro_zone,
    d.cold_storage_count, d.apmc_count, d.fpo_count, d.irrigated_pct;

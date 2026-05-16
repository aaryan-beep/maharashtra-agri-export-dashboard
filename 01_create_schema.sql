-- ============================================================
-- PROJECT: Maharashtra Agri Export Intelligence Dashboard
-- FILE:    01_create_schema.sql
-- AUTHOR:  Aaryan | MA Economics, Fergusson College, Pune
-- DESC:    Star schema creation for Power BI data model
-- ============================================================

-- ─────────────────────────────────────────────
-- DIMENSION TABLES
-- ─────────────────────────────────────────────

CREATE TABLE dim_district (
    district_id     INT PRIMARY KEY,
    district_name   VARCHAR(60) NOT NULL,
    division        VARCHAR(60),          -- Nashik, Pune, Konkan, Amravati, Aurangabad, Nagpur
    agro_zone       VARCHAR(60),          -- Western Ghats, Deccan Plateau, Vidarbha, Marathwada
    avg_rainfall_mm DECIMAL(8,2),
    irrigated_pct   DECIMAL(5,2),         -- % of cultivable land under irrigation
    apmc_count      INT,                  -- No. of APMC markets in district
    cold_storage_count INT,
    fpo_count       INT                   -- Farmer Producer Organisations
);

CREATE TABLE dim_crop (
    crop_id         INT PRIMARY KEY,
    crop_name       VARCHAR(80) NOT NULL,
    crop_category   VARCHAR(50),          -- Fruit, Vegetable, Spice, Grain, Cash Crop
    crop_sub_cat    VARCHAR(50),          -- e.g., Citrus, Leafy, Pulse
    is_perishable   CHAR(1) DEFAULT 'Y',  -- Y/N
    shelf_life_days INT,
    gi_tag          CHAR(1) DEFAULT 'N',  -- Geographical Indication tag
    msp_applicable  CHAR(1) DEFAULT 'N'   -- Minimum Support Price
);

CREATE TABLE dim_market (
    market_id       INT PRIMARY KEY,
    market_name     VARCHAR(100),
    market_type     VARCHAR(30),          -- APMC, Private, Direct Export, e-NAM
    district_id     INT REFERENCES dim_district(district_id),
    latitude        DECIMAL(10,7),
    longitude       DECIMAL(10,7),
    is_e_nam        CHAR(1) DEFAULT 'N',
    established_yr  INT
);

CREATE TABLE dim_buyer (
    buyer_id        INT PRIMARY KEY,
    buyer_name      VARCHAR(100),
    buyer_type      VARCHAR(40),          -- Exporter, Processor, Trader, Retailer, FPO
    country         VARCHAR(60),          -- NULL if domestic
    is_export       CHAR(1) DEFAULT 'N',
    city            VARCHAR(60),
    certification   VARCHAR(80)           -- GlobalGAP, APEDA, Organic, FSSAI
);

CREATE TABLE dim_date (
    date_id         INT PRIMARY KEY,
    full_date       DATE NOT NULL,
    year            INT,
    quarter         INT,
    month           INT,
    month_name      VARCHAR(15),
    week_of_year    INT,
    season          VARCHAR(20),          -- Kharif, Rabi, Zaid, Off-season
    fiscal_year     VARCHAR(10),          -- e.g., FY2023-24
    fiscal_quarter  VARCHAR(6)            -- e.g., Q1FY24
);

CREATE TABLE dim_barrier_type (
    barrier_id      INT PRIMARY KEY,
    barrier_name    VARCHAR(100),         -- From your primary survey
    barrier_category VARCHAR(60),         -- Structural, Regulatory, Logistical, Financial, Market Access
    severity_level  VARCHAR(20)           -- High, Medium, Low
);


-- ─────────────────────────────────────────────
-- FACT TABLES
-- ─────────────────────────────────────────────

-- Core export transactions fact
CREATE TABLE fact_export (
    export_id           BIGINT PRIMARY KEY,
    date_id             INT REFERENCES dim_date(date_id),
    district_id         INT REFERENCES dim_district(district_id),
    crop_id             INT REFERENCES dim_crop(crop_id),
    market_id           INT REFERENCES dim_market(market_id),
    buyer_id            INT REFERENCES dim_buyer(buyer_id),
    quantity_mt         DECIMAL(12,3),    -- Metric tonnes
    fob_value_inr       DECIMAL(16,2),    -- Free on Board value in INR
    fob_value_usd       DECIMAL(16,2),
    price_per_mt_inr    DECIMAL(12,2),
    mandi_price_inr     DECIMAL(12,2),    -- Price farmer received at mandi
    market_price_gap    DECIMAL(12,2),    -- fob - mandi (price discovery gap)
    transport_cost_inr  DECIMAL(12,2),
    rejection_pct       DECIMAL(5,2),     -- % of shipment rejected at port/destination
    farmer_count        INT,              -- No. of farmers contributing to this lot
    is_organic          CHAR(1) DEFAULT 'N',
    certification_flag  CHAR(1) DEFAULT 'N'
);

-- Farmer-level barrier survey fact (from your primary data, anonymized)
CREATE TABLE fact_barrier_survey (
    survey_id           INT PRIMARY KEY,
    date_id             INT REFERENCES dim_date(date_id),
    district_id         INT REFERENCES dim_district(district_id),
    crop_id             INT REFERENCES dim_crop(crop_id),
    barrier_id          INT REFERENCES dim_barrier_type(barrier_id),
    farmer_id           INT,              -- anonymized
    land_holding_ha     DECIMAL(8,2),
    barrier_severity    INT,              -- 1-5 Likert scale (from your survey)
    awareness_score     INT,             -- Awareness of export schemes (1-5)
    income_loss_est_inr DECIMAL(12,2),   -- Estimated annual income loss due to barrier
    uses_fpo            CHAR(1) DEFAULT 'N',
    uses_e_nam          CHAR(1) DEFAULT 'N',
    bank_credit_access  CHAR(1) DEFAULT 'N',
    cold_chain_access   CHAR(1) DEFAULT 'N'
);

-- APMC price fact (monthly mandi prices by crop-district)
CREATE TABLE fact_apmc_price (
    price_id            BIGINT PRIMARY KEY,
    date_id             INT REFERENCES dim_date(date_id),
    market_id           INT REFERENCES dim_market(market_id),
    crop_id             INT REFERENCES dim_crop(crop_id),
    modal_price_inr     DECIMAL(10,2),
    min_price_inr       DECIMAL(10,2),
    max_price_inr       DECIMAL(10,2),
    arrival_qty_mt      DECIMAL(12,3),
    price_volatility_cv DECIMAL(6,3)     -- Coefficient of variation (monthly)
);

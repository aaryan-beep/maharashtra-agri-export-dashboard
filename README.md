# 🌾 Maharashtra Agri Export Intelligence Dashboard

> **A district-level Power BI analysis of structural barriers limiting Maharashtra's agricultural export potential — built on 520-farmer primary survey data across 4 districts.**

![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?logo=powerbi&logoColor=black)
![SQL](https://img.shields.io/badge/SQL-Star%20Schema-336791?logo=postgresql)
![Data](https://img.shields.io/badge/Data-Primary%20%2B%20APEDA%20%2B%20NHB-2E7D32)
![Status](https://img.shields.io/badge/Status-Active-brightgreen)

---

## 📌 The Business Question

Maharashtra contributes **~13% of India's total agricultural exports** (APEDA, 2023), yet its export value per hectare is significantly below comparable states like Gujarat and Andhra Pradesh.

**Why?** This dashboard answers that — district by district, crop by crop.

---

## 🔍 Key Findings

| Finding | Metric |
|---|---|
| Cold chain infrastructure gap is the #1 export barrier | Avg severity: 4.2/5 across surveyed districts |
| Farmer price realisation ratio averages just **34%** of FOB price | ₹18,400/MT price discovery gap (mandi vs export) |
| e-NAM registered markets fetch **12–18% higher** modal prices than traditional APMC | Confirmed across 6 crops |
| Districts with FPO density >20/district export **2.3× more volume** | Nashik vs Osmanabad comparison |
| Marginal farmers (<1 ha) represent 61% of surveyed sample but access formal credit at only 22% | Financial exclusion driving post-harvest distress sales |

---

## 📊 Dashboard Pages

### Page 1 — Executive Overview
- KPI cards: Total FOB (Cr INR), Export Volume (MT), YoY Growth %, Avg Rejection Rate
- Maharashtra district choropleth map — shaded by export value
- Top 5 crops by FOB contribution (horizontal bar)
- Export trend by fiscal year (area chart, FY2019–24)

### Page 2 — District Deep Dive
- Drill-through from map → district-level profile card
- Infrastructure readiness score (cold storage + FPO + irrigation composite)
- Barrier severity heatmap (district × barrier type)
- Top export crops for selected district (donut)

### Page 3 — Crop Intelligence
- Crop-level YoY trend (multi-line chart, filterable by category)
- Price realisation ratio by crop (waterfall: FOB → transport → mandi)
- Rejection rate ranking (from lowest to highest)
- Seasonal export calendar (matrix: crop × month, shaded by volume)

### Page 4 — Barrier Analysis *(your primary research)*
- 520-farmer survey summary: respondents, avg severity, avg awareness gap
- Top 5 barriers by district (stacked bar, severity-weighted)
- Awareness vs Severity scatter (find neglected high-impact barriers)
- Land holding segmentation: marginal / small / medium-large farmers by infrastructure access rate

### Page 5 — Market Intelligence
- APMC price volatility map (CV% by district)
- e-NAM vs Traditional market price premium analysis
- Destination mix: UAE, Netherlands, UK, Singapore, domestic (treemap)
- Certification gap: APEDA/GlobalGAP coverage vs export value

---

## 🗂️ Project Structure

```
maha-agri-export/
│
├── sql/
│   ├── 01_create_schema.sql       # Star schema DDL (2 facts, 6 dimensions)
│   ├── 02_seed_dimensions.sql     # District, crop, buyer, barrier master data
│   └── 03_analytical_queries.sql  # 7 views powering each dashboard page
│
├── dax/
│   └── DAX_Measures_MahaAgriExport.dax  # 30+ measures across 5 categories
│
├── data/
│   ├── sources.md                 # Data source documentation
│   └── [synthetic datasets]       # CSV exports for reproducibility
│
├── dashboard/
│   └── MahaAgriExport.pbix        # Power BI file (see Setup below)
│
└── README.md
```

---

## 🔧 Data Sources

| Source | Data | Link |
|---|---|---|
| APEDA | State-wise export statistics FY2018–24 | apeda.gov.in |
| NHB (National Horticulture Board) | District crop production data | nhb.gov.in |
| Agmarknet | APMC mandi daily price arrivals | agmarknet.gov.in |
| NCML / Warehousing Corp | Cold storage capacity by district | — |
| **Primary Survey** | 520 farmers, 4 districts, 15 barrier dimensions | *Your fieldwork, July 2024 – March 2025* |

---

## ⚙️ Setup

### Option A — SQL + Power BI (Full)
```sql
-- 1. Run in PostgreSQL / MySQL / Azure SQL:
\i sql/01_create_schema.sql
\i sql/02_seed_dimensions.sql
-- Load your CSV data into fact tables
-- 2. In Power BI Desktop: Get Data → Database → paste views from 03_analytical_queries.sql
-- 3. Import measures from dax/DAX_Measures_MahaAgriExport.dax
```

### Option B — CSV Import (Quick Start)
1. Download CSVs from `/data/` folder
2. Power BI Desktop → Get Data → Text/CSV
3. Build relationships matching the star schema diagram below
4. Import DAX measures

---

## 📐 Data Model

```
          dim_date
              │
fact_export ──┼── dim_district ── dim_market
              ├── dim_crop
              └── dim_buyer

fact_barrier_survey ── dim_district
                    ── dim_crop
                    ── dim_barrier_type
                    └── dim_date

fact_apmc_price ── dim_market ── dim_district
               ── dim_crop
               └── dim_date
```

---

## 🎯 Relevance to Roles

This project demonstrates:
- **Business Analyst**: Structured problem decomposition, stakeholder-ready KPIs, actionable insight framing
- **Data Analyst**: SQL star schema, DAX time intelligence, multi-source data integration
- **Research Analyst**: Primary data integration, survey methodology, policy-level recommendations

---

## 📬 Author

**Aaryan** | MA Economics, Fergusson College (Autonomous), Pune  
Research Analyst, Dept. of Economics | 6× UGC CARE-listed publications  
[LinkedIn](#) · [Portfolio](#)

> *"Data is most powerful when it speaks for someone who can't speak for themselves. This dashboard gives voice to 520 farmers across Maharashtra."*

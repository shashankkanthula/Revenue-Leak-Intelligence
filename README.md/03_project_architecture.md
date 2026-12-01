# Project Architecture: Revenue Leak Intelligence System

## End-to-End Workflow Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                        RAW DATA LAYER                               │
├─────────────────────────────────────────────────────────────────────┤
│  Olist Dataset Tables (CSV Files)                                   │
│  ├── customers_dataset.csv                                          │
│  ├── orders_dataset.csv                                             │
│  ├── order_items_dataset.csv                                        │
│  ├── sellers_dataset.csv                                            │
│  ├── products_dataset.csv                                           │
│  ├── order_payments_dataset.csv                                     │
│  ├── order_reviews_dataset.csv                                      │
│  └── geolocation_dataset.csv                                        │
└────────────────────────┬──────────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    DATA VALIDATION & CLEANING                       │
├─────────────────────────────────────────────────────────────────────┤
│  - Schema verification                                               │
│  - Data type conversion                                              │
│  - Missing value handling                                            │
│  - Duplicate detection                                               │
│  - Outlier identification                                            │
│  - Business rule validation                                          │
└────────────────────────┬──────────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────────┐
│                     MySQL DATABASE LAYER                            │
├─────────────────────────────────────────────────────────────────────┤
│  Database: olist_ecommerce                                          │
│  Tables:                                                              │
│  ├── customers (normalized, indexed by state, city)                 │
│  ├── orders (indexed by status, timestamps)                         │
│  ├── order_items (with price and freight_value)                   │
│  ├── sellers (indexed by state)                                   │
│  ├── products (with categories)                                   │
│  ├── order_payments (with payment_type)                             │
│  ├── order_reviews (with score)                                     │
│  └── geolocation (spatial indexing)                                 │
└────────────────────────┬──────────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    SQL TRANSFORMATION LAYER                         │
├─────────────────────────────────────────────────────────────────────┤
│  Module A: Revenue Leakage Detection                               │
│  ├── CTE: order_metrics (GMV, freight by order)                   │
│  ├── CTE: cancellation_analysis (lost revenue)                       │
│  └── View: leakage_indicators (flagged orders)                      │
│                                                                     │
│  Module B: Operational Risk Intelligence                            │
│  ├── CTE: delivery_performance (actual vs estimated)              │
│  ├── CTE: seller_metrics (on-time, cancellation rates)            │
│  └── View: risk_sellers (performance thresholds)                  │
│                                                                     │
│  Module C: Customer Intelligence                                    │
│  ├── CTE: customer_behavior (purchase patterns)                   │
│  ├── CTE: rfm_scores (recency, frequency, monetary)                │
│  └── View: customer_segments (RFM-based)                          │
│                                                                     │
│  Module D: Product & Seller Intelligence                            │
│  ├── CTE: product_performance (reviews, returns)                    │
│  ├── CTE: category_metrics (volume vs satisfaction)               │
│  └── View: product_seller_issues (problematic combinations)       │
│                                                                     │
│  Module E: Financial Impact Prioritization                          │
│  ├── CTE: issue_scoring (severity, exposure, confidence)            │
│  └── View: priority_rankings (ranked issues)                        │
└────────────────────────┬──────────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────────┐
│                   PYTHON ANALYTICAL LAYER                           │
├─────────────────────────────────────────────────────────────────────┤
│  File: 01_eda_exploration.ipynb                                      │
│  - Data profiling statistics                                        │
│  - Distribution analysis                                            │
│  - Correlation matrix                                               │
│                                                                     │
│  File: 02_anomaly_detection.ipynb                                   │
│  - Isolation Forest for seller performance                          │
│  - Z-score for delivery delays                                      │
│  - Statistical outlier detection                                    │
│                                                                     │
│  File: 03_customer_segmentation.ipynb                               │
│  - RFM segmentation logic                                           │
│  - K-means clustering (optional)                                    │
│  - Cohort analysis                                                  │
│                                                                     │
│  File: 04_leakage_scoring.ipynb                                     │
│  - Financial exposure calculations                                  │
│  - Priority scoring algorithm                                       │
│  - Risk confidence scores                                           │
└────────────────────────┬──────────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    POWER BI DASHBOARD LAYER                         │
├─────────────────────────────────────────────────────────────────────┤
│  Page 1: Executive Intelligence                                      │
│  - KPI cards (orders, GMV, cancellation, on-time, satisfaction)    │
│  - Estimated financial exposure summary                             │
│  - Trend lines for key metrics                                      │
│                                                                     │
│  Page 2: Revenue Leakage                                           │
│  - Leakage waterfall chart                                        │
│  - Category breakdown by leakage type                               │
│  - Seller performance comparison                                    │
│  - Priority heatmap                                                 │
│                                                                     │
│  Page 3: Operational Risk                                            │
│  - Delivery time distribution                                       │
│  - Seller benchmarking table                                        │
│  - Geographic risk map                                              │
│  - Delay trend analysis                                             │
│                                                                     │
│  Page 4: Customer Intelligence                                     │
│  - RFM segment visualization                                        │
│  - Repeat purchase rate trend                                       │
│  - Cohort retention curves                                          │
│  - Satisfaction trend by segment                                    │
│                                                                     │
│  Page 5: Decision Centre                                           │
│  - Ranked issue list                                                │
│  - Evidence panels for each issue                                   │
│  - Action recommendation matrix                                     │
│  - Impact measurement framework                                     │
└────────────────────────┬──────────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────────┐
│                  BUSINESS RECOMMENDATIONS                           │
├─────────────────────────────────────────────────────────────────────┤
│  - Prioritized action items with ROI estimates                      │
│  - Monitoring framework                                             │
│  - Success metrics                                                  │
│  - Presentation deck for stakeholders                          │
└─────────────────────────────────────────────────────────────────────┘
```

## Technology Stack Implementation Plan

### Phase 1: Environment Setup
```
1. MySQL Server (local or Docker)
2. Python 3.9+ with:
   - pandas, numpy, matplotlib, seaborn
   - scikit-learn (for anomaly detection)
   - jupyter notebooks
3. Power BI Desktop
4. Git/GitHub repository
```

### Phase 2: Database Implementation
```
1. Create MySQL schema
2. Import CSV files
3. Build indexes
4. Validate relationships
```

### Phase 3: SQL Analysis Layer
```
1. Create base CTEs and views
2. Build leakage detection queries
3. Generate analytical datasets
```

### Phase 4: Python Analytics
```
1. EDA exploration
2. Statistical analysis
3. Anomaly detection
4. Segmentation models
```

### Phase 5: Power BI Dashboard
```
1. Connect to MySQL/PVTL
2. Build visualizations
3. Implement interactivity
4. Deploy to service
```

### Phase 6: Documentation & Delivery
```
1. README.md with setup instructions
2. SQL script library
3. Python notebook documentation
4. Business report
5. Presentation slides
```

## File Structure

```
Revenue-Leakage-Intelligence/
│
├── 01_data/
│   ├── raw/
│   │   ├── customers_dataset.csv
│   │   ├── orders_dataset.csv
│   │   ├── order_items_dataset.csv
│   │   ├── sellers_dataset.csv
│   │   ├── products_dataset.csv
│   │   ├── order_payments_dataset.csv
│   │   ├── order_reviews_dataset.csv
│   │   └── geolocation_dataset.csv
│   └── processed/
│
├── 02_database/
│   ├── schema.sql
│   ├── seed_data.sql
│   └── queries/
│       ├── 01_leakage_detection.sql
│       ├── 02_operational_risk.sql
│       ├── 03_customer_intelligence.sql
│       ├── 04_product_seller_analysis.sql
│       └── 05_priority_ranking.sql
│
├── 03_analytics/
│   ├── 01_eda_exploration.ipynb
│   ├── 02_anomaly_detection.ipynb
│   ├── 03_customer_segmentation.ipynb
│   └── 04_leakage_scoring.ipynb
│
├── 04_dashboard/
│   ├── Revenue_Leakage_Intelligence.pbix
│   └── README_dashboard.md
│
├── 05_documentation/
│   ├── business_problem_statement.md
│   ├── data_dictionary.md
│   ├── project_architecture.md
│   ├── methodology.md
│   └── recommendations.md
│
├── 06_presentations/
│   ├── stakeholder_presentation.pptx
│   ├── interview_questions.md
│   └── interview_answers.md
│
├── README.md
├── requirements.txt
└── .gitignore
```

## Key Design Decisions

### 1. Data Modeling
- Normalize all tables to 3NF
- Use surrogate keys where beneficial
- Index on all filter/aggregation columns
- Create material views for complex queries

### 2. Analysis Methodology
- Use CTEs for readable, modular SQL
- Implement statistical tests (p-values) for significance
- Create confidence intervals for estimates
- Document all assumptions clearly

### 3. Leakage Classification Framework
**Category 1: Direct Revenue Loss**
- Cancelled orders
- Refunds/returns
- Order failures

**Category 2: Margin Erosion**
- High freight-to-price ratios
- Low-margin categories (inferred)
- Seller discounting

**Category 3: Customer Value Destruction**
- Delivery delays
- Order cancellations
- Poor reviews

**Category 4: Operational Inefficiency**
- Seller performance issues
- Geographic delivery problems
- Product fulfillment challenges

### 4. Priority Scoring Algorithm
```
Priority Score = (Exposure Weight × Financial Impact) 
               + (Severity Weight × Issue Severity) 
               + (Confidence Weight × Confidence Score)
               + (Strategic Weight × Business Priority)
```

Where:
- Financial Impact: % of affected orders × estimated exposure
- Issue Severity: 1-5 scale based on impact type
- Confidence: 1-5 scale based on data reliability
- Strategic Priority: Business importance weighting

### 5. Risk Scoring Methodology

**Seller Risk Score** = (Delay Rate × 0.4) + (Cancellation Rate × 0.3) + (Review Score Impact × 0.3)

**Customer Risk Score** = (Days Since Last Purchase × 0.3) + (Declining Order Frequency × 0.3) + (Declining Review Scores × 0.4)

**Product Risk Score** = (High Freight-to-Price × 0.4) + (Low Review Scores × 0.3) + (High Return/Cancel Rate × 0.3)

---

## Next Steps

1. **Complete Data Acquisition** - Download or upload all Olist dataset files
2. **Database Setup** - Install MySQL and create schema
3. **Data Import** - Load all CSV files into MySQL
4. **SQL Development** - Build the analytical layer with CTEs and views
5. **Python Analysis** - Perform statistical validation and advanced analytics
6. **Dashboard Build** - Create Power BI visualizations
7. **Documentation** - Complete methodology and recommendations
8. **GitHub Repository** - Push all files with proper documentation
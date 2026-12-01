# Revenue Leak Intelligence

Revenue Leak Intelligence is an end-to-end analytics project for identifying, quantifying, and prioritizing hidden revenue loss in an e-commerce operation.

The project combines CSV-based Olist e-commerce data, SQL-based leakage detection, Python analysis, and a Power BI dashboard.

## Analysis Areas

- Cancelled and lost orders
- Late or delayed deliveries
- High freight-to-price ratios
- Product category and seller performance
- Regional delivery risk
- Customer retention and RFM segments

## Repository Structure

- `dataset/` - source and generated analytical CSV datasets
- `SQL/` - database schema, import scripts, and leakage queries
- `python/` - data generation and analysis scripts
- `docs/` - business, data, architecture, and dashboard documentation
- `Revenue Leakage.pbix` - Power BI dashboard
- `sql_query_results.txt` - captured SQL query results

## Quick Start

### 1. Generate demo data

```powershell
python python/generate_demo_data.py
```

### 2. Run the Python analysis

Install the required packages and execute the analysis:

```powershell
pip install pandas numpy
python python/06_data_import_and_analysis.py
```

### 3. Set up MySQL

Run the scripts in this order:

1. `SQL/05_database_setup_and_schema.sql`
2. `SQL/06_workbench_data_import.sql`
3. `SQL/07_sql_queries_for_leakage_detection.sql`

### 4. Open the dashboard

Open `Revenue Leakage.pbix` in Microsoft Power BI Desktop. For setup and DAX measures, see [the Power BI guide](docs/10_Power_BI_Setup_Guide.md).

## Documentation

- [Business problem statement](docs/01_business_problem_statement.md)
- [Data dictionary](docs/02_data_dictionary.md)
- [Project architecture](docs/03_project_architecture.md)
- [Power BI setup guide](docs/10_Power_BI_Setup_Guide.md)

## Data and Methodology

The project uses publicly available Olist e-commerce data and a demonstration generator. Revenue exposure estimates are analytical indicators rather than audited financial results. The analysis should be interpreted alongside margin, refund, acquisition-cost, and operational-cost data before making investment decisions.

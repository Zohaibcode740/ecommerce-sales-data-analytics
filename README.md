# E-Commerce Sales & Profitability Analytics

An end-to-end data analytics portfolio project built around a fictional Pakistan-based multi-channel retailer. The project demonstrates how raw e-commerce data can be inspected, cleaned, analysed and transformed into business-ready insights using **Excel, PostgreSQL, Python and Power BI**.

> **Dataset notice:** All records are synthetic and created for learning and portfolio demonstration. They do not represent a real company or real customers.

## Dashboard Preview

The following image is the project's Power BI dashboard interface preview.

![E-Commerce Power BI Dashboard Preview](power_bi/dashboard_preview.png)

## Project Workflow

The workflow below shows the end-to-end process, from source data to business insights.

![E-Commerce Analytics Workflow](https://raw.githubusercontent.com/Zohaibcode740/ecommerce-sales-data-analytics/main/docs/workflow.svg)

## Business Problem

Business stakeholders need a clear view of sales performance and profitability across 2024–2025. This project explores questions such as:

- How are revenue, profit and order volume changing over time?
- Which product categories contribute most to sales and profit?
- Which customers generate the highest value?
- How do sales channels and regions perform?
- What can delivery and order-status data reveal about operations?
- How should cancelled orders and returns affect reported performance?

## Tools & Technologies

| Tool | Role in the project |
|---|---|
| Microsoft Excel | Initial data inspection, profiling and workbook-based analysis |
| PostgreSQL | Data loading, data-quality checks, analytical SQL and views |
| Python (Pandas, NumPy) | Data cleaning, transformation, feature engineering and KPI exports |
| Power BI | Data modelling, DAX measures and dashboard design |

## Repository Structure

```text
ecommerce-sales-data-analytics/
├── data/
│   ├── orders_raw.csv
│   ├── order_items_raw.csv
│   ├── customers.csv
│   ├── products.csv
│   ├── orders_clean.csv
│   ├── order_items_clean.csv
│   └── data_dictionary.csv
├── docs/
│   └── workflow.svg
├── outputs/
│   ├── sales_fact.csv
│   ├── monthly_kpis.csv
│   ├── category_performance.csv
│   ├── customer_performance.csv
│   └── initial_insights.md
├── power_bi/
│   ├── dashboard_preview.png
│   └── dashboard_spec.md
├── python/
│   └── analyze_sales.py
├── sql/
│   └── analysis.sql
├── Ecommerce_Analytics_Workbook.xlsx
└── README.md
```

## End-to-End Workflow

1. **Understand the data:** Inspect orders, order items, customers and products in Excel. Review the data dictionary and identify quality issues.
2. **Audit with SQL:** Load the source tables into PostgreSQL and run the checks and analytical queries in `sql/analysis.sql`.
3. **Clean and transform with Python:** Run the Python pipeline to prepare the sales fact table and supporting KPI outputs.
4. **Build the dashboard:** Use `outputs/sales_fact.csv` as the Power BI input and follow `power_bi/dashboard_spec.md` for the model, measures and report pages.
5. **Validate results:** Reconcile key metrics across Excel, SQL, Python and Power BI before drawing conclusions.
6. **Communicate insights:** Use the exported summaries and dashboard to explain performance, patterns and limitations.

## How to Run the Python Pipeline

**Requirements:** Python 3.10 or later.

Install dependencies:

```bash
pip install pandas numpy
```

Run from the repository root:

```bash
python python/analyze_sales.py
```

The script generates the analytical outputs in the `outputs/` directory.

## Key Metrics

- **Gross Sales:** Quantity × Unit Price
- **Discount Amount:** Gross Sales × Discount Rate
- **Net Sales:** Gross Sales − Discount Amount
- **Cost:** Quantity × Unit Cost
- **Profit:** Net Sales − Cost
- **Profit Margin:** Profit ÷ Net Sales
- **Average Order Value (AOV):** Net Sales ÷ Distinct non-cancelled orders

## Important Analytical Assumptions & Limitations

- Cancelled orders are excluded from the revenue and profit fact output.
- Returned orders are retained in this learning dataset. A production-grade analysis should apply an explicit returns/refunds policy and calculate returns-adjusted revenue and profit.
- The data is synthetic; findings are examples for demonstrating analytical methods, not real-world business claims.
- Metric definitions and filters should be kept consistent when comparing outputs across tools.

## Further Improvements

- Build a formal star schema with a dedicated Date dimension and surrogate keys.
- Add customer cohort retention and RFM segmentation.
- Calculate month-over-month and year-over-year growth.
- Develop returns-adjusted revenue and profit measures.
- Investigate discount effectiveness without treating correlation as causation.
- Add regional row-level security and customer drill-through pages.
- Publish a fully interactive Power BI report file when the report build is complete.

## Project Files

- [Excel Analytics Workbook](Ecommerce_Analytics_Workbook.xlsx)
- [SQL Analysis](sql/analysis.sql)
- [Python Pipeline](python/analyze_sales.py)
- [Power BI Dashboard Specification](power_bi/dashboard_spec.md)
- [Initial Insights](outputs/initial_insights.md)

---

**Created as an advanced data analytics learning and portfolio project.**

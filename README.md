# E-Commerce Sales & Profitability Analytics (Advanced)

## Scenario
You are the analyst for a fictional Pakistan-based multi-channel retailer. Leadership wants to understand revenue, profitability, customer repeat behavior, product mix, channel performance and delivery operations across 2024–2025. All data is synthetic; it is not real company/customer data.

## Files
- `data/orders_raw.csv`, `data/order_items_raw.csv`: intentionally imperfect source extracts.
- `data/customers.csv`, `data/products.csv`: dimensions.
- `data/orders_clean.csv`, `data/order_items_clean.csv`: quick-start cleaned tables.
- `python/analyze_sales.py`: cleaning, joins, feature engineering and KPI exports.
- `sql/analysis.sql`: PostgreSQL audit, analytical view and business queries.
- `power_bi/dashboard_spec.md`: model, DAX measures and dashboard build guide.

## Suggested workflow
1. Inspect CSVs in Excel. Use filters, conditional formatting and Power Query profiling.
2. Load the four source tables into PostgreSQL. Run the data-quality audit in `sql/analysis.sql`.
3. Run the Python pipeline: `python python/analyze_sales.py` from this folder.
4. Connect Power BI to `outputs/sales_fact.csv` (or reproduce the view from SQL).
5. Build the report using the dashboard specification.
6. Validate totals across Excel, SQL, Python and Power BI. Document any differences.

## Important metric definitions
- Gross sales = quantity × unit price.
- Discount amount = gross sales × discount rate.
- Net sales = gross sales − discount amount.
- Cost = quantity × unit cost.
- Profit = net sales − cost.
- Profit margin = profit / net sales.
- AOV = net sales / distinct non-cancelled orders.
- Cancelled orders are excluded from revenue/profit KPIs. Returned orders are retained in this learning dataset; in a real business, returns must be treated with a formal refund/return accounting policy. This is a deliberate analytical limitation to investigate.

## Run Python
Requires Python 3.10+ and pandas/numpy:
`pip install pandas numpy`
`python python/analyze_sales.py`

## Advanced challenges
- Create a proper star schema with a Date dimension and surrogate keys.
- Implement cohort retention and RFM segmentation.
- Compare month-over-month growth and year-over-year growth.
- Quantify discount elasticity (carefully; correlation is not causation).
- Build a returns-adjusted revenue measure.
- Add row-level security by region and a drill-through customer page.

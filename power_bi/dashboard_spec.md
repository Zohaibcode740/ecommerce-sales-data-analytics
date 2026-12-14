# Power BI Dashboard Build Specification

## Data model
Use `sales_fact.csv` produced by the Python pipeline as the fact table. For a stronger star schema, load Customers and Products separately and remove repeated descriptive columns from the fact. Create a Date table and relate it 1:* to `sales_fact[order_date]`. Keep dimensions single-direction filtering into the fact.

Recommended dimensions:
- DimDate: Date, Year, Month Number, Month, Year-Month, Quarter
- DimCustomer: customer_id, segment, city
- DimProduct: product_id, product_name, category
- DimChannel: sales_channel
- DimRegion: region

## Core DAX measures
```DAX
Revenue = SUM(sales_fact[net_sales_pkr])
Profit = SUM(sales_fact[profit_pkr])
Orders = DISTINCTCOUNT(sales_fact[order_id])
Units Sold = SUM(sales_fact[quantity])
AOV = DIVIDE([Revenue], [Orders])
Profit Margin = DIVIDE([Profit], [Revenue])
Discount Amount = SUM(sales_fact[discount_amount_pkr])
Gross Sales = SUM(sales_fact[gross_sales_pkr])
Delivered Orders =
    CALCULATE([Orders], sales_fact[order_status] = "Delivered")
Cancelled Orders =
    CALCULATE([Orders], sales_fact[order_status] = "Cancelled")
Return Orders =
    CALCULATE([Orders], sales_fact[order_status] = "Returned")
Repeat Customers =
    COUNTROWS(
        FILTER(
            VALUES(sales_fact[customer_id]),
            CALCULATE(DISTINCTCOUNT(sales_fact[order_id])) >= 2
        )
    )
Customers = DISTINCTCOUNT(sales_fact[customer_id])
Repeat Customer Rate = DIVIDE([Repeat Customers], [Customers])
Revenue PY =
    CALCULATE([Revenue], SAMEPERIODLASTYEAR(DimDate[Date]))
Revenue YoY % = DIVIDE([Revenue] - [Revenue PY], [Revenue PY])
```
Note: The fact export excludes cancelled orders for the Python output. If you need cancellation KPIs, connect to the full cleaned joined dataset before the `order_status <> Cancelled` filter or create a separate order-level fact. Do not expect the cancelled-order measure to return a meaningful count from the filtered sales_fact.

## Page 1 — Executive Overview
- KPI cards: Revenue, Profit, Profit Margin, Orders, AOV.
- Line chart: Revenue by Month.
- Clustered bar: Revenue and Profit by Category.
- Donut: Revenue by Sales Channel.
- Slicers: Year, Region, Segment, Category, Channel.

## Page 2 — Product & Discount
- Matrix: Category > Product with Revenue, Profit, Margin, Units.
- Scatter: Discount Rate vs Profit Margin (size = Revenue).
- Bar: Top 10 products by Profit.
- Add conditional formatting to low-margin products.

## Page 3 — Customer Analytics
- KPI: Customers, Repeat Customer Rate, AOV.
- Bar: Revenue by Segment and City.
- Table: Customer, Orders, Revenue, Profit.
- Optional cohort heatmap using first purchase month and subsequent active months.

## Page 4 — Operations
- Average and P90 shipping days by Region.
- Orders by status (use complete order-level source).
- Delivery days distribution.
- Highlight regions with long delivery times.

## Design rules
- Use PKR consistently; display as `₨ #,##0` or `₨ #,##0.0K`.
- Keep one clear message per visual. Avoid 3D charts.
- Add dynamic titles and report refresh date.
- Add drill-through from category to product and from segment to customer.
- Validate every KPI against SQL output before presenting.

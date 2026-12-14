# Initial Findings (synthetic dataset; reproducible)

- Net sales (excluding cancelled orders): **₨260,246,967**
- Gross profit: **₨79,605,938**
- Profit margin: **30.6%**
- Non-cancelled orders: **4,715**
- Average order value: **₨55,196**
- Highest-revenue category: **Electronics** (₨80,768,062)
- Lowest-margin category: **Electronics** (29.5%)
- Highest-revenue month: **2024-08** (₨12,675,627)

## How to interpret
These are baseline descriptive results, not causal explanations. Investigate why the leading category performs well, whether the lowest-margin category is discount-heavy, and whether high revenue translates into high profit. Returned orders remain included in revenue/profit in this starter definition, so build a returns-adjusted view before treating the figures as financial reporting.

## Learning tasks
1. Reconcile the total sales by month across Python, SQL and Power BI.
2. Compare category revenue rank with category profit rank.
3. Calculate repeat-customer rate at customer grain (not line-item grain).
4. Create a returns-adjusted revenue/profit measure and explain your policy.
5. Test whether discounts are associated with lower margins; do not claim causality without a suitable design.

from pathlib import Path
import pandas as pd
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
OUT = ROOT / "outputs"
OUT.mkdir(exist_ok=True)

orders = pd.read_csv(DATA / "orders_raw.csv", parse_dates=["order_date"])
items = pd.read_csv(DATA / "order_items_raw.csv")
customers = pd.read_csv(DATA / "customers.csv")
products = pd.read_csv(DATA / "products.csv")

# 1) Data quality checks
print("Orders duplicate IDs:", orders.order_id.duplicated().sum())
print("Order-line duplicate IDs:", items.order_line_id.duplicated().sum())
print("Invalid quantities:", (items.quantity <= 0).sum())
print("Invalid prices:", (items.unit_price_pkr <= 0).sum())
print("Invalid discounts:", (~items.discount_rate.between(0, 1)).sum())

# 2) Clean data
orders["region"] = orders["region"].fillna("Unknown")
orders = orders[orders.customer_id.isin(customers.customer_id)].copy()
items = items.drop_duplicates("order_line_id")
items = items[(items.quantity > 0) & (items.unit_price_pkr > 0) &
              (items.discount_rate.between(0, 1))].copy()

# 3) Join facts to dimensions
df = (items.merge(orders, on="order_id", how="inner", validate="many_to_one")
      .merge(products, on="product_id", how="left", validate="many_to_one")
      .merge(customers[["customer_id", "segment", "city"]], on="customer_id",
             how="left", validate="many_to_one"))

df["gross_sales_pkr"] = df["quantity"] * df["unit_price_pkr"]
df["discount_amount_pkr"] = df["gross_sales_pkr"] * df["discount_rate"]
df["net_sales_pkr"] = df["gross_sales_pkr"] - df["discount_amount_pkr"]
df["cost_pkr"] = df["quantity"] * df["unit_cost_pkr"]
df["profit_pkr"] = df["net_sales_pkr"] - df["cost_pkr"]
df["profit_margin"] = np.where(df.net_sales_pkr != 0, df.profit_pkr / df.net_sales_pkr, 0)
df["order_month"] = df.order_date.dt.to_period("M").astype(str)

# Business KPI convention: revenue/profit exclude cancelled orders.
valid = df[df.order_status != "Cancelled"].copy()
valid.to_csv(OUT / "sales_fact.csv", index=False)

monthly = valid.groupby("order_month", as_index=False).agg(
    revenue_pkr=("net_sales_pkr", "sum"),
    profit_pkr=("profit_pkr", "sum"),
    orders=("order_id", "nunique"),
    units=("quantity", "sum"))
monthly["aov_pkr"] = monthly.revenue_pkr / monthly.orders
monthly.to_csv(OUT / "monthly_kpis.csv", index=False)

category = valid.groupby("category", as_index=False).agg(
    revenue_pkr=("net_sales_pkr", "sum"),
    profit_pkr=("profit_pkr", "sum"),
    units=("quantity", "sum"))
category["profit_margin"] = category.profit_pkr / category.revenue_pkr
category.to_csv(OUT / "category_performance.csv", index=False)

customer = valid.groupby("customer_id", as_index=False).agg(
    revenue_pkr=("net_sales_pkr", "sum"),
    orders=("order_id", "nunique"),
    profit_pkr=("profit_pkr", "sum"))
customer.to_csv(OUT / "customer_performance.csv", index=False)

print("\\nTop categories by revenue:")
print(category.sort_values("revenue_pkr", ascending=False).to_string(index=False))
print("\\nOverall revenue PKR:", round(valid.net_sales_pkr.sum(), 2))
print("Overall profit PKR:", round(valid.profit_pkr.sum(), 2))
print("Distinct orders:", valid.order_id.nunique())
print("Average order value PKR:", round(valid.net_sales_pkr.sum()/valid.order_id.nunique(), 2))

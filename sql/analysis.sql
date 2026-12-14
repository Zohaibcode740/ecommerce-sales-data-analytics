-- SQL dialect: PostgreSQL
-- Load the four CSVs into tables with matching names:
-- orders_raw, order_items_raw, customers, products

-- 1. Data quality audit
SELECT COUNT(*) AS rows, COUNT(DISTINCT order_line_id) AS unique_lines
FROM order_items_raw;

SELECT
  SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END) AS invalid_quantity,
  SUM(CASE WHEN unit_price_pkr <= 0 THEN 1 ELSE 0 END) AS invalid_price,
  SUM(CASE WHEN discount_rate NOT BETWEEN 0 AND 1 THEN 1 ELSE 0 END) AS invalid_discount
FROM order_items_raw;

-- 2. Build a cleaned analytical fact view
CREATE OR REPLACE VIEW vw_sales AS
WITH clean_items AS (
  SELECT DISTINCT ON (order_line_id) *
  FROM order_items_raw
  WHERE quantity > 0
    AND unit_price_pkr > 0
    AND discount_rate BETWEEN 0 AND 1
  ORDER BY order_line_id
),
clean_orders AS (
  SELECT o.*
  FROM orders_raw o
  JOIN customers c ON c.customer_id = o.customer_id
)
SELECT
  i.order_line_id, o.order_id, o.customer_id, o.order_date,
  DATE_TRUNC('month', o.order_date)::date AS order_month,
  o.sales_channel, o.region, o.order_status, o.shipping_days,
  i.product_id, p.product_name, p.category, c.segment, c.city,
  i.quantity, i.unit_price_pkr, i.discount_rate,
  i.quantity * i.unit_price_pkr AS gross_sales_pkr,
  i.quantity * i.unit_price_pkr * i.discount_rate AS discount_amount_pkr,
  i.quantity * i.unit_price_pkr * (1-i.discount_rate) AS net_sales_pkr,
  i.quantity * p.unit_cost_pkr AS cost_pkr,
  i.quantity * i.unit_price_pkr * (1-i.discount_rate)
    - i.quantity * p.unit_cost_pkr AS profit_pkr
FROM clean_items i
JOIN clean_orders o USING (order_id)
JOIN products p USING (product_id)
JOIN customers c USING (customer_id);

-- 3. Monthly executive KPIs (exclude cancelled orders)
SELECT order_month,
       ROUND(SUM(net_sales_pkr)::numeric,2) AS revenue_pkr,
       ROUND(SUM(profit_pkr)::numeric,2) AS profit_pkr,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(net_sales_pkr)/NULLIF(COUNT(DISTINCT order_id),0),2) AS aov_pkr
FROM vw_sales
WHERE order_status <> 'Cancelled'
GROUP BY order_month
ORDER BY order_month;

-- 4. Product/category profitability
SELECT category,
       ROUND(SUM(net_sales_pkr)::numeric,2) AS revenue_pkr,
       ROUND(SUM(profit_pkr)::numeric,2) AS profit_pkr,
       ROUND(SUM(profit_pkr)/NULLIF(SUM(net_sales_pkr),0)*100,2) AS margin_pct
FROM vw_sales
WHERE order_status <> 'Cancelled'
GROUP BY category
ORDER BY revenue_pkr DESC;

-- 5. Channel performance
SELECT sales_channel,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(net_sales_pkr)::numeric,2) AS revenue_pkr,
       ROUND(SUM(profit_pkr)::numeric,2) AS profit_pkr
FROM vw_sales
WHERE order_status <> 'Cancelled'
GROUP BY sales_channel
ORDER BY revenue_pkr DESC;

-- 6. Repeat customer rate
WITH customer_orders AS (
  SELECT customer_id, COUNT(DISTINCT order_id) AS order_count
  FROM vw_sales
  WHERE order_status <> 'Cancelled'
  GROUP BY customer_id
)
SELECT
  COUNT(*) AS customers,
  SUM(CASE WHEN order_count >= 2 THEN 1 ELSE 0 END) AS repeat_customers,
  ROUND(100.0 * SUM(CASE WHEN order_count >= 2 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*),0),2) AS repeat_customer_pct
FROM customer_orders;

-- 7. Shipping SLA
SELECT region,
       ROUND(AVG(shipping_days)::numeric,2) AS avg_shipping_days,
       PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY shipping_days) AS p90_shipping_days
FROM vw_sales
WHERE order_status = 'Delivered' AND shipping_days IS NOT NULL
GROUP BY region
ORDER BY avg_shipping_days DESC;

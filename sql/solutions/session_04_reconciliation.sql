-- Instructor supplement for Lab 4. Run after the mart DDL and load scripts.
-- These are five example reconciliation queries for sql/student/04_data_mart.sql.

-- 1. One fact row per CORE order item.
SELECT (SELECT COUNT(*) FROM core.order_items) AS core_items,
       (SELECT COUNT(*) FROM mart.fact_sales) AS mart_facts,
       (SELECT COUNT(*) FROM core.order_items) -
       (SELECT COUNT(*) FROM mart.fact_sales) AS difference;

-- 2. Fact keys and amounts match source order items.
SELECT COUNT(*) AS mismatched_items
FROM core.order_items oi
FULL OUTER JOIN mart.fact_sales f USING (order_item_id)
WHERE oi.order_item_id IS NULL OR f.order_item_id IS NULL
   OR oi.order_id IS DISTINCT FROM f.order_id
   OR oi.quantity IS DISTINCT FROM f.quantity
   OR (oi.quantity * oi.unit_price - oi.discount_amount)
      IS DISTINCT FROM f.net_amount;

-- 3. Completed order revenue equals completed MART net amount.
SELECT (SELECT COALESCE(SUM(order_total), 0)
        FROM core.orders WHERE status = 'completed') AS core_revenue,
       (SELECT COALESCE(SUM(f.net_amount), 0)
        FROM mart.fact_sales f
        JOIN mart.dim_order_status s USING (order_status_sk)
        WHERE s.order_status = 'completed') AS mart_revenue,
       (SELECT COALESCE(SUM(order_total), 0)
        FROM core.orders WHERE status = 'completed') -
       (SELECT COALESCE(SUM(f.net_amount), 0)
        FROM mart.fact_sales f
        JOIN mart.dim_order_status s USING (order_status_sk)
        WHERE s.order_status = 'completed') AS difference;

-- 4. Customer and product dimension coverage.
SELECT (SELECT COUNT(*) FROM core.customers) AS core_customers,
       (SELECT COUNT(*) FROM mart.dim_customer) AS mart_customers,
       (SELECT COUNT(*) FROM core.products) AS core_products,
       (SELECT COUNT(*) FROM mart.dim_product) AS mart_products;

-- 5. Monthly completed revenue from CORE and MART.
WITH core_monthly AS (
  SELECT date_trunc('month', order_date)::date AS month,
         SUM(order_total) AS revenue
  FROM core.orders
  WHERE status = 'completed'
  GROUP BY 1
), mart_monthly AS (
  SELECT date_trunc('month', d.full_date)::date AS month,
         SUM(f.net_amount) AS revenue
  FROM mart.fact_sales f
  JOIN mart.dim_date d USING (date_key)
  JOIN mart.dim_order_status s USING (order_status_sk)
  WHERE s.order_status = 'completed'
  GROUP BY 1
)
SELECT COALESCE(c.month, m.month) AS month,
       COALESCE(c.revenue, 0) AS core_revenue,
       COALESCE(m.revenue, 0) AS mart_revenue,
       COALESCE(c.revenue, 0) - COALESCE(m.revenue, 0) AS difference
FROM core_monthly c
FULL OUTER JOIN mart_monthly m USING (month)
ORDER BY month;

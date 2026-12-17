-- 05_cte_window_customer_cohort.sql
SET search_path TO core, public;

-- KPI by day with CTE
WITH daily AS (
  SELECT order_date::date AS report_date,
         COUNT(*) FILTER (WHERE status='completed') AS completed_orders,
         SUM(order_total) FILTER (WHERE status='completed') AS total_revenue,
         COUNT(DISTINCT customer_id) FILTER (WHERE status='completed') AS active_customers
  FROM orders
  GROUP BY 1
)
SELECT *, SUM(total_revenue) OVER (ORDER BY report_date) AS running_revenue
FROM daily
ORDER BY report_date;

-- Product ranking within category
SELECT category_name, product_id, product_name, revenue,
       DENSE_RANK() OVER (PARTITION BY category_name ORDER BY revenue DESC) AS category_rank
FROM (
  SELECT c.category_name,p.product_id,p.product_name,
         SUM(oi.quantity*oi.unit_price-oi.discount_amount) AS revenue
  FROM orders o
  JOIN order_items oi ON oi.order_id=o.order_id
  JOIN products p ON p.product_id=oi.product_id
  JOIN categories c ON c.category_id=p.category_id
  WHERE o.status='completed'
  GROUP BY c.category_name,p.product_id,p.product_name
) x;

-- Customer RFM-like dataset
WITH customer_orders AS (
  SELECT customer_id,
         MIN(order_date)::date AS first_purchase_date,
         MAX(order_date)::date AS last_purchase_date,
         COUNT(*) FILTER (WHERE status='completed') AS frequency,
         SUM(order_total) FILTER (WHERE status='completed') AS monetary
  FROM orders GROUP BY customer_id
)
SELECT c.customer_id,c.full_name,c.customer_segment,
       co.first_purchase_date,co.last_purchase_date,co.frequency,co.monetary
FROM customers c JOIN customer_orders co USING(customer_id);

-- Cohort: acquisition month × order month
WITH first_order AS (
  SELECT customer_id, date_trunc('month', MIN(order_date))::date AS cohort_month
  FROM orders WHERE status='completed' GROUP BY customer_id
), activity AS (
  SELECT o.customer_id, f.cohort_month,
         date_trunc('month',o.order_date)::date AS activity_month
  FROM orders o JOIN first_order f USING(customer_id)
  WHERE o.status='completed'
)
SELECT cohort_month, activity_month,
       COUNT(DISTINCT customer_id) AS active_customers
FROM activity
GROUP BY cohort_month,activity_month
ORDER BY cohort_month,activity_month;

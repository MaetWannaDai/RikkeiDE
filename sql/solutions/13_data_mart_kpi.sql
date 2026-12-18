-- 13_data_mart_kpi.sql
SELECT d.year_num,d.month_num,
       SUM(f.net_amount) FILTER (WHERE os.order_status='completed') AS revenue,
       COUNT(DISTINCT f.order_id) FILTER (WHERE os.order_status='completed') AS orders,
       COUNT(DISTINCT f.customer_sk) FILTER (WHERE os.order_status='completed') AS active_customers
FROM mart.fact_sales f
JOIN mart.dim_date d USING(date_key)
JOIN mart.dim_order_status os USING(order_status_sk)
GROUP BY d.year_num,d.month_num
ORDER BY d.year_num,d.month_num;

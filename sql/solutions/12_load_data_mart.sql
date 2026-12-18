-- 12_load_data_mart.sql
TRUNCATE mart.fact_sales, mart.dim_customer, mart.dim_product, mart.dim_payment_method, mart.dim_order_status RESTART IDENTITY CASCADE;

INSERT INTO mart.dim_date(date_key,full_date,day_of_month,month_num,month_name,quarter_num,year_num,is_weekend)
SELECT to_char(d,'YYYYMMDD')::int, d::date, extract(day from d), extract(month from d),
       trim(to_char(d,'Month')), extract(quarter from d), extract(year from d), extract(isodow from d) IN (6,7)
FROM generate_series('2025-01-01'::date,'2027-12-31'::date,'1 day') d
ON CONFLICT (date_key) DO NOTHING;

INSERT INTO mart.dim_customer(customer_id,full_name,city,customer_segment,status)
SELECT customer_id,full_name,city,customer_segment,status FROM core.customers;

INSERT INTO mart.dim_product(product_id,product_name,category_id,category_name)
SELECT p.product_id,p.product_name,p.category_id,c.category_name
FROM core.products p JOIN core.categories c USING(category_id);

INSERT INTO mart.dim_payment_method(payment_method)
VALUES ('cash'),('bank_transfer'),('card'),('e_wallet') ON CONFLICT DO NOTHING;
INSERT INTO mart.dim_order_status(order_status)
VALUES ('pending'),('confirmed'),('shipped'),('completed'),('cancelled') ON CONFLICT DO NOTHING;

INSERT INTO mart.fact_sales(order_item_id,order_id,date_key,customer_sk,product_sk,payment_method_sk,order_status_sk,quantity,unit_price,discount_amount,gross_amount,net_amount)
SELECT oi.order_item_id,o.order_id,to_char(o.order_date,'YYYYMMDD')::int,
       dc.customer_sk,dp.product_sk,dpm.payment_method_sk,dos.order_status_sk,
       oi.quantity,oi.unit_price,oi.discount_amount,
       oi.quantity*oi.unit_price,
       oi.quantity*oi.unit_price-oi.discount_amount
FROM core.order_items oi
JOIN core.orders o USING(order_id)
JOIN mart.dim_customer dc ON dc.customer_id=o.customer_id
JOIN mart.dim_product dp ON dp.product_id=oi.product_id
JOIN mart.dim_order_status dos ON dos.order_status=o.status
LEFT JOIN LATERAL (
  SELECT payment_method FROM core.payments p WHERE p.order_id=o.order_id ORDER BY payment_date DESC LIMIT 1
) lp ON true
LEFT JOIN mart.dim_payment_method dpm ON dpm.payment_method=lp.payment_method
ON CONFLICT (order_item_id) DO NOTHING;

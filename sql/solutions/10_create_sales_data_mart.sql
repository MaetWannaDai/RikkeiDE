-- 10_create_sales_data_mart.sql
CREATE SCHEMA IF NOT EXISTS mart;

CREATE TABLE IF NOT EXISTS mart.dim_date (
  date_key INTEGER PRIMARY KEY,
  full_date DATE NOT NULL UNIQUE,
  day_of_month SMALLINT NOT NULL,
  month_num SMALLINT NOT NULL,
  month_name VARCHAR(20) NOT NULL,
  quarter_num SMALLINT NOT NULL,
  year_num SMALLINT NOT NULL,
  is_weekend BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS mart.dim_customer (
  customer_sk BIGSERIAL PRIMARY KEY,
  customer_id VARCHAR(12) NOT NULL UNIQUE,
  full_name VARCHAR(150) NOT NULL,
  city VARCHAR(100),
  customer_segment VARCHAR(30),
  status VARCHAR(20)
);
CREATE TABLE IF NOT EXISTS mart.dim_product (
  product_sk BIGSERIAL PRIMARY KEY,
  product_id VARCHAR(12) NOT NULL UNIQUE,
  product_name VARCHAR(200) NOT NULL,
  category_id VARCHAR(10),
  category_name VARCHAR(120)
);
CREATE TABLE IF NOT EXISTS mart.dim_payment_method (
  payment_method_sk SMALLSERIAL PRIMARY KEY,
  payment_method VARCHAR(30) NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS mart.dim_order_status (
  order_status_sk SMALLSERIAL PRIMARY KEY,
  order_status VARCHAR(20) NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS mart.fact_sales (
  sales_key BIGSERIAL PRIMARY KEY,
  order_item_id VARCHAR(16) NOT NULL UNIQUE,
  order_id VARCHAR(12) NOT NULL,
  date_key INTEGER NOT NULL REFERENCES mart.dim_date(date_key),
  customer_sk BIGINT NOT NULL REFERENCES mart.dim_customer(customer_sk),
  product_sk BIGINT NOT NULL REFERENCES mart.dim_product(product_sk),
  payment_method_sk SMALLINT REFERENCES mart.dim_payment_method(payment_method_sk),
  order_status_sk SMALLINT NOT NULL REFERENCES mart.dim_order_status(order_status_sk),
  quantity INTEGER NOT NULL,
  unit_price NUMERIC(14,2) NOT NULL,
  discount_amount NUMERIC(14,2) NOT NULL,
  gross_amount NUMERIC(14,2) NOT NULL,
  net_amount NUMERIC(14,2) NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_fact_sales_date ON mart.fact_sales(date_key);
CREATE INDEX IF NOT EXISTS idx_fact_sales_customer ON mart.fact_sales(customer_sk);
CREATE INDEX IF NOT EXISTS idx_fact_sales_product ON mart.fact_sales(product_sk);

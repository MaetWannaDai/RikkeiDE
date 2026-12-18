-- Buổi 4
-- TODO: Xác định grain trước khi viết DDL.
	-- GRAIN: one row per order_item (1 dòng fact = 1 sản phẩm trong 1 đơn hàng).

-- TODO: Tạo dim_date, dim_customer, dim_product, dim_payment_method, dim_order_status.
CREATE TABLE IF NOT EXISTS dim_customer (
  customer_key SERIAL PRIMARY KEY,
  customer_id VARCHAR(12) UNIQUE NOT NULL,
  full_name VARCHAR(150),
  email VARCHAR(100),
  start_date DATE,
  end_date DATE,
  is_current BOOLEAN DEFAULT TRUE
);
CREATE TABLE IF NOT EXISTS dim_product (
  product_key SERIAL PRIMARY KEY,
  product_id VARCHAR(12) UNIQUE NOT NULL,
  product_name VARCHAR(200),
  category_name VARCHAR(100),
  price NUMERIC(12,2),
  start_date DATE,
  end_date DATE,
  is_current BOOLEAN DEFAULT TRUE
);
CREATE TABLE IF NOT EXISTS dim_payment_method (
  payment_method_key SERIAL PRIMARY KEY,
  payment_method VARCHAR(50) UNIQUE NOT NULL
);
CREATE TABLE IF NOT EXISTS dim_order_status (
  order_status_key SERIAL PRIMARY KEY,
  order_status VARCHAR(20) UNIQUE NOT NULL
);


-- TODO: Tạo fact_sales và script load.
CREATE TABLE IF NOT EXISTS fact_sales (
  sale_key SERIAL PRIMARY KEY,
  order_id VARCHAR(12) NOT NULL,  -- degenerate dimension
  date_key INTEGER NOT NULL REFERENCES dim_date(date_key),
  customer_key INTEGER REFERENCES dim_customer(customer_key),
  product_key INTEGER REFERENCES dim_product(product_key),
  payment_method_key INTEGER REFERENCES dim_payment_method(payment_method_key),
  order_status_key INTEGER REFERENCES dim_order_status(order_status_key),
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  unit_price NUMERIC(12,2) NOT NULL,
  revenue NUMERIC(12,2) NOT NULL,
  discount NUMERIC(12,2) DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW()
);

-- TODO: Viết 5 query đối soát OLTP ↔ Data Mart.


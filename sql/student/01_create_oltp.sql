CREATE TABLE "products" (
  "product_id" interger PRIMARY KEY,
  "category_id" interger NOT NULL,
  "unit_price" numeric(14,2),
  "cost_price" numeric(14,2),
  "updated_at" timestamp
);

CREATE TABLE "customers" (
  "customer_id" integer UNIQUE PRIMARY KEY,
  "email" varchar UNIQUE,
  "updated_at" timestamp
);

CREATE TABLE "orders" (
  "order_id" interger PRIMARY KEY,
  "customer_id" interger,
  "order_status" varchar NOT NULL,
  "order_date" timestamp,
  "updated_at" timestamp
);

CREATE TABLE "order_items" (
  "order_item_id" interger PRIMARY KEY,
  "order_id" interger,
  "product_id" interger,
  "discount" numeric(14,2),
  "quantity" interger,
  "updated_at" timestamp
);

CREATE TABLE "payments" (
  "payment_id" interger PRIMARY KEY,
  "order_id" interger,
  "status" varchar,
  "payment_date" timestamp,
  "payment_method" varchar NOT NULL,
  "amount" numeric(14,2),
  "updated_at" timestamp
);

CREATE TABLE "categories" (
  "category_id" interger PRIMARY KEY,
  "updated_at" timestamp
);

COMMENT ON COLUMN "products"."unit_price" IS 'CHECK discount >= 0';

COMMENT ON COLUMN "products"."cost_price" IS 'CHECK discount >= 0';

COMMENT ON COLUMN "order_items"."discount" IS 'CHECK discount >= 0';

COMMENT ON COLUMN "order_items"."quantity" IS 'CHECK quantity > 0';

COMMENT ON COLUMN "payments"."payment_date" IS 'CHECK payment_date >= order_date';

ALTER TABLE "orders" ADD FOREIGN KEY ("customer_id") REFERENCES "customers" ("customer_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "order_items" ADD FOREIGN KEY ("order_id") REFERENCES "orders" ("order_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "products" ADD FOREIGN KEY ("category_id") REFERENCES "categories" ("category_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "order_items" ADD FOREIGN KEY ("product_id") REFERENCES "products" ("product_id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "payments" ADD FOREIGN KEY ("order_id") REFERENCES "orders" ("order_id") DEFERRABLE INITIALLY IMMEDIATE;

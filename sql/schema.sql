-- =========================================================
-- Olist E-Commerce Database Schema
-- =========================================================

-- customers: one row per (order-level) customer record
CREATE TABLE customers (
    customer_id             TEXT PRIMARY KEY,
    customer_unique_id      TEXT NOT NULL,
    customer_zip_code_prefix TEXT,
    customer_city           TEXT,
    customer_state          TEXT
);

-- sellers: one row per seller
CREATE TABLE sellers (
    seller_id             TEXT PRIMARY KEY,
    seller_zip_code_prefix TEXT,
    seller_city           TEXT,
    seller_state          TEXT
);

-- category_translation: Portuguese -> English category names
CREATE TABLE category_translation (
    product_category_name         TEXT PRIMARY KEY,
    product_category_name_english TEXT
);

-- products: one row per product
CREATE TABLE products (
    product_id                  TEXT PRIMARY KEY,
    product_category_name       TEXT,
    product_name_lenght         INTEGER,
    product_description_lenght  INTEGER,
    product_photos_qty          INTEGER,
    product_weight_g            INTEGER,
    product_length_cm           INTEGER,
    product_height_cm           INTEGER,
    product_width_cm            INTEGER,
    FOREIGN KEY (product_category_name)
        REFERENCES category_translation (product_category_name)
);

-- orders: one row per order
CREATE TABLE orders (
    order_id                      TEXT PRIMARY KEY,
    customer_id                   TEXT NOT NULL,
    order_status                  TEXT,
    order_purchase_timestamp      TEXT,
    order_approved_at             TEXT,
    order_delivered_carrier_date  TEXT,
    order_delivered_customer_date TEXT,
    order_estimated_delivery_date TEXT,
    FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id)
);

-- order_items: one row per item within an order (one-to-many with orders)
CREATE TABLE order_items (
    order_id            TEXT NOT NULL,
    order_item_id        INTEGER NOT NULL,
    product_id           TEXT NOT NULL,
    seller_id            TEXT NOT NULL,
    shipping_limit_date  TEXT,
    price                 REAL,
    freight_value         REAL,
    PRIMARY KEY (order_id, order_item_id),
    FOREIGN KEY (order_id)   REFERENCES orders (order_id),
    FOREIGN KEY (product_id) REFERENCES products (product_id),
    FOREIGN KEY (seller_id)  REFERENCES sellers (seller_id)
);

-- order_payments: one row per payment on an order (one-to-many with orders)
CREATE TABLE order_payments (
    order_id             TEXT NOT NULL,
    payment_sequential    INTEGER NOT NULL,
    payment_type          TEXT,
    payment_installments   INTEGER,
    payment_value          REAL,
    PRIMARY KEY (order_id, payment_sequential),
    FOREIGN KEY (order_id) REFERENCES orders (order_id)
);

-- order_reviews: one row per review left on an order
-- NOTE: review_id is NOT globally unique in the raw data -- the same
-- review_id occasionally appears against different order_ids. Verified
-- by checking the CSV directly. So the real primary key is the
-- (review_id, order_id) pair, not review_id alone.
CREATE TABLE order_reviews (
    review_id                TEXT NOT NULL,
    order_id                 TEXT NOT NULL,
    review_score              INTEGER,
    review_comment_title       TEXT,
    review_comment_message     TEXT,
    review_creation_date        TEXT,
    review_answer_timestamp     TEXT,
    PRIMARY KEY (review_id, order_id),
    FOREIGN KEY (order_id) REFERENCES orders (order_id)
);
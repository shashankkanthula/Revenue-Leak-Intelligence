-- ============================================================================
-- OLIST E-COMMERCE DATABASE SCHEMA
-- Revenue Leak Intelligence System
-- ============================================================================

-- DROP DATABASE IF EXISTS olist_ecommerce;
CREATE DATABASE IF NOT EXISTS olist_ecommerce CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE olist_ecommerce;

-- ============================================================================
-- TABLE: customers
-- Customer demographic and location information
-- ============================================================================
CREATE TABLE IF NOT EXISTS customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50) NOT NULL,
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state CHAR(2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- Indexes for performance
    INDEX idx_customer_unique (customer_unique_id),
    INDEX idx_customer_state (customer_state),
    INDEX idx_customer_city (customer_city),
    INDEX idx_zip_prefix (customer_zip_code_prefix)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- TABLE: orders
-- Order-level transaction data with delivery information
-- ============================================================================
CREATE TABLE IF NOT EXISTS orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL,
    order_status ENUM('delivered', 'shipped', 'canceled', 'unpaid', 'returned') NOT NULL,
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_shipped_date DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- Foreign key
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE,

    -- Indexes for filtering and date range queries
    INDEX idx_order_status (order_status),
    INDEX idx_purchase_date (order_purchase_timestamp),
    INDEX idx_shipped_date (order_shipped_date),
    INDEX idx_delivered_date (order_delivered_customer_date),
    INDEX idx_estimated_delivery (order_estimated_delivery_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- TABLE: order_items
-- Products and sellers within each order (CRITICAL for revenue calculation)
-- ============================================================================
CREATE TABLE IF NOT EXISTS order_items (
    order_id VARCHAR(50) NOT NULL,
    product_id VARCHAR(50) NOT NULL,
    seller_id VARCHAR(50) NOT NULL,
    shipping_limit_date DATETIME,
    price DECIMAL(10,2) NOT NULL,
    freight_value DECIMAL(10,2) NOT NULL,

    -- Composite primary key
    PRIMARY KEY (order_id, product_id, seller_id),

    -- Foreign keys
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,

    -- Indexes for aggregations
    INDEX idx_price (price),
    INDEX idx_freight (freight_value),
    INDEX idx_seller (seller_id),
    INDEX idx_product (product_id),
    INDEX idx_order_status (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- TABLE: sellers
-- Seller information and locations
-- ============================================================================
CREATE TABLE IF NOT EXISTS sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_name VARCHAR(255) NOT NULL,
    seller_zip_code_prefix INT,
    seller_city VARCHAR(100),
    seller_state CHAR(2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- Indexes for geographic analysis
    INDEX idx_seller_state (seller_state),
    INDEX idx_seller_city (seller_city),
    INDEX idx_zip_prefix (seller_zip_code_prefix)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- TABLE: products
-- Product catalog with categories and dimensions
-- ============================================================================
CREATE TABLE IF NOT EXISTS products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_kg DECIMAL(10,2),
    product_length_cm DECIMAL(10,2),
    product_height_cm DECIMAL(10,2),
    product_width_cm DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- Indexes for category analysis
    INDEX idx_category (product_category_name),
    INDEX idx_weight (product_weight_kg),
    INDEX idx_photos (product_photos_qty)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- TABLE: order_payments
-- Payment methods and transaction details
-- ============================================================================
CREATE TABLE IF NOT EXISTS order_payments (
    order_id VARCHAR(50) NOT NULL,
    payment_sequential INT NOT NULL,
    payment_type ENUM('credit_card', 'boleto', 'debit_card', 'voucher', 'others') NOT NULL,
    payment_installments INT,
    payment_value DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- Composite primary key
    PRIMARY KEY (order_id, payment_sequential),

    -- Foreign key
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,

    -- Indexes
    INDEX idx_payment_type (payment_type),
    INDEX idx_installments (payment_installments),
    INDEX idx_payment_value (payment_value)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- TABLE: order_reviews
-- Customer feedback and satisfaction (CRITICAL for leakage detection)
-- ============================================================================
CREATE TABLE IF NOT EXISTS order_reviews (
    review_id VARCHAR(50) PRIMARY KEY,
    order_id VARCHAR(50) NOT NULL UNIQUE,
    review_score TINYINT NOT NULL, -- 1-5 scale
    review_comment_date DATETIME,
    review_comment_username VARCHAR(50),
    review_comment_message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- Foreign key
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,

    -- Indexes for review analysis
    INDEX idx_review_score (review_score),
    INDEX idx_review_date (review_comment_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- TABLE: geolocation
-- Brazilian geographic coordinates
-- ============================================================================
CREATE TABLE IF NOT EXISTS geolocation (
    geolocation_lat DECIMAL(8,5) NOT NULL,
    geolocation_lng DECIMAL(9,5) NOT NULL,
    state CHAR(2) NOT NULL,
    state_name VARCHAR(100),
    market VARCHAR(50),
    municipality VARCHAR(100) NOT NULL,

    -- Composite primary key
    PRIMARY KEY (geolocation_lat, geolocation_lng),

    -- Indexes for regional analysis
    INDEX idx_state (state),
    INDEX idx_market (market),
    INDEX idx_municipality (municipality),

    -- Regular index for geographic lookups
    INDEX idx_location (geolocation_lat, geolocation_lng)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- CREATE VIEWS FOR REVENUE LEAKAGE DETECTION
-- ============================================================================

-- View: order_delivery_metrics
-- Calculate actual delivery times and delay status
CREATE OR REPLACE VIEW order_delivery_metrics AS
SELECT
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_shipped_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    -- Actual delivery time in days
    DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) AS actual_delivery_days,
    -- Estimated delivery time in days
    DATEDIFF(o.order_estimated_delivery_date, o.order_purchase_timestamp) AS estimated_delivery_days,
    -- Delivery delay flag
    CASE
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1
        WHEN o.order_delivered_customer_date IS NULL THEN NULL
        ELSE 0
    END AS is_late_delivery,
    -- Days late (negative = early, positive = late)
    DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) AS days_late
FROM orders o
WHERE o.order_status = 'delivered';

-- View: order_revenue_summary
-- Aggregate revenue metrics per order
CREATE OR REPLACE VIEW order_revenue_summary AS
SELECT
    oi.order_id,
    COUNT(*) AS item_count,
    SUM(oi.price) AS total_price,
    SUM(oi.freight_value) AS total_freight,
    AVG(oi.price) AS avg_item_price,
    AVG(oi.freight_value) AS avg_freight,
    -- Freight to price ratio
    SUM(oi.freight_value) / NULLIF(SUM(oi.price), 0) AS freight_to_price_ratio,
    -- Number of distinct sellers
    COUNT(DISTINCT oi.seller_id) AS seller_count,
    -- Order status
    o.order_status,
    o.order_purchase_timestamp
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
GROUP BY oi.order_id, o.order_status, o.order_purchase_timestamp;

-- View: customer_order_history
-- Customer-level analytics for churn detection
CREATE OR REPLACE VIEW customer_order_history AS
SELECT
    c.customer_id,
    c.customer_unique_id,
    c.customer_state,
    c.customer_city,
    -- Count of distinct orders
    COUNT(DISTINCT o.order_id) AS total_orders,
    -- Total spend
    COALESCE(SUM(oi.price), 0) AS total_spent,
    -- Average order value
    COALESCE(AVG(oi.price), 0) AS avg_order_value,
    -- First order date
    MIN(o.order_purchase_timestamp) AS first_order_date,
    -- Last order date
    MAX(o.order_purchase_timestamp) AS last_order_date,
    -- Days since last order (churn risk indicator)
    DATEDIFF(NOW(), MAX(o.order_purchase_timestamp)) AS days_since_last_order,
    -- Order frequency (orders per month)
    COUNT(DISTINCT o.order_id) / NULLIF(TIMESTAMPDIFF(MONTH, MIN(o.order_purchase_timestamp), MAX(o.order_purchase_timestamp)), 0) AS order_frequency
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_unique_id, c.customer_state, c.customer_city;

-- View: seller_performance_metrics
-- Seller-level operational metrics
CREATE OR REPLACE VIEW seller_performance_metrics AS
SELECT
    s.seller_id,
    s.seller_name,
    s.seller_state,
    s.seller_city,
    -- Number of orders shipped
    COUNT(DISTINCT o.order_id) AS total_orders,
    -- Total items sold
    SUM(oi.price) AS total_revenue,
    -- Average shipping time
    AVG(DATEDIFF(o.order_shipped_date, o.order_purchase_timestamp)) AS avg_shipping_days,
    -- Average delivery time
    AVG(DATEDIFF(o.order_delivered_customer_date, o.order_shipped_date)) AS avg_delivery_days,
    -- Late delivery rate
    AVG(CASE WHEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) > 0 THEN 1 ELSE 0 END) AS late_delivery_rate,
    -- Cancellation rate
    SUM(CASE WHEN o.order_status = 'canceled' THEN 1 ELSE 0 END) / COUNT(*) AS cancellation_rate
FROM sellers s
JOIN order_items oi ON s.seller_id = oi.seller_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status IN ('delivered', 'canceled', 'shipped')
GROUP BY s.seller_id, s.seller_name, s.seller_state, s.seller_city;

-- View: customer_satisfaction_by_delivery
-- Link delivery performance with customer reviews
CREATE OR REPLACE VIEW customer_satisfaction_by_delivery AS
SELECT
    o.order_id,
    o.customer_id,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    r.review_score,
    r.review_comment_date,
    -- Delivery delay in days
    DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) AS delivery_delay_days,
    -- Delivery time in days from purchase
    DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) AS total_delivery_days,
    CASE
        WHEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) > 0 THEN 'Late'
        ELSE 'On Time'
    END AS delivery_type,
    -- Review feedback category
    CASE
        WHEN r.review_score >= 4 THEN 'Positive'
        WHEN r.review_score = 3 THEN 'Neutral'
        ELSE 'Negative'
    END AS review_category
FROM orders o
JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered';

-- View: product_category_metrics
-- Category-level performance indicators
CREATE OR REPLACE VIEW product_category_metrics AS
SELECT
    p.product_category_name,
    COUNT(*) AS order_item_count,
    SUM(oi.price) AS total_gmv,
    AVG(oi.price) AS avg_price,
    AVG(oi.freight_value) AS avg_freight,
    AVG(oi.freight_value) / NULLIF(AVG(oi.price), 0) AS avg_freight_ratio,
    COUNT(DISTINCT o.order_id) AS unique_orders,
    COUNT(DISTINCT oi.seller_id) AS unique_sellers
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY total_gmv DESC;

-- ============================================================================
-- KEY METRICS VIEW (For Power BI Dashboard)
-- ============================================================================

-- View: executive_metrics
-- High-level KPIs for executive dashboard
CREATE OR REPLACE VIEW executive_metrics AS
SELECT
    -- Order Metrics
    (SELECT COUNT(*) FROM orders) AS total_orders,
    (SELECT COUNT(*) FROM orders WHERE order_status = 'delivered') AS delivered_orders,
    (SELECT COUNT(*) FROM orders WHERE order_status = 'canceled') AS canceled_orders,

    -- Revenue Metrics
    (SELECT COALESCE(SUM(price), 0) FROM order_items) AS total_gmv,
    (SELECT COALESCE(SUM(freight_value), 0) FROM order_items) AS total_freight,
    (SELECT COALESCE(SUM(price), 0) FROM order_items WHERE order_id IN (SELECT order_id FROM orders WHERE order_status = 'canceled')) AS canceled_order_value,

    -- Performance Metrics
    (SELECT AVG(CASE WHEN r.review_score >= 4 THEN 1 ELSE 0 END) * 100
     FROM orders o JOIN order_reviews r ON o.order_id = r.order_id) AS positive_review_rate,

    -- Cancellation Rate
    (SELECT COUNT(*) FROM orders WHERE order_status = 'canceled') * 100.0 /
    (SELECT COUNT(*) FROM orders) AS cancellation_rate,

    -- Revenue Leakage Estimates
    (SELECT COALESCE(SUM(oi.price), 0) FROM order_items oi
     JOIN orders o ON oi.order_id = o.order_id WHERE o.order_status = 'canceled') AS lost_revenue_est,

    -- Freight Efficiency
    (SELECT SUM(freight_value) / NULLIF(SUM(price), 0) * 100
     FROM order_items) AS freight_as_pct_of_gmv
FROM DUAL
LIMIT 1;
-- ============================================================================
-- OLIST E-COMMERCE: SQL QUERIES FOR REVENUE LEAKAGE DETECTION
-- Business Intelligence Queries for the Project
-- ============================================================================

-- ============================================================================
-- QUERY 1: CANCELLATION ANALYSIS
-- Identifying direct revenue leakage from cancelled orders
-- ============================================================================
WITH canceled_orders AS (
    SELECT
        order_id,
        customer_id,
        order_purchase_timestamp,
        order_status
    FROM orders
    WHERE order_status = 'canceled'
),
canceled_items AS (
    SELECT
        co.order_id,
        co.customer_id,
        co.order_purchase_timestamp,
        COUNT(oi.product_id) as items_per_order,
        SUM(oi.price) as order_value,
        SUM(oi.freight_value) as freight_cost
    FROM canceled_orders co
    JOIN order_items oi ON co.order_id = oi.order_id
    GROUP BY co.order_id, co.customer_id, co.order_purchase_timestamp
)
SELECT
    COUNT(*) as total_cancelled_orders,
    ROUND(AVG(items_per_order), 2) as avg_items_per_cancelled_order,
    FORMAT(SUM(order_value), 2) as total_lost_gmv,
    FORMAT(SUM(freight_cost), 2) as total_lost_freight,
    ROUND(SUM(order_value) / (
        SELECT SUM(price) FROM order_items
    ) * 100, 2) as cancellation_rate_pct,
    FORMAT(SUM(order_value + freight_cost), 2) as total_financial_exposure
FROM canceled_items;

-- ============================================================================
-- QUERY 2: DELIVERY PERFORMANCE ANALYSIS
-- Measuring on-time delivery performance
-- ============================================================================
SELECT
    COUNT(*) as total_delivered,
    ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)), 1) as avg_delivery_days,
    ROUND(AVG(DATEDIFF(order_estimated_delivery_date, order_purchase_timestamp)), 1) as avg_estimated_days,
    COUNT(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 END) as late_deliveries,
    ROUND(
        COUNT(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 END) * 100.0 / COUNT(*),
        2
    ) as late_delivery_rate_pct,
    ROUND(
        COUNT(CASE WHEN order_delivered_customer_date <= order_estimated_delivery_date THEN 1 END) * 100.0 / COUNT(*),
        2
    ) as on_time_delivery_rate_pct
FROM orders
WHERE order_status = 'delivered';

-- ============================================================================
-- QUERY 3: FRITY-TO-PRICE RATIO ANALYSIS
-- Identifying margin erosion from high shipping costs
-- ============================================================================
SELECT
    COUNT(*) as items_with_high_freight,
    ROUND(SUM(price), 2) as gmv_at_risk,
    ROUND(SUM(freight_value), 2) as total_freight_paid,
    ROUND(AVG(freight_value / price) * 100, 1) as avg_freight_to_price_pct,
    FORMAT(
        SUM(price * (freight_value / price - 0.15)), 2
    ) as potential_margin_loss_estimated
FROM order_items
WHERE freight_value / price > 0.20;

-- ============================================================================
-- QUERY 4: CUSTOMER SATISFACTION CORRELATION
-- Link delivery performance with customer reviews
-- ============================================================================
WITH delivery_metrics AS (
    SELECT
        o.order_id,
        DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) as delay_days,
        CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'Late'
            ELSE 'On Time'
        END as delivery_status
    FROM orders o
    WHERE o.order_status = 'delivered'
),
review_scores AS (
    SELECT
        r.order_id,
        r.review_score
    FROM order_reviews r
)
SELECT
    dm.delivery_status,
    COUNT(*) as order_count,
    AVG(rs.review_score) as avg_review_score,
    COUNT(CASE WHEN rs.review_score <= 2 THEN 1 END) as negative_reviews,
    ROUND(
        COUNT(CASE WHEN rs.review_score <= 2 THEN 1 END) * 100.0 / COUNT(*),
        2
    ) as negative_review_rate
FROM delivery_metrics dm
JOIN review_scores rs ON dm.order_id = rs.order_id
GROUP BY dm.delivery_status
ORDER BY avg_review_score DESC;

-- ============================================================================
-- QUERY 5: TOP SELLERS BY FINANCIAL EXPOSURE
-- Identifying high-volume sellers to monitor
-- ============================================================================
SELECT
    s.seller_id,
    s.seller_name,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT o.order_id) as total_orders,
    ROUND(SUM(oi.price), 2) as total_revenue,
    ROUND(SUM(oi.freight_value), 2) as total_freight,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) as avg_order_value,
    ROUND(AVG(oi.freight_value / oi.price) * 100, 1) as avg_freight_to_price_pct
FROM sellers s
JOIN order_items oi ON s.seller_id = oi.seller_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_id, s.seller_name, s.seller_city, s.seller_state
ORDER BY total_revenue DESC
LIMIT 20;

-- ============================================================================
-- QUERY 6: PRODUCT CATEGORY PERFORMANCE
-- Identifying categories with high leakage potential
-- ============================================================================
SELECT
    p.product_category_name,
    COUNT(*) as order_items_count,
    COUNT(DISTINCT o.order_id) as unique_orders,
    ROUND(SUM(oi.price), 2) as total_gmv,
    ROUND(SUM(oi.freight_value), 2) as total_freight,
    ROUND(SUM(oi.freight_value) / SUM(oi.price) * 100, 1) as freight_to_gmv_pct,
    AVG(oi.freight_value / oi.price) as avg_freight_ratio,
    COUNT(CASE WHEN oi.freight_value / oi.price > 0.20 THEN 1 END) as high_freight_items,
    COUNT(r.order_id) as orders_with_reviews,
    ROUND(AVG(r.review_score), 2) as avg_review_score
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name
ORDER BY total_gmv DESC;

-- ============================================================================
-- QUERY 7: GEOGRAPHIC DELAY ANALYSIS
-- Identifying regions with delivery problems
-- ============================================================================
SELECT
    c.customer_state,
    COUNT(*) as delivered_orders,
    COUNT(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 END) as late_orders,
    ROUND(
        COUNT(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 END) * 100.0 / COUNT(*),
        2
    ) as late_rate_pct,
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)), 1) as avg_delivery_days,
    ROUND(AVG(DATEDIFF(o.order_estimated_delivery_date, o.order_purchase_timestamp)), 1) as avg_estimated_days
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY late_rate_pct DESC;

-- ============================================================================
-- QUERY 8: CUSTOMER CHURN RISK IDENTIFICATION
-- Using RFM (Recency, Frequency, Monetary) analysis
-- ============================================================================
WITH customer_metrics AS (
    SELECT
        o.customer_id,
        MAX(o.order_purchase_timestamp) as last_purchase_date,
        COUNT(DISTINCT o.order_id) as total_orders,
        SUM(oi.price) as total_spent
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.customer_id
),
rfm_scores AS (
    SELECT
        customer_id,
        total_orders,
        total_spent,
        DATEDIFF(NOW(), last_purchase_date) as recency_days,
        -- RFM scores 1-5
        NTILE(5) OVER (ORDER BY DATEDIFF(NOW(), last_purchase_date) DESC) as r_score,
        NTILE(5) OVER (ORDER BY total_orders) as f_score,
        NTILE(5) OVER (ORDER BY total_spent) as m_score
    FROM customer_metrics
)
SELECT
    customer_id,
    total_orders,
    total_spent,
    recency_days,
    r_score,
    f_score,
    m_score,
    (r_score + f_score + m_score) as rfm_total,
    CASE
        WHEN (r_score + f_score + m_score) >= 12 THEN 'Champions'
        WHEN (r_score + f_score + m_score) >= 9 THEN 'Loyal Customers'
        WHEN recency_days < 180 THEN 'At Risk'
        WHEN recency_days >= 180 AND recency_days < 365 THEN 'Cannot Lose'
        ELSE 'Lost'
    END as customer_segment
FROM rfm_scores
ORDER BY rfm_total DESC
LIMIT 100;

-- ============================================================================
-- QUERY 9: REVENUE LEAKAGE DASHBOARD DATA
-- Aggregated metrics for executive dashboard
-- ============================================================================
SELECT
    (SELECT COUNT(*) FROM orders) as total_orders,
    (SELECT COUNT(*) FROM orders WHERE order_status = 'delivered') as delivered_orders,
    (SELECT COUNT(*) FROM orders WHERE order_status = 'canceled') as canceled_orders,
    (SELECT COUNT(*) FROM orders WHERE order_status = 'shipped') as shipped_orders,
    ROUND(SUM(price), 2) as total_gmv,
    ROUND(SUM(freight_value), 2) as total_freight_cost,
    ROUND(AVG(freight_value / NULLIF(price, 0)), 3) as avg_freight_ratio,
    ROUND(COUNT(CASE WHEN freight_value / NULLIF(price, 0) > 0.20 THEN 1 END) * 100.0 / COUNT(*), 2) as high_freight_items_pct
FROM order_items;

-- ============================================================================
-- QUERY 10: ISSUE PRIORITIZATION FRAMEWORK
-- Combining multiple leak indicators into priority scores
-- ============================================================================
WITH cancellation_exposure AS (
    SELECT
        COUNT(*) as affected_orders,
        SUM(oi.price) as exposure_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'canceled'
),
high_freight_exposure AS (
    SELECT
        COUNT(*) as affected_items,
        SUM(oi.price) as exposure_value
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered' AND oi.freight_value / oi.price > 0.20
),
late_delivery_exposure AS (
    SELECT
        COUNT(*) as affected_orders
    FROM orders
    WHERE order_status = 'delivered'
    AND order_delivered_customer_date > order_estimated_delivery_date
)
SELECT
    'Cancellation Leakage' as issue_category,
    affected_orders as affected_count,
    FORMAT(exposure_value, 2) as financial_exposure,
    ROUND(exposure_value / (SELECT SUM(price) FROM order_items) * 100, 2) as exposure_pct_of_gmv,
    'HIGH' as severity,
    'HIGH' as confidence,
    'Review seller performance and cancellation reasons' as recommended_action
FROM cancellation_exposure

UNION ALL

SELECT
    'High Freight-to-Price Ratio' as issue_category,
    affected_items as affected_count,
    FORMAT(exposure_value, 2) as financial_exposure,
    ROUND(exposure_value / (SELECT SUM(price) FROM order_items) * 100, 2) as exposure_pct_of_gmv,
    'MEDIUM' as severity,
    'HIGH' as confidence,
    'Negotiate shipping rates or revise fulfillment strategy' as recommended_action
FROM high_freight_exposure

UNION ALL

SELECT
    'Delivery Delays' as issue_category,
    affected_orders as affected_count,
    FORMAT(affected_orders * 136.68, 2) as financial_exposure,  -- Using avg order value
    ROUND(affected_orders * 136.68 / (SELECT SUM(price) FROM order_items) * 100, 2) as exposure_pct_of_gmv,
    'MEDIUM' as severity,
    'HIGH' as confidence,
    'Improve logistics and carrier partnerships' as recommended_action
FROM late_delivery_exposure

ORDER BY
    CASE
        WHEN financial_exposure REGEXP '^[0-9]+' THEN CAST(REPLACE(REPLACE(financial_exposure, ',', ''), '$', '') AS DECIMAL(15,2))
        ELSE 0
    END DESC;
# Olist E-Commerce Dataset Data Dictionary

## Overview

The Brazilian E-Commerce Public Dataset by Olist contains anonymized transaction data from an e-commerce platform. The dataset includes 100,000 orders from 2016-2018, with data on orders, items, customers, sellers, products, payments, reviews, and geolocation.

---

## Dataset Files Available

### 1. customers_dataset.csv ✓ (Available)
**Description:** Customer demographic and location information

| Field | Type | Description | Business Relevance |
|-------|------|-------------|-------------------|
| customer_id | String | Unique identifier for a customer-order pair | Links orders to customers |
| customer_unique_id | String | Unique identifier for a customer across all orders | Customer-level analysis |
| customer_zip_code_prefix | Integer | First 5 digits of customer's ZIP code | Geographic analysis |
| customer_city | String | City name | Regional performance |
| customer_state | String | State abbreviation | State-level metrics |

### 2. orders_dataset.csv
**Description:** Order-level transaction data with delivery information

| Field | Type | Description | Business Relevance |
|-------|------|-------------|-------------------|
| order_id | String | Unique order identifier | Primary key |
| customer_id | String | Links to customers | Customer analysis |
| order_status | String | Current status: shipped, delivered, cancelled, etc. | Cancellation analysis |
| order_purchase_timestamp | Timestamp | When order was placed | Temporal analysis |
| order_approved_at | Timestamp | When payment was approved | Fulfillment timing |
| order_shipped_date | Timestamp | When order left warehouse | Delivery calculation |
| order_delivered_carrier_date | Timestamp | When carrier received package | Transit time |
| order_delivered_customer_date | Timestamp | When customer received package | Delivery performance |
| order_estimated_delivery_date | Timestamp | Expected delivery date | On-time performance |

### 3. order_items_dataset.csv
**Description:** Products and sellers within each order

| Field | Type | Description | Business Relevance |
|-------|------|-------------|-------------------|
| order_id | String | Links to orders | Order analysis |
| product_id | String | Links to products | Product analysis |
| seller_id | String | Links to sellers | Seller performance |
| shipping_limit_date | Timestamp | Date by which product must ship | Fulfillment compliance |
| price | Float | Price of product in order | Revenue calculation |
| freight_value | Float | Shipping cost for item | Cost-to-serve analysis |

### 4. sellers_dataset.csv
**Description:** Seller information and locations

| Field | Type | Description | Business Relevance |
|-------|------|-------------|-------------------|
| seller_id | String | Unique seller identifier | Seller metrics |
| seller_name | String | Seller business name | Identification |
| seller_zip_code_prefix | Integer | First 5 digits of ZIP code | Location analysis |
| seller_city | String | City name | Geographic analysis |
| seller_state | String | State abbreviation | State-level performance |

### 5. products_dataset.csv
**Description:** Product catalog with categories

| Field | Type | Description | Business Relevance |
|-------|------|-------------|-------------------|
| product_id | String | Unique product identifier | Product analysis |
| product_category_name | String | Category (translated to Portuguese) | Category analysis |
| product_name_lenght | Integer | Product name character count | Marketing correlation |
| product_description_lenght | Integer | Description character count | Product quality |
| product_photos_qty | Integer | Number of product photos | Marketing impact |
| product_weight_kg | Float | Product weight in kg | Shipping costs |
| product_length_cm | Float | Product length in cm | Packaging needs |
| product_height_cm | Float | Product height in cm | Packaging needs |
| product_width_cm | Float | Product width in cm | Packaging needs |

### 6. order_payments_dataset.csv
**Description:** Payment transaction details

| Field | Type | Description | Business Relevance |
|-------|------|-------------|-------------------|
| order_id | String | Links to orders | Order analysis |
| payment_sequential | Integer | Payment sequence number | Installment tracking |
| payment_type | String | Payment method: credit_card, boleto, etc. | Revenue quality |
| payment_installments | Integer | Number of installments | Cash flow impact |
| payment_value | Float | Amount paid | Revenue verification |

### 7. order_reviews_dataset.csv
**Description:** Customer feedback and satisfaction

| Field | Type | Description | Business Relevance |
|-------|------|-------------|-------------------|
| review_id | String | Unique review identifier | N/A |
| order_id | String | Links to orders | Customer satisfaction |
| review_score | Integer | Rating 1-5 | Satisfaction metric |
| review_comment_date | Timestamp | When review was submitted | Feedback timing |
| review_comment_username | String | Reviewer name (often anonymous) | N/A |
| review_comment_message | Text | Review text/comments | Qualitative insights |

### 8. geolocation_dataset.csv
**Description:** Brazilian geographic coordinates

| Field | Type | Description | Business Relevance |
|-------|------|-------------|-------------------|
| | Float | Latitude | Distance calculations |
| | Float | Longitude | Distance calculations |
| state | String | State abbreviation | Regional analysis |
| state_name | String | Full state name | Regional analysis |
| market | String | Economic region | Market analysis |
| municipality | String | City/municipality name | City analysis |

**Note:** This file appears to use different field names than expected. The exact schema should be verified.

---

## Calculated Fields for Analysis

### Revenue Metrics
- **Gross Merchandise Value (GMV)**: Sum of order_items.price
- **Net Revenue**: GMV minus refunds/cancellations
- **Freight Revenue**: Sum of order_items.freight_value
- **Average Order Value**: GMV / Number of orders

### Delivery Metrics
- **Actual Delivery Time**: order_delivered_customer_date - order_purchase_timestamp
- **Estimated Delivery Time**: order_estimated_delivery_date - order_purchase_timestamp
- **Delivery Delay**: Actual > Estimated
- **Days to Ship**: order_shipped_date - order_purchase_timestamp

### Customer Metrics
- **First Purchase Date**: MIN(order_purchase_timestamp) per customer
- **Last Purchase Date**: MAX(order_purchase_timestamp) per customer
- **Purchase Frequency**: Total orders / Customer lifetime
- **Customer Lifetime Value**: Sum of order values per customer

### Seller Metrics
- **On-Time Delivery Rate**: (On-time deliveries / Total deliveries) per seller
- **Cancellation Rate**: (Cancelled orders / Total orders) per seller
- **Average Shipping Time**: Mean shipping duration per seller

### Product Metrics
- **Price per Category**: Average price by product category
- **Freight-to-Price Ratio**: freight_value / price per item
- **Review Score by Product**: Average review_score per product

---

## Data Quality Considerations

### Limitations
1. **No Margin Data**: The dataset does not include cost of goods sold, making true margin analysis impossible
2. **Limited Seller Performance History**: Only order-level data, no seller registration date or tenure
3. **Geographic Granularity**: ZIP code prefix provides 5-digit approximation only
4. **Time Range**: Limited to 2016-2018, may not capture seasonal patterns
5. **Causality**: Cannot establish causal relationships, only correlations
6. **Review Bias**: Not all customers leave reviews

### Assumptions Required
1. **Cancelled Orders**: Represent lost revenue opportunity
2. **Delivery Delays**: Positively correlate with customer dissatisfaction
3. **Review Scores**: Provide valid measure of customer experience
4. **Order Items**: Price represents revenue value (excluding discounts)

### Data Validation Notes
- Customer ZIP codes: Verify coverage across all states
- Order timestamps: Check for logical consistency (shipping before delivery)
- Price data: Verify no negative or zero values
- Review scores: Range should be 1-5 only

---

## Recommended Database Schema

```
-- Customers Table
CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(50),
    customer_state CHAR(2),
    INDEX idx_customer_unique (customer_unique_id),
    INDEX idx_customer_state (customer_state)
);

-- Orders Table
CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(20),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_shipped_date DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    INDEX idx_order_status (order_status),
    INDEX idx_purchase_date (order_purchase_timestamp)
);

-- Order Items Table
CREATE TABLE order_items (
    order_id VARCHAR(50),
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2),
    PRIMARY KEY (order_id, product_id, seller_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- Sellers Table
CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_name VARCHAR(100),
    seller_zip_code_prefix INT,
    seller_city VARCHAR(50),
    seller_state CHAR(2),
    INDEX idx_seller_state (seller_state)
);

-- Products Table
CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(50),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_kg FLOAT,
    product_length_cm FLOAT,
    product_height_cm FLOAT,
    product_width_cm FLOAT
);

-- Order Payments Table
CREATE TABLE order_payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(20),
    payment_installments INT,
    payment_value DECIMAL(10,2),
    PRIMARY KEY (order_id, payment_sequential)
);

-- Order Reviews Table
CREATE TABLE order_reviews (
    review_id VARCHAR(50) PRIMARY KEY,
    order_id VARCHAR(50),
    review_score INT,
    review_comment_date DATETIME,
    review_comment_message TEXT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);
```
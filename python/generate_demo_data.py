#!/usr/bin/env python3
"""Generate demonstration Olist dataset - run this to create all required CSV files"""

import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import random
import os

# Change to correct directory
from pathlib import Path
OUTPUT_DIR = Path(__file__).resolve().parent.parent / 'dataset'
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
os.chdir(OUTPUT_DIR)

# Set seed for reproducibility
np.random.seed(42)
random.seed(42)

# Configuration
NUM_ORDERS = 1000
NUM_CUSTOMERS = 800
NUM_SELLERS = 100
NUM_PRODUCTS = 200

print("="*60)
print("GENERATING DEMONSTRATION OLIST DATASET")
print("="*60)

# 1. Generate Customers Dataset
print("\n1/8: Generating customers_dataset.csv...")
customer_ids = [f"CUSTOMER_{i:06d}" for i in range(NUM_CUSTOMERS)]
unique_ids = customer_ids.copy()
states = ['SP', 'RJ', 'MG', 'BA', 'PR', 'RS', 'SC', 'GO', 'PE', 'PA']
cities = ['Sao Paulo', 'Rio de Janeiro', 'Belo Horizonte', 'Salvador', 'Curitiba',
          'Porto Alegre', 'Florianópolis', 'Goiania', 'Recife', 'Manaus']

customers_data = []
for cid in customer_ids:
    customers_data.append({
        'customer_id': cid,
        'customer_unique_id': random.choice(unique_ids),
        'customer_zip_code_prefix': random.randint(1000, 99999),
        'customer_city': random.choice(cities),
        'customer_state': random.choice(states)
    })

customers_df = pd.DataFrame(customers_data)
customers_df.to_csv('olist_customers_dataset.csv', index=False)
print(f"   ✓ Created {len(customers_df)} customer records")

# 2. Generate Orders Dataset (MOST CRITICAL)
print("\n2/8: Generating orders_dataset.csv...")
order_ids = [f"ORDER_{i:08d}" for i in range(NUM_ORDERS)]
order_statuses = ['delivered']*750 + ['shipped']*100 + ['canceled']*100 + ['unpaid']*50

purchase_dates = [datetime(2018, 1, 1) + timedelta(days=random.randint(0, 120), hours=random.randint(0, 23), minutes=random.randint(0, 59)) for _ in range(NUM_ORDERS)]
approved_dates = [pd + timedelta(hours=random.randint(1, 24)) for pd in purchase_dates]
shipped_dates = [pd + timedelta(days=random.randint(1, 5)) for pd in purchase_dates]

# Delivery dates with delays
delivery_delays = []
for sd in shipped_dates:
    base_delay = random.randint(3, 7)
    delay_factor = random.random()
    if delay_factor < 0.25:
        total_days = base_delay
    elif delay_factor < 0.50:
        total_days = base_delay + random.randint(1, 3)
    elif delay_factor < 0.75:
        total_days = base_delay + random.randint(4, 10)
    else:
        total_days = base_delay + random.randint(11, 25)
    delivery_delays.append(sd + timedelta(days=total_days))

estimated_delivery = [pd + timedelta(days=random.randint(10, 20)) for pd in purchase_dates]

orders_data = {
    'order_id': order_ids,
    'customer_id': [random.choice(customer_ids) for _ in range(NUM_ORDERS)],
    'order_status': order_statuses,
    'order_purchase_timestamp': purchase_dates,
    'order_approved_at': approved_dates,
    'order_shipped_date': shipped_dates,
    'order_delivered_carrier_date': shipped_dates,
    'order_delivered_customer_date': delivery_delays,
    'order_estimated_delivery_date': estimated_delivery
}

orders_df = pd.DataFrame(orders_data)
orders_df.to_csv('olist_orders_dataset.csv', index=False)
print(f"   ✓ Created {len(orders_df)} orders")
print(f"     - Delivered: {orders_df['order_status'].value_counts().get('delivered', 0)}")
print(f"     - Canceled: {orders_df['order_status'].value_counts().get('canceled', 0)}")
print(f"     - Shipped: {orders_df['order_status'].value_counts().get('shipped', 0)}")

# 3. Generate Order Items Dataset (REVENUE CRITICAL)
print("\n3/8: Generating order_items_dataset.csv...")
items = []
seller_ids_list = [f"SELLER_{i:04d}" for i in range(NUM_SELLERS)]
product_ids_list = [f"PRODUCT_{i:06d}" for i in range(NUM_PRODUCTS)]

for order_id in order_ids:
    num_items = random.randint(1, 4)
    for _ in range(num_items):
        price = round(random.uniform(20, 500), 2)
        freight = round(price * random.uniform(0.08, 0.25), 2)
        items.append({
            'order_id': order_id,
            'product_id': random.choice(product_ids_list),
            'seller_id': random.choice(seller_ids_list),
            'shipping_limit_date': datetime(2018, 6, 1) - timedelta(days=random.randint(0, 60)),
            'price': price,
            'freight_value': freight
        })

order_items_df = pd.DataFrame(items)
order_items_df.to_csv('olist_order_items_dataset.csv', index=False)
print(f"   ✓ Created {len(order_items_df)} order items")
print(f"     - GMV: ${order_items_df['price'].sum():,.2f}")
print(f"     - Total Freight: ${order_items_df['freight_value'].sum():,.2f}")
print(f"     - Avg Freight %: {(order_items_df['freight_value']/order_items_df['price']*100).mean():.1f}%")

# 4. Generate Sellers Dataset
print("\n4/8: Generating sellers_dataset.csv...")
seller_data = []
for i in range(NUM_SELLERS):
    seller_data.append({
        'seller_id': f"SELLER_{i:04d}",
        'seller_name': f'Seller {i+1:03d}',
        'seller_zip_code_prefix': random.randint(1000, 99999),
        'seller_city': random.choice(cities),
        'seller_state': random.choice(states)
    })

sellers_df = pd.DataFrame(seller_data)
sellers_df.to_csv('olist_sellers_dataset.csv', index=False)
print(f"   ✓ Created {len(sellers_df)} sellers")

# 5. Generate Products Dataset
print("\n5/8: Generating products_dataset.csv...")
categories = ['Electronics', 'Fashion', 'Home', 'Beauty', 'Sports', 'Books', 'Toys', 'Food', 'Automotive', 'Garden']
product_data = []
for i in range(NUM_PRODUCTS):
    product_data.append({
        'product_id': f"PRODUCT_{i:06d}",
        'product_category_name': random.choice(categories),
        'product_name_length': random.randint(20, 60),
        'product_description_length': random.randint(80, 200),
        'product_photos_qty': random.randint(1, 8),
        'product_weight_kg': round(random.uniform(0.1, 15), 2),
        'product_length_cm': round(random.uniform(10, 60), 2),
        'product_height_cm': round(random.uniform(5, 40), 2),
        'product_width_cm': round(random.uniform(5, 40), 2)
    })

products_df = pd.DataFrame(product_data)
products_df.to_csv('olist_products_dataset.csv', index=False)
print(f"   ✓ Created {len(products_df)} products in {len(set(products_df['product_category_name']))} categories")

# 6. Generate Order Payments Dataset
print("\n6/8: Generating order_payments_dataset.csv...")
payment_types = ['credit_card', 'credit_card', 'credit_card', 'boleto', 'boleto', 'debit_card', 'voucher', 'boleto']
payments = []
payment_seq = 0

for order_id in order_ids:
    num_payments = random.randint(1, 3)
    total_paid = 0
    for i in range(num_payments):
        payment_seq += 1
        if i == num_payments - 1:
            amount = max(10, round(random.uniform(total_paid/3, 1000), 2) - total_paid)
        else:
            amount = round(random.uniform(50, 200), 2)
        total_paid += amount
        payments.append({
            'order_id': order_id,
            'payment_sequential': payment_seq,
            'payment_type': random.choice(payment_types),
            'payment_installments': random.randint(1, 12),
            'payment_value': amount
        })

payments_df = pd.DataFrame(payments)
payments_df.to_csv('olist_order_payments_dataset.csv', index=False)
print(f"   ✓ Created {len(payments_df)} payment records")

# 7. Generate Order Reviews Dataset (CRITICAL for leakage detection)
print("\n7/8: Generating order_reviews_dataset.csv...")
reviews = []
review_id = 0

# Review delivered orders
delivered_orders = orders_df[orders_df['order_status'] == 'delivered']['order_id'].tolist()
for order_id in delivered_orders:
    review_id += 1
    order_row = orders_df[orders_df['order_id'] == order_id].iloc[0]
    actual_delivery = order_row['order_delivered_customer_date']
    estimated_delivery = order_row['order_estimated_delivery_date']
    delay_days = (actual_delivery - estimated_delivery).days

    if delay_days > 5:
        rating = random.choices([1, 2, 3, 4, 5], weights=[40, 30, 20, 7, 3])[0]
    elif delay_days > 2:
        rating = random.choices([1, 2, 3, 4, 5], weights=[15, 25, 30, 20, 10])[0]
    else:
        rating = random.choices([1, 2, 3, 4, 5], weights=[5, 10, 20, 35, 30])[0]

    review_date = actual_delivery + timedelta(days=random.randint(1, 14))
    comments = ["Product as expected, thank you", "Good quality, fast shipping",
                "Happy with the purchase", "Very disappointed", "Never buying again"]
    comment = comments[random.randint(0, 4)]

    reviews.append({
        'review_id': f"REVIEW_{review_id:08d}",
        'order_id': order_id,
        'review_score': rating,
        'review_comment_date': review_date,
        'review_comment_username': f"user_{random.randint(1, 1000)}",
        'review_comment_message': comment
    })

# Some reviews for canceled orders (1-2 star)
canceled_orders = orders_df[orders_df['order_status'] == 'canceled']['order_id'].tolist()[:50]
for order_id in canceled_orders:
    review_id += 1
    rating = random.choices([1, 2], weights=[70, 30])[0]
    reviews.append({
        'review_id': f"REVIEW_{review_id:08d}",
        'order_id': order_id,
        'review_score': rating,
        'review_comment_date': datetime.now() - timedelta(days=random.randint(1, 30)),
        'review_comment_username': f"user_{random.randint(1, 1000)}",
        'review_comment_message': "Never buying from here again"
    })

reviews_df = pd.DataFrame(reviews)
reviews_df.to_csv('olist_order_reviews_dataset.csv', index=False)
print(f"   ✓ Created {len(reviews_df)} reviews")
print(f"     - Average rating: {reviews_df['review_score'].mean():.2f}")

# 8. Generate Geolocation Dataset
print("\n8/8: Generating geolocation_dataset.csv...")
geo_data = []
for s in states:
    for c in cities:
        geo_data.append({
            'geolocation_lat': round(random.uniform(-23.5, -45.0), 5),
            'geolocation_lng': round(random.uniform(-46.0, -74.0), 5),
            'state': s,
            'state_name': s + ' State',
            'market': 'Southeast' if s in ['SP', 'RJ', 'MG'] else 'Other',
            'municipality': c
        })

geo_df = pd.DataFrame(geo_data)
geo_df.to_csv('olist_geolocation_dataset.csv', index=False)
print(f"   ✓ Created {len(geo_df)} geolocation records")

# Summary
print("\n" + "="*60)
print("DEMONSTRATION DATASET CREATED SUCCESSFULLY")
print("="*60)
print(f"\nTotal Orders: {len(orders_df):,}")
print(f"Total GMV: ${order_items_df['price'].sum():,.2f}")
print(f"Total Freight Costs: ${order_items_df['freight_value'].sum():,.2f}")
print(f"Expected Financial Exposure Range: $15,000 - $25,000 (2-5% of GMV)")
print(f"\nFiles created in: {os.getcwd()}")
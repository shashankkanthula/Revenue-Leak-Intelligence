"""
Olist E-Commerce Dataset Demonstration Generator
Generates synthetic data that mirrors the Olist dataset structure for methodology demonstration
"""

import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import random
from pathlib import Path

# Set seed for reproducibility
np.random.seed(42)
random.seed(42)

# Configuration
NUM_ORDERS = 1000  # Smaller sample for demonstration
NUM_CUSTOMERS = 800
NUM_SELLERS = 100
NUM_PRODUCTS = 200
OUTPUT_DIR = Path(__file__).resolve().parent.parent / 'dataset'
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

# Generate Orders Dataset (essential for revenue leakage)
print("Generating orders_dataset.csv...")
order_ids = [f"ORDER_{i:08d}" for i in range(NUM_ORDERS)]
customer_ids = [f"CUSTOMER_{i:06d}" for i in range(NUM_CUSTOMERS)]
seller_ids_sample = [f"SELLER_{i:04d}" for i in range(NUM_SELLERS)]

orders_statuses = ['delivered', 'delivered', 'delivered', 'delivered', 'delivered', 'delivered', 'delivered',
                   'shipped', 'shipped', 'canceled', 'canceled', 'unpaid']  # ~75% delivered
purchase_dates = [datetime(2018, 1, 1) + timedelta(days=random.randint(0, 120)) for _ in range(NUM_ORDERS)]
approved_dates = [pd + timedelta(hours=random.randint(1, 24)) for pd in purchase_dates]
shipped_dates = [pd + timedelta(days=random.randint(1, 5)) for pd in purchase_dates]

# Delivery dates - with some delays
delivery_delays = []
for sd in shipped_dates:
    base_delay = random.randint(3, 7)  # Normal delivery: 3-7 days after ship
    delay_factor = random.random()
    if delay_factor < 0.25:  # 25% on-time
        total_days = base_delay
    elif delay_factor < 0.50:  # 25% slightly delayed
        total_days = base_delay + random.randint(1, 3)
    elif delay_factor < 0.75:  # 25% delayed
        total_days = base_delay + random.randint(4, 10)
    else:  # 25% significantly delayed
        total_days = base_delay + random.randint(11, 25)
    delivery_delays.append(sd + timedelta(days=total_days))

estimated_delivery = [pd + timedelta(days=random.randint(10, 20)) for pd in purchase_dates]  # Estimated 10-20 days

orders_data = {
    'order_id': order_ids,
    'customer_id': [customer_ids[random.randint(0, NUM_CUSTOMERS-1)] for _ in range(NUM_ORDERS)],
    'order_status': orders_statuses,
    'order_purchase_timestamp': purchase_dates,
    'order_approved_at': approved_dates,
    'order_shipped_date': shipped_dates,
    'order_delivered_carrier_date': shipped_dates,
    'order_delivered_customer_date': delivery_delays,
    'order_estimated_delivery_date': estimated_delivery
}

orders_df = pd.DataFrame(orders_data)
orders_df.to_csv(OUTPUT_DIR / 'olist_orders_dataset.csv', index=False)
print(f"  ✓ Created {len(orders_df)} orders")
print(f"  - Canceled: {len(orders_df[orders_df['order_status'] == 'canceled'])} ({len(orders_df[orders_df['order_status'] == 'canceled'])/len(orders_df)*100:.1f}%)")
print(f"  - Delivered: {len(orders_df[orders_df['order_status'] == 'delivered'])} ({len(orders_df[orders_df['order_status'] == 'delivered'])/len(orders_df)*100:.1f}%)")

# Generate Order Items Dataset (critical for revenue calculation)
print("\nGenerating order_items_dataset.csv...")
items = []
item_id = 0

for order_id in order_ids:
    num_items = random.randint(1, 5)  # 1-5 items per order
    for _ in range(num_items):
        price = round(random.uniform(20, 500), 2)  # $20 - $500
        freight = round(price * random.uniform(0.08, 0.25), 2)  # 8-25% of price

        items.append({
            'order_id': order_id,
            'product_id': f"PRODUCT_{random.randint(0, NUM_PRODUCTS-1):06d}",
            'seller_id': seller_ids_sample[random.randint(0, NUM_SELLERS-1)],
            'shipping_limit_date': pd + timedelta(days=random.randint(3, 10)),
            'price': price,
            'freight_value': freight
        })
        item_id += 1

order_items_df = pd.DataFrame(items)
order_items_df.to_csv(OUTPUT_DIR / 'olist_order_items_dataset.csv', index=False)
print(f"  ✓ Created {len(order_items_df)} order items")
print(f"  - Total GMV: ${order_items_df['price'].sum():,.2f}")
print(f"  - Total Freight: ${order_items_df['freight_value'].sum():,.2f}")
print(f"  - Avg Freight %: {(order_items_df['freight_value']/order_items_df['price']*100).mean():.1f}%")

# Generate Sellers Dataset
print("\nGenerating sellers_dataset.csv...")
states = ['SP', 'RJ', 'MG', 'BA', 'PR', 'RS', 'SC', 'GO', 'PE', 'PA']
cities = ['Sao Paulo', 'Rio de Janeiro', 'Belo Horizonte', 'Salvador', 'Curitiba',
          'Porto Alegre', 'Florianópolis', 'Goiania', 'Recife', 'Manaus']

sellers_data = {
    'seller_id': seller_ids_sample,
    'seller_name': [f'Seller {i+1:03d}' for i in range(NUM_SELLERS)],
    'seller_zip_code_prefix': [random.randint(1000, 99999) for _ in range(NUM_SELLERS)],
    'seller_city': [cities[random.randint(0, len(cities)-1)] for _ in range(NUM_SELLERS)],
    'seller_state': [states[random.randint(0, len(states)-1)] for _ in range(NUM_SELLERS)]
}

sellers_df = pd.DataFrame(sellers_data)
sellers_df.to_csv(OUTPUT_DIR / 'olist_sellers_dataset.csv', index=False)
print(f"  ✓ Created {len(sellers_df)} sellers across {len(set(sellers_df['seller_state']))} states")

# Generate Products Dataset
print("\nGenerating products_dataset.csv...")
categories = ['Electronics', 'Fashion', 'Home', 'Beauty', 'Sports', 'Books', 'Toys', 'Food', 'Automotive', 'Garden']
names = ['Product'] * NUM_PRODUCTS
products_data = {
    'product_id': [f"PRODUCT_{i:06d}" for i in range(NUM_PRODUCTS)],
    'product_category_name': [categories[random.randint(0, len(categories)-1)] for _ in range(NUM_PRODUCTS)],
    'product_name_length': [random.randint(20, 60) for _ in range(NUM_PRODUCTS)],
    'product_description_length': [random.randint(80, 200) for _ in range(NUM_PRODUCTS)],
    'product_photos_qty': [random.randint(1, 8) for _ in range(NUM_PRODUCTS)],
    'product_weight_kg': [round(random.uniform(0.1, 15), 2) for _ in range(NUM_PRODUCTS)],
    'product_length_cm': [round(random.uniform(10, 60), 2) for _ in range(NUM_PRODUCTS)],
    'product_height_cm': [round(random.uniform(5, 40), 2) for _ in range(NUM_PRODUCTS)],
    'product_width_cm': [round(random.uniform(5, 40), 2) for _ in range(NUM_PRODUCTS)]
}

products_df = pd.DataFrame(products_data)
products_df.to_csv(OUTPUT_DIR / 'olist_products_dataset.csv', index=False)
print(f"  ✓ Created {len(products_df)} products in {len(set(products_df['product_category_name']))} categories")

# Generate Order Payments Dataset
print("\nGenerating order_payments_dataset.csv...")
payment_types = ['credit_card', 'credit_card', 'credit_card', 'boleto', 'boleto', 'debit_card', 'voucher', 'boleto']
payments = []
payment_seq = 0

for order_id in order_ids:
    num_payments = random.randint(1, 3)  # 1-3 payment methods
    total_paid = 0

    for i in range(num_payments):
        payment_seq += 1
        if i == num_payments - 1:
            # Last payment covers the rest
            amount = max(10, round(random.uniform(total_paid/3, 1000), 2) - total_paid)
        else:
            amount = round(random.uniform(50, 200), 2)

        total_paid += amount

        payments.append({
            'order_id': order_id,
            'payment_sequential': payment_seq,
            'payment_type': payment_types[random.randint(0, len(payment_types)-1)],
            'payment_installments': random.randint(1, 12),
            'payment_value': amount
        })

payments_df = pd.DataFrame(payments)
payments_df.to_csv(OUTPUT_DIR / 'olist_order_payments_dataset.csv', index=False)
print(f"  ✓ Created {len(payments_df)} payment records")

# Generate Order Reviews Dataset (CRITICAL for leakage detection)
print("\nGenerating order_reviews_dataset.csv...")
reviews = []
review_id = 0

# Only review delivered orders (canceled orders typically don't get reviewed or get 1-star)
delivered_mask = orders_df['order_status'] == 'delivered'
delivered_orders = orders_df[delivered_mask]['order_id'].tolist()

for order_id in delivered_orders:
    review_id += 1
    # Delayed orders more likely to have low ratings
    order_row = orders_df[orders_df['order_id'] == order_id].iloc[0]
    actual_delivery = order_row['order_delivered_customer_date']
    estimated_delivery = order_row['order_estimated_delivery_date']
    delay_days = (actual_delivery - estimated_delivery).days

    # Rating distribution based on delay
    if delay_days > 5:
        rating = random.choices([1, 2, 3, 4, 5], weights=[40, 30, 20, 7, 3])[0]
    elif delay_days > 2:
        rating = random.choices([1, 2, 3, 4, 5], weights=[15, 25, 30, 20, 10])[0]
    else:
        rating = random.choices([1, 2, 3, 4, 5], weights=[5, 10, 20, 35, 30])[0]

    review_date = actual_delivery + timedelta(days=random.randint(1, 14))

    comments = [
        "Product as expected, thank you",
        "Good quality, fast shipping",
        "Exactly as described, will buy again",
        "Happy with the purchase",
        "Product could be better quality",
        "Shipping took longer than expected",
        "Not satisfied with the delivery time",
        "Very disappointed with this order",
        "Poor experience overall",
        "Never buying from here again"
    ]

    if rating <= 2:
        comment = comments[random.randint(6, 9)]
    else:
        comment = comments[random.randint(0, 4)]

    reviews.append({
        'review_id': f"REVIEW_{review_id:08d}",
        'order_id': order_id,
        'review_score': rating,
        'review_comment_date': review_date,
        'review_comment_username': f"user_{random.randint(1, 1000)}",
        'review_comment_message': comment
    })

# Add some reviews for canceled orders (typically 1-2 star)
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
reviews_df.to_csv(OUTPUT_DIR / 'olist_order_reviews_dataset.csv', index=False)
print(f"  ✓ Created {len(reviews_df)} reviews")
print(f"  - Average rating: {reviews_df['review_score'].mean():.2f}")
print(f"  - Rating distribution: 1★={len(reviews_df[reviews_df['review_score']==1])}, 2★={len(reviews_df[reviews_df['review_score']==2])}, 3★={len(reviews_df[reviews_df['review_score']==3])}, 4★={len(reviews_df[reviews_df['review_score']==4])}, 5★={len(reviews_df[reviews_df['review_score']==5])}")

# Summary
print("\n" + "="*60)
print("DEMONSTRATION DATASET CREATED SUCCESSFULLY")
print("="*60)
print(f"\nTotal Orders: {len(orders_df):,}")
print(f"Total Order Items: {len(order_items_df):,}")
print(f"Total Customers: {len(orders_df['customer_id'].unique()):,}")
print(f"Total Sellers: {NUM_SELLERS}")
print(f"Total Products: {NUM_PRODUCTS}")
print(f"Total Reviews: {len(reviews_df):,}")
print(f"\nTotal GMV: ${order_items_df['price'].sum():,.2f}")
print(f"Expected Financial Exposure Range: $15,000 - $25,000 (2-5% of GMV)")
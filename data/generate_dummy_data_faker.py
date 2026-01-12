"""
Used Car Marketplace Database - Dummy Data Generator with Faker
Generates realistic synthetic data using Faker library
"""

import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import random

# Try to import Faker, fall back to manual if not available
try:
    from faker import Faker
    fake = Faker('id_ID')  # Indonesian locale
    USE_FAKER = True
    print("✓ Faker library loaded (Indonesian locale)")
except ImportError:
    USE_FAKER = False
    print("⚠ Faker not available, using manual generation")

# Set random seed for reproducibility
np.random.seed(42)
random.seed(42)
if USE_FAKER:
    Faker.seed(42)

print("Starting data generation with Faker...")

# ============================================
# 1. LOAD PROVIDED DATA
# ============================================

print("\n1. Loading provided data files...")

# Load city data
city_df = pd.read_excel(r'D:\Pacman_Kaka\SQL\data\city.xlsx')
city_df.columns = ['city_id', 'city_name', 'latitude', 'longitude']
print(f"   ✓ Cities: {len(city_df)} records")

# Load car product data
car_df = pd.read_excel(r'D:\Pacman_Kaka\SQL\data\car_product.xlsx')
print(f"   ✓ Car products: {len(car_df)} records")

# ============================================
# 2. EXTRACT REFERENCE DATA
# ============================================

print("\n2. Extracting reference data...")

# Extract unique brands
brands_list = car_df['brand'].unique()
brands_df = pd.DataFrame({
    'brand_id': range(1, len(brands_list) + 1),
    'brand_name': brands_list
})
print(f"   ✓ Brands: {len(brands_df)} records")

# Extract unique body types
body_types_list = car_df['body_type'].unique()
body_types_df = pd.DataFrame({
    'body_type_id': range(1, len(body_types_list) + 1),
    'body_type_name': body_types_list
})
print(f"   ✓ Body types: {len(body_types_df)} records")

# Extract unique models and map to brands
models_data = []
model_id = 1
for _, row in car_df[['brand', 'model']].drop_duplicates().iterrows():
    brand_id = brands_df[brands_df['brand_name'] == row['brand']]['brand_id'].values[0]
    models_data.append({
        'model_id': model_id,
        'brand_id': brand_id,
        'model_name': row['model']
    })
    model_id += 1

models_df = pd.DataFrame(models_data)
print(f"   ✓ Models: {len(models_df)} records")

# ============================================
# 3. GENERATE USERS DATA WITH FAKER
# ============================================

print("\n3. Generating users data...")

num_users = 100
users_data = []

if USE_FAKER:
    # Use Faker for realistic Indonesian names
    for i in range(1, num_users + 1):
        name = fake.name()
        # Generate phone: +62 8XXXXXXXXXX (10-12 digits after 8)
        num_digits = random.randint(10, 12)
        phone_digits = ''.join([str(random.randint(0, 9)) for _ in range(num_digits - 1)])
        phone = f"+62 8{phone_digits}"
        city_id = random.choice(city_df['city_id'].tolist())
        created_at = fake.date_time_between(start_date='-2y', end_date='now')
        
        users_data.append({
            'user_id': i,
            'name': name,
            'contact': phone,
            'city_id': city_id,
            'created_at': created_at.strftime('%Y-%m-%d %H:%M:%S')
        })
else:
    # Fallback to manual generation
    first_names = [
        'Budi', 'Andi', 'Siti', 'Dewi', 'Rudi', 'Fitri', 'Agus', 'Nina', 'Hadi', 'Lia',
        'Bambang', 'Ratna', 'Dedi', 'Maya', 'Eko', 'Indah', 'Joko', 'Putri', 'Yudi', 'Ayu',
        'Hendro', 'Rina', 'Tono', 'Wati', 'Jaya', 'Sari', 'Arif', 'Lina', 'Danu', 'Tari',
        'Fajar', 'Dian', 'Bima', 'Nita', 'Yoga', 'Citra', 'Rama', 'Ika', 'Adi', 'Mira',
        'Tri', 'Ani', 'Wahyu', 'Yanti', 'Taufik', 'Lastri', 'Ridwan', 'Endang', 'Syahrul', 'Lestari'
    ]
    
    last_names = [
        'Wijaya', 'Santoso', 'Pratama', 'Putra', 'Kusuma', 'Saputra', 'Hidayat', 'Permana',
        'Setiawan', 'Wibowo', 'Suryanto', 'Hakim', 'Rahman', 'Nugroho', 'Susanto', 'Gunawan'
    ]
    
    for i in range(1, num_users + 1):
        first_name = random.choice(first_names)
        last_name = random.choice(last_names)
        full_name = f"{first_name} {last_name}"
        # Generate phone: +62 8XXXXXXXXXX (10-12 digits after 8)
        num_digits = random.randint(10, 12)
        phone_digits = ''.join([str(random.randint(0, 9)) for _ in range(num_digits - 1)])
        phone = f"+62 8{phone_digits}"
        city_id = random.choice(city_df['city_id'].tolist())
        days_ago = random.randint(0, 730)
        created_at = datetime.now() - timedelta(days=days_ago)
        
        users_data.append({
            'user_id': i,
            'name': full_name,
            'contact': phone,
            'city_id': city_id,
            'created_at': created_at.strftime('%Y-%m-%d %H:%M:%S')
        })

users_df = pd.DataFrame(users_data)
print(f"   ✓ Users: {len(users_df)} records")

# ============================================
# 4. PREPARE PRODUCTS DATA WITH FAKER
# ============================================

print("\n4. Preparing products data...")

products_data = []

# Indonesian color names
colors_indonesian = ['Putih', 'Hitam', 'Silver', 'Merah', 'Abu-abu', 'Biru', 'Kuning', 'Hijau', 'Coklat', 'Emas']

for _, row in car_df.iterrows():
    # Map brand to brand_id
    brand_id = brands_df[brands_df['brand_name'] == row['brand']]['brand_id'].values[0]
    
    # Map model to model_id
    model_id = models_df[models_df['model_name'] == row['model']]['model_id'].values[0]
    
    # Map body_type to body_type_id
    body_type_id = body_types_df[body_types_df['body_type_name'] == row['body_type']]['body_type_id'].values[0]
    
    # Generate color
    color = random.choice(colors_indonesian)
    
    # Mileage based on year
    current_year = 2024
    car_age = current_year - row['year']
    mileage = random.randint(5000, 15000) * car_age if car_age > 0 else random.randint(0, 5000)
    
    # Transmission
    transmission = random.choice(['manual', 'automatic'])
    
    # Description with Faker or manual
    if USE_FAKER:
        # Generate more realistic description
        condition = random.choice(['terawat', 'mulus', 'istimewa', 'siap pakai', 'full original'])
        description = f"{row['model']} tahun {row['year']}, warna {color}, kondisi {condition}. {fake.sentence()}"
    else:
        description = f"{row['model']} tahun {row['year']}, warna {color}, kondisi terawat"
    
    products_data.append({
        'product_id': row['product_id'],
        'brand_id': brand_id,
        'model_id': model_id,
        'body_type_id': body_type_id,
        'year': row['year'],
        'price': row['price'],
        'color': color,
        'mileage': mileage,
        'transmission': transmission,
        'description': description
    })

products_df = pd.DataFrame(products_data)
print(f"   ✓ Products: {len(products_df)} records")

# ============================================
# 5. GENERATE ADS DATA WITH FAKER
# ============================================

print("\n5. Generating ads data...")

ads_data = []

for _, product in products_df.iterrows():
    # Random seller (user)
    seller_id = random.randint(1, num_users)
    
    # Title
    model_name = models_df[models_df['model_id'] == product['model_id']]['model_name'].values[0]
    title = f"Dijual {model_name} {product['year']} - {product['color']}"
    
    # Description with more detail
    transmission_label = 'Manual' if product['transmission'] == 'manual' else 'Automatic'
    description = f"{product['description']}, KM {product['mileage']:,}, transmisi {transmission_label}"
    
    if USE_FAKER:
        # Add more realistic details
        extras = [
            "Pajak panjang",
            "Service record lengkap",
            "Surat-surat lengkap",
            "AC dingin",
            "Ban tebal",
            "Interior bersih",
            "Mesin kering",
            "Tidak bekas banjir",
            "Harga negotiable"
        ]
        description += ". " + ", ".join(random.sample(extras, k=random.randint(2, 4))) + "."
    
    # Allow bid (70% yes)
    allow_bid = random.choice([True, True, True, False])
    
    # Date posted (last 6 months)
    if USE_FAKER:
        date_posted = fake.date_time_between(start_date='-180d', end_date='now')
    else:
        days_ago = random.randint(0, 180)
        date_posted = datetime.now() - timedelta(days=days_ago)
    
    # Status (90% active)
    status = random.choice(['active'] * 9 + ['sold'])
    
    ads_data.append({
        'ad_id': product['product_id'],
        'product_id': product['product_id'],
        'user_id': seller_id,
        'title': title,
        'description': description,
        'allow_bid': allow_bid,
        'date_posted': date_posted.strftime('%Y-%m-%d %H:%M:%S'),
        'status': status
    })

ads_df = pd.DataFrame(ads_data)
print(f"   ✓ Ads: {len(ads_df)} records")

# ============================================
# 6. GENERATE BIDS DATA WITH FAKER
# ============================================

print("\n6. Generating bids data...")

bids_data = []
bid_id = 1

# Only create bids for ads that allow bidding
biddable_ads = ads_df[ads_df['allow_bid'] == True]

for _, ad in biddable_ads.iterrows():
    # Random number of bids per ad (0-5)
    num_bids = random.choices([0, 1, 2, 3, 4, 5], weights=[20, 30, 25, 15, 7, 3])[0]
    
    if num_bids == 0:
        continue
    
    product = products_df[products_df['product_id'] == ad['product_id']].iloc[0]
    original_price = product['price']
    
    # Get ad date
    ad_date = datetime.strptime(ad['date_posted'], '%Y-%m-%d %H:%M:%S')
    
    for i in range(num_bids):
        # Random buyer (different from seller)
        buyer_id = random.randint(1, num_users)
        while buyer_id == ad['user_id']:
            buyer_id = random.randint(1, num_users)
        
        # Bid price (85%-98% of original price)
        discount_percent = random.uniform(0.02, 0.15)
        bid_price = int(original_price * (1 - discount_percent))
        
        # Round to nearest million
        bid_price = round(bid_price / 1000000) * 1000000
        
        # Bid date (after ad posted)
        if USE_FAKER:
            max_days = min(30, (datetime.now() - ad_date).days)
            if max_days > 0:
                bid_date = fake.date_time_between(start_date=ad_date, end_date='now')
            else:
                bid_date = ad_date + timedelta(days=1)
        else:
            days_after_ad = random.randint(1, min(30, (datetime.now() - ad_date).days + 1))
            bid_date = ad_date + timedelta(days=days_after_ad)
        
        # Bid status
        if i == num_bids - 1 and random.random() < 0.2:  # 20% chance last bid is accepted
            bid_status = 'accepted'
        elif random.random() < 0.1:  # 10% chance rejected
            bid_status = 'rejected'
        else:
            bid_status = 'sent'
        
        bids_data.append({
            'bid_id': bid_id,
            'ad_id': ad['ad_id'],
            'user_id': buyer_id,
            'bid_price': bid_price,
            'bid_date': bid_date.strftime('%Y-%m-%d %H:%M:%S'),
            'bid_status': bid_status
        })
        
        bid_id += 1

bids_df = pd.DataFrame(bids_data)
print(f"   ✓ Bids: {len(bids_df)} records")

# ============================================
# 7. SAVE TO CSV FILES
# ============================================

print("\n7. Saving to CSV files...")

output_dir = r'D:\Pacman_Kaka\SQL\data'
import os
os.makedirs(output_dir, exist_ok=True)

city_df.to_csv(f'{output_dir}/cities.csv', index=False)
brands_df.to_csv(f'{output_dir}/brands.csv', index=False)
body_types_df.to_csv(f'{output_dir}/body_types.csv', index=False)
models_df.to_csv(f'{output_dir}/models.csv', index=False)
users_df.to_csv(f'{output_dir}/users.csv', index=False)
products_df.to_csv(f'{output_dir}/products.csv', index=False)
ads_df.to_csv(f'{output_dir}/ads.csv', index=False)
bids_df.to_csv(f'{output_dir}/bids.csv', index=False)

print(f"   ✓ All CSV files saved to {output_dir}/")

# ============================================
# 8. GENERATE SAMPLE PREVIEW
# ============================================

print("\n" + "="*60)
print("DATA GENERATION SUMMARY")
print("="*60)
print(f"Generation method: {'Faker (Indonesian)' if USE_FAKER else 'Manual'}")
print(f"\nCities:        {len(city_df):>4} records")
print(f"Brands:        {len(brands_df):>4} records")
print(f"Body Types:    {len(body_types_df):>4} records")
print(f"Models:        {len(models_df):>4} records")
print(f"Users:         {len(users_df):>4} records")
print(f"Products:      {len(products_df):>4} records")
print(f"Ads:           {len(ads_df):>4} records")
print(f"Bids:          {len(bids_df):>4} records")
print("="*60)
print(f"Total records: {len(city_df) + len(brands_df) + len(body_types_df) + len(models_df) + len(users_df) + len(products_df) + len(ads_df) + len(bids_df)}")

# Show sample data
print("\n" + "="*60)
print("SAMPLE DATA PREVIEW")
print("="*60)
print("\nSample Users:")
print(users_df.head(3).to_string(index=False))
print("\nSample Ads:")
print(ads_df[['title', 'allow_bid', 'status']].head(3).to_string(index=False))

print("\n✓ Data generation completed successfully!")
print(f"\nFiles location: {output_dir}/")

if not USE_FAKER:
    print("\n⚠ Note: Faker not available. Using manual generation.")
    print("   To use Faker, install it first: pip install faker")
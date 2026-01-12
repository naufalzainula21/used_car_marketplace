-- ============================================
-- Data Import Script for PostgreSQL
-- Import CSV files into database tables
-- ============================================

-- IMPORTANT: Execute these commands in order to respect foreign key constraints

-- ============================================
-- 1. Import cities (no dependencies)
-- ============================================
COPY cities(city_id, city_name, latitude, longitude)
FROM 'D:/Pacman_Kaka/SQL/data/cities.csv'
DELIMITER ','
CSV HEADER;

-- ============================================
-- 2. Import brands (no dependencies)
-- ============================================
COPY brands(brand_id, brand_name)
FROM 'D:/Pacman_Kaka/SQL/data/brands.csv'
DELIMITER ','
CSV HEADER;

-- ============================================
-- 3. Import body_types (no dependencies)
-- ============================================
COPY body_types(body_type_id, body_type_name)
FROM 'D:/Pacman_Kaka/SQL/data/body_types.csv'
DELIMITER ','
CSV HEADER;

-- ============================================
-- 4. Import models (depends on brands)
-- ============================================
COPY models(model_id, brand_id, model_name)
FROM 'D:/Pacman_Kaka/SQL/data/models.csv'
DELIMITER ','
CSV HEADER;

-- ============================================
-- 5. Import users (depends on cities)
-- ============================================
COPY users(user_id, name, contact, city_id, created_at)
FROM 'D:/Pacman_Kaka/SQL/data/users.csv'
DELIMITER ','
CSV HEADER;

-- ============================================
-- 6. Import products (depends on brands, models, body_types)
-- ============================================
COPY products(product_id, brand_id, model_id, body_type_id, year, price, color, mileage, transmission, description)
FROM 'D:/Pacman_Kaka/SQL/data/products.csv'
DELIMITER ','
CSV HEADER;

-- ============================================
-- 7. Import ads (depends on products, users)
-- ============================================
COPY ads(ad_id, product_id, user_id, title, description, allow_bid, date_posted, status)
FROM 'D:/Pacman_Kaka/SQL/data/ads.csv'
DELIMITER ','
CSV HEADER;

-- ============================================
-- 8. Import bids (depends on ads, users)
-- ============================================
COPY bids(bid_id, ad_id, user_id, bid_price, bid_date, bid_status)
FROM 'D:/Pacman_Kaka/SQL/data/bids.csv'
DELIMITER ','
CSV HEADER;

-- ============================================
-- VERIFICATION QUERIES
-- ============================================

-- Check record counts
SELECT 'cities' AS table_name, COUNT(*) AS record_count FROM cities
UNION ALL
SELECT 'brands', COUNT(*) FROM brands
UNION ALL
SELECT 'body_types', COUNT(*) FROM body_types
UNION ALL
SELECT 'models', COUNT(*) FROM models
UNION ALL
SELECT 'users', COUNT(*) FROM users
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'ads', COUNT(*) FROM ads
UNION ALL
SELECT 'bids', COUNT(*) FROM bids
ORDER BY table_name;

-- Verify relationships
SELECT 'Foreign key check passed' AS status
WHERE EXISTS (
    SELECT 1 FROM users u JOIN cities c ON u.city_id = c.city_id
)
AND EXISTS (
    SELECT 1 FROM models m JOIN brands b ON m.brand_id = b.brand_id
)
AND EXISTS (
    SELECT 1 FROM products p 
    JOIN brands b ON p.brand_id = b.brand_id
    JOIN models m ON p.model_id = m.model_id
    JOIN body_types bt ON p.body_type_id = bt.body_type_id
)
AND EXISTS (
    SELECT 1 FROM ads a 
    JOIN products p ON a.product_id = p.product_id
    JOIN users u ON a.user_id = u.user_id
)
AND EXISTS (
    SELECT 1 FROM bids b
    JOIN ads a ON b.ad_id = a.ad_id
    JOIN users u ON b.user_id = u.user_id
);
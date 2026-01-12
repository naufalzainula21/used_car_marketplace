-- ============================================
-- Used Car Marketplace Database Schema
-- DBMS: PostgreSQL
-- ============================================

-- Drop existing tables if they exist (for clean setup)
DROP TABLE IF EXISTS bids CASCADE;
DROP TABLE IF EXISTS ads CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS models CASCADE;
DROP TABLE IF EXISTS brands CASCADE;
DROP TABLE IF EXISTS body_types CASCADE;
DROP TABLE IF EXISTS cities CASCADE;

-- ============================================
-- REFERENCE TABLES
-- ============================================

-- Table: cities
CREATE TABLE cities (
    city_id INTEGER PRIMARY KEY,
    city_name VARCHAR(100) NOT NULL UNIQUE,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL
);

-- Table: brands
CREATE TABLE brands (
    brand_id SERIAL PRIMARY KEY,
    brand_name VARCHAR(50) NOT NULL UNIQUE
);

-- Table: body_types
CREATE TABLE body_types (
    body_type_id SERIAL PRIMARY KEY,
    body_type_name VARCHAR(50) NOT NULL UNIQUE
);

-- Table: models
CREATE TABLE models (
    model_id SERIAL PRIMARY KEY,
    brand_id INTEGER NOT NULL,
    model_name VARCHAR(100) NOT NULL,
    FOREIGN KEY (brand_id) REFERENCES brands(brand_id) ON DELETE CASCADE,
    UNIQUE (brand_id, model_name)
);

-- ============================================
-- CORE TABLES
-- ============================================

-- Table: users
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    contact VARCHAR(50) NOT NULL UNIQUE,
    city_id INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (city_id) REFERENCES cities(city_id) ON DELETE RESTRICT
);

-- Table: products
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    brand_id INTEGER NOT NULL,
    model_id INTEGER NOT NULL,
    body_type_id INTEGER NOT NULL,
    year INTEGER NOT NULL CHECK (year >= 1900 AND year <= EXTRACT(YEAR FROM CURRENT_DATE)),
    price BIGINT NOT NULL CHECK (price > 0),
    color VARCHAR(50),
    mileage INTEGER CHECK (mileage >= 0),
    transmission VARCHAR(20) NOT NULL CHECK (transmission IN ('manual', 'automatic')),
    description TEXT,
    FOREIGN KEY (brand_id) REFERENCES brands(brand_id) ON DELETE RESTRICT,
    FOREIGN KEY (model_id) REFERENCES models(model_id) ON DELETE RESTRICT,
    FOREIGN KEY (body_type_id) REFERENCES body_types(body_type_id) ON DELETE RESTRICT
);

-- Table: ads
CREATE TABLE ads (
    ad_id SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL UNIQUE,
    user_id INTEGER NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    allow_bid BOOLEAN NOT NULL DEFAULT FALSE,
    date_posted TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'sold', 'closed')),
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Table: bids
CREATE TABLE bids (
    bid_id SERIAL PRIMARY KEY,
    ad_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL,
    bid_price BIGINT NOT NULL CHECK (bid_price > 0),
    bid_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    bid_status VARCHAR(20) NOT NULL DEFAULT 'sent' CHECK (bid_status IN ('sent', 'accepted', 'rejected')),
    FOREIGN KEY (ad_id) REFERENCES ads(ad_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ============================================
-- INDEXES FOR PERFORMANCE
-- ============================================

-- Index for searching products by brand
CREATE INDEX idx_products_brand ON products(brand_id);

-- Index for searching products by model
CREATE INDEX idx_products_model ON products(model_id);

-- Index for searching products by year
CREATE INDEX idx_products_year ON products(year);

-- Index for searching ads by user (seller)
CREATE INDEX idx_ads_user ON ads(user_id);

-- Index for searching ads by date
CREATE INDEX idx_ads_date ON ads(date_posted DESC);

-- Index for searching bids by ad
CREATE INDEX idx_bids_ad ON bids(ad_id);

-- Index for searching bids by user (buyer)
CREATE INDEX idx_bids_user ON bids(user_id);

-- Index for city-based searches
CREATE INDEX idx_users_city ON users(city_id);

-- ============================================
-- COMMENTS FOR DOCUMENTATION
-- ============================================

COMMENT ON TABLE cities IS 'Stores city information with geolocation data';
COMMENT ON TABLE brands IS 'Stores car brand/manufacturer information';
COMMENT ON TABLE body_types IS 'Stores car body type categories (SUV, Sedan, etc)';
COMMENT ON TABLE models IS 'Stores car models linked to brands';
COMMENT ON TABLE users IS 'Stores user account information for buyers and sellers';
COMMENT ON TABLE products IS 'Stores used car product details';
COMMENT ON TABLE ads IS 'Stores advertisement postings for products';
COMMENT ON TABLE bids IS 'Stores buyer bid offers on advertisements';

COMMENT ON COLUMN products.mileage IS 'Distance traveled by car in kilometers';
COMMENT ON COLUMN products.transmission IS 'Transmission type: manual or automatic';
COMMENT ON COLUMN ads.allow_bid IS 'Whether seller allows price negotiation';
COMMENT ON COLUMN ads.status IS 'Advertisement status: active, sold, or closed';
COMMENT ON COLUMN bids.bid_status IS 'Bid status: sent, accepted, or rejected';
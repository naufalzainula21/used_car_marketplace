-- ============================================
-- Reset Sequences After Data Import
-- Run this AFTER importing data to ensure auto-increment works correctly
-- ============================================

-- This is necessary because COPY command doesn't automatically update sequences
-- If you insert new records without resetting sequences, you'll get duplicate key errors

-- Reset brands sequence
SELECT setval('brands_brand_id_seq', (SELECT MAX(brand_id) FROM brands));

-- Reset body_types sequence
SELECT setval('body_types_body_type_id_seq', (SELECT MAX(body_type_id) FROM body_types));

-- Reset models sequence
SELECT setval('models_model_id_seq', (SELECT MAX(model_id) FROM models));

-- Reset users sequence
SELECT setval('users_user_id_seq', (SELECT MAX(user_id) FROM users));

-- Reset products sequence
SELECT setval('products_product_id_seq', (SELECT MAX(product_id) FROM products));

-- Reset ads sequence
SELECT setval('ads_ad_id_seq', (SELECT MAX(ad_id) FROM ads));

-- Reset bids sequence
SELECT setval('bids_bid_id_seq', (SELECT MAX(bid_id) FROM bids));

-- Verify sequences are set correctly
SELECT 
    'brands_brand_id_seq' AS sequence_name,
    last_value AS current_value
FROM brands_brand_id_seq
UNION ALL
SELECT 'body_types_body_type_id_seq', last_value FROM body_types_body_type_id_seq
UNION ALL
SELECT 'models_model_id_seq', last_value FROM models_model_id_seq
UNION ALL
SELECT 'users_user_id_seq', last_value FROM users_user_id_seq
UNION ALL
SELECT 'products_product_id_seq', last_value FROM products_product_id_seq
UNION ALL
SELECT 'ads_ad_id_seq', last_value FROM ads_ad_id_seq
UNION ALL
SELECT 'bids_bid_id_seq', last_value FROM bids_bid_id_seq;
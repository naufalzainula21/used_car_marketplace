-- ============================================
-- ANALYTICAL QUERIES
-- Used Car Marketplace Database
-- ============================================

-- ============================================
-- QUERY 1: Ranking popularitas model mobil berdasarkan jumlah bid
-- Weight: 2%
-- ============================================

/*
Business Purpose:
Analyze which car models are most popular based on buyer interest (bid count).
Helps identify market trends and high-demand vehicles.
*/

SELECT 
    m.model_name AS model,
    COUNT(DISTINCT p.product_id) AS count_product,
    COUNT(b.bid_id) AS count_bid
FROM 
    models m
    LEFT JOIN products p ON m.model_id = p.model_id
    LEFT JOIN ads a ON p.product_id = a.product_id
    LEFT JOIN bids b ON a.ad_id = b.ad_id
GROUP BY 
    m.model_name
ORDER BY 
    count_bid DESC,
    count_product DESC;

/*
Expected Output:
model              | count_product | count_bid
-------------------+---------------+-----------
Toyota Yaris       |            10 |        25
Daihatsu Ayla      |             8 |        18
Honda Jazz         |             5 |        12
... (all models ranked by popularity)

Insights:
- Models with high bid counts indicate strong buyer interest
- Helps sellers price competitively for popular models
- Identifies market gaps for less popular models
*/

-- ============================================
-- QUERY 2: Membandingkan harga mobil berdasarkan harga rata-rata per kota
-- Weight: 4%
-- ============================================

/*
Business Purpose:
Compare individual car prices against the average price in their city.
Helps identify overpriced or underpriced listings by location.
Uses window function for efficient calculation.
*/

SELECT 
    c.city_name AS nama_kota,
    b.brand_name AS merk,
    m.model_name AS model,
    p.year,
    p.price,
    AVG(p.price) OVER (PARTITION BY c.city_id) AS avg_car_city
FROM 
    products p
    JOIN brands b ON p.brand_id = b.brand_id
    JOIN models m ON p.model_id = m.model_id
    JOIN ads a ON p.product_id = a.product_id
    JOIN users u ON a.user_id = u.user_id
    JOIN cities c ON u.city_id = c.city_id
ORDER BY 
    c.city_name, 
    p.price;

/*
Expected Output:
nama_kota          | merk     | model         | year | price      | avg_car_city
-------------------+----------+---------------+------+------------+-------------
Kota Bandung       | Toyota   | Toyota Agya   | 2015 | 110000000  | 185000000
Kota Bandung       | Honda    | Honda Jazz    | 2018 | 195000000  | 185000000
Kota Jakarta Pusat | Daihatsu | Daihatsu Ayla | 2016 | 125000000  | 173250000
...

Insights:
- Prices significantly below avg_car_city = good deal
- Prices above average may be overpriced or premium condition
- Geographic pricing patterns visible
*/

-- Alternative: Show only cars with price difference from average
SELECT 
    c.city_name AS nama_kota,
    m.model_name AS model,
    p.price,
    AVG(p.price) OVER (PARTITION BY c.city_id) AS avg_car_city,
    p.price - AVG(p.price) OVER (PARTITION BY c.city_id) AS difference,
    ROUND(((p.price - AVG(p.price) OVER (PARTITION BY c.city_id)) / 
           AVG(p.price) OVER (PARTITION BY c.city_id) * 100)::numeric, 2) AS percent_diff
FROM 
    products p
    JOIN models m ON p.model_id = m.model_id
    JOIN ads a ON p.product_id = a.product_id
    JOIN users u ON a.user_id = u.user_id
    JOIN cities c ON u.city_id = c.city_id
ORDER BY 
    percent_diff DESC;

-- ============================================
-- QUERY 3: Perbandingan tanggal bid dengan bid selanjutnya untuk suatu model
-- Weight: 4%
-- ============================================

/*
Business Purpose:
Track bidding timeline and price progression for specific car model.
Shows negotiation patterns and how quickly buyers respond.
Uses LEAD() window function to compare consecutive bids.
*/

SELECT 
    m.model_name AS model,
    b.user_id,
    b.bid_date AS first_bid_date,
    LEAD(b.bid_date) OVER (PARTITION BY a.ad_id ORDER BY b.bid_date) AS next_bid_date,
    b.bid_price AS first_bid_price,
    LEAD(b.bid_price) OVER (PARTITION BY a.ad_id ORDER BY b.bid_date) AS next_bid_price
FROM 
    bids b
    JOIN ads a ON b.ad_id = a.ad_id
    JOIN products p ON a.product_id = p.product_id
    JOIN models m ON p.model_id = m.model_id
WHERE 
    m.model_name = 'Toyota Yaris'  -- Change to any model
ORDER BY 
    a.ad_id,
    b.bid_date;

/*
Expected Output:
model        | user_id | first_bid_date       | next_bid_date        | first_bid_price | next_bid_price
-------------+---------+----------------------+----------------------+-----------------+---------------
Toyota Yaris |      15 | 2025-08-15 10:30:00  | 2025-08-17 14:20:00  | 165000000       | 163000000
Toyota Yaris |      23 | 2025-08-17 14:20:00  | 2025-08-20 09:15:00  | 163000000       | 160000000
Toyota Yaris |      45 | 2025-08-20 09:15:00  | NULL                 | 160000000       | NULL
...

Insights:
- Time gap between bids shows negotiation pace
- Price reduction pattern shows negotiation strategy
- Last bid (next_bid_date = NULL) shows final offer
*/

-- Alternative: Calculate time difference between bids
SELECT 
    m.model_name AS model,
    b.user_id,
    b.bid_date AS first_bid_date,
    LEAD(b.bid_date) OVER (PARTITION BY a.ad_id ORDER BY b.bid_date) AS next_bid_date,
    LEAD(b.bid_date) OVER (PARTITION BY a.ad_id ORDER BY b.bid_date) - b.bid_date AS time_to_next_bid,
    b.bid_price AS first_bid_price,
    LEAD(b.bid_price) OVER (PARTITION BY a.ad_id ORDER BY b.bid_date) AS next_bid_price,
    b.bid_price - LEAD(b.bid_price) OVER (PARTITION BY a.ad_id ORDER BY b.bid_date) AS price_drop
FROM 
    bids b
    JOIN ads a ON b.ad_id = a.ad_id
    JOIN products p ON a.product_id = p.product_id
    JOIN models m ON p.model_id = m.model_id
WHERE 
    m.model_name = 'Toyota Yaris'
ORDER BY 
    a.ad_id,
    b.bid_date;

-- ============================================
-- QUERY 4: Perbandingan persentase perbedaan harga vs avg bid (6 bulan)
-- Weight: 4%
-- ============================================

/*
Business Purpose:
Compare average listing price vs average bid price for each model.
Shows typical discount buyers expect and negotiation leverage.
Filtered to last 6 months for current market conditions.
*/

SELECT 
    m.model_name AS model,
    AVG(p.price) AS avg_price,
    AVG(b.bid_price) AS avg_bid_6month,
    AVG(p.price) - AVG(b.bid_price) AS difference,
    ROUND(((AVG(p.price) - AVG(b.bid_price)) / AVG(p.price) * 100)::numeric, 2) AS difference_percent
FROM 
    products p
    JOIN models m ON p.model_id = m.model_id
    JOIN ads a ON p.product_id = a.product_id
    LEFT JOIN bids b ON a.ad_id = b.ad_id 
        AND b.bid_date >= CURRENT_DATE - INTERVAL '6 months'
GROUP BY 
    m.model_name
HAVING 
    AVG(b.bid_price) IS NOT NULL  -- Only models with bids
ORDER BY 
    difference_percent DESC;

/*
Expected Output:
model              | avg_price  | avg_bid_6month | difference | difference_percent
-------------------+------------+----------------+------------+-------------------
Toyota Yaris       | 173250000  | 167250000      | 6000000    | 3.46
Daihatsu Ayla      | 202250000  | 201050000      | 1200000    | 0.59
Honda Jazz         | 195000000  | 189500000      | 5500000    | 2.82
...

Insights:
- Higher difference_percent = stronger seller position
- Lower difference_percent = more competitive market
- Negative values indicate bids above asking (rare)
- Helps sellers set realistic asking prices
*/

-- Alternative: Include product count and bid count
SELECT 
    m.model_name AS model,
    COUNT(DISTINCT p.product_id) AS product_count,
    COUNT(b.bid_id) AS bid_count,
    AVG(p.price) AS avg_price,
    AVG(b.bid_price) AS avg_bid_6month,
    ROUND(((AVG(p.price) - AVG(b.bid_price)) / AVG(p.price) * 100)::numeric, 2) AS difference_percent
FROM 
    products p
    JOIN models m ON p.model_id = m.model_id
    JOIN ads a ON p.product_id = a.product_id
    LEFT JOIN bids b ON a.ad_id = b.ad_id 
        AND b.bid_date >= CURRENT_DATE - INTERVAL '6 months'
GROUP BY 
    m.model_name
HAVING 
    COUNT(b.bid_id) > 0
ORDER BY 
    difference_percent DESC;

-- ============================================
-- QUERY 5: Window function rata-rata harga bid 6 bulan terakhir per model
-- Weight: 5%
-- ============================================

/*
Business Purpose:
Track monthly average bid prices over 6-month period for trend analysis.
Shows pricing momentum and seasonality.
Uses conditional aggregation for month-by-month breakdown.
*/

SELECT 
    b.brand_name AS merk,
    m.model_name AS model,
    AVG(CASE WHEN bi.bid_date >= CURRENT_DATE - INTERVAL '6 months' 
             AND bi.bid_date < CURRENT_DATE - INTERVAL '5 months' 
             THEN bi.bid_price END) AS m_min_6,
    AVG(CASE WHEN bi.bid_date >= CURRENT_DATE - INTERVAL '5 months' 
             AND bi.bid_date < CURRENT_DATE - INTERVAL '4 months' 
             THEN bi.bid_price END) AS m_min_5,
    AVG(CASE WHEN bi.bid_date >= CURRENT_DATE - INTERVAL '4 months' 
             AND bi.bid_date < CURRENT_DATE - INTERVAL '3 months' 
             THEN bi.bid_price END) AS m_min_4,
    AVG(CASE WHEN bi.bid_date >= CURRENT_DATE - INTERVAL '3 months' 
             AND bi.bid_date < CURRENT_DATE - INTERVAL '2 months' 
             THEN bi.bid_price END) AS m_min_3,
    AVG(CASE WHEN bi.bid_date >= CURRENT_DATE - INTERVAL '2 months' 
             AND bi.bid_date < CURRENT_DATE - INTERVAL '1 month' 
             THEN bi.bid_price END) AS m_min_2,
    AVG(CASE WHEN bi.bid_date >= CURRENT_DATE - INTERVAL '1 month' 
             THEN bi.bid_price END) AS m_min_1
FROM 
    products p
    JOIN brands b ON p.brand_id = b.brand_id
    JOIN models m ON p.model_id = m.model_id
    JOIN ads a ON p.product_id = a.product_id
    LEFT JOIN bids bi ON a.ad_id = bi.ad_id
WHERE 
    m.model_name = 'Toyota Yaris'  -- Change to any model
GROUP BY 
    b.brand_name, 
    m.model_name;

/*
Expected Output:
merk   | model        | m_min_6   | m_min_5   | m_min_4   | m_min_3   | m_min_2   | m_min_1
-------+--------------+-----------+-----------+-----------+-----------+-----------+-----------
Toyota | Toyota Yaris | 156000000 | 155530000 | 156500000 | 156700000 | 157750000 | 158760000

Insights:
- Upward trend = increasing demand/prices
- Downward trend = weakening market
- Flat trend = stable market conditions
- NULL values = no bids in that month
*/

-- Alternative: All models with trend indicator
WITH monthly_bids AS (
    SELECT 
        m.model_name,
        AVG(CASE WHEN bi.bid_date >= CURRENT_DATE - INTERVAL '6 months' 
                 AND bi.bid_date < CURRENT_DATE - INTERVAL '5 months' 
                 THEN bi.bid_price END) AS m_min_6,
        AVG(CASE WHEN bi.bid_date >= CURRENT_DATE - INTERVAL '1 month' 
                 THEN bi.bid_price END) AS m_min_1
    FROM 
        products p
        JOIN models m ON p.model_id = m.model_id
        JOIN ads a ON p.product_id = a.product_id
        LEFT JOIN bids bi ON a.ad_id = bi.ad_id
    GROUP BY 
        m.model_name
)
SELECT 
    model_name,
    m_min_6,
    m_min_1,
    m_min_1 - m_min_6 AS price_change,
    CASE 
        WHEN m_min_1 > m_min_6 THEN 'UPWARD'
        WHEN m_min_1 < m_min_6 THEN 'DOWNWARD'
        ELSE 'STABLE'
    END AS trend
FROM 
    monthly_bids
WHERE 
    m_min_6 IS NOT NULL 
    AND m_min_1 IS NOT NULL
ORDER BY 
    price_change DESC;

-- ============================================
-- ADDITIONAL ANALYSIS QUERIES
-- ============================================

-- Most active bidders
SELECT 
    u.user_id,
    u.name,
    COUNT(b.bid_id) AS total_bids,
    AVG(b.bid_price) AS avg_bid_price,
    MIN(b.bid_date) AS first_bid_date,
    MAX(b.bid_date) AS last_bid_date
FROM 
    users u
    JOIN bids b ON u.user_id = b.user_id
GROUP BY 
    u.user_id, u.name
ORDER BY 
    total_bids DESC
LIMIT 10;

-- Conversion rate by model (bids to sales)
SELECT 
    m.model_name,
    COUNT(DISTINCT a.ad_id) AS total_ads,
    COUNT(DISTINCT CASE WHEN a.status = 'sold' THEN a.ad_id END) AS sold_ads,
    COUNT(b.bid_id) AS total_bids,
    ROUND((COUNT(DISTINCT CASE WHEN a.status = 'sold' THEN a.ad_id END)::numeric / 
           NULLIF(COUNT(DISTINCT a.ad_id), 0) * 100), 2) AS conversion_rate_percent
FROM 
    models m
    LEFT JOIN products p ON m.model_id = p.model_id
    LEFT JOIN ads a ON p.product_id = a.product_id
    LEFT JOIN bids b ON a.ad_id = b.ad_id
GROUP BY 
    m.model_name
HAVING 
    COUNT(DISTINCT a.ad_id) > 0
ORDER BY 
    conversion_rate_percent DESC;

-- Average time to first bid by model
SELECT 
    m.model_name,
    AVG(EXTRACT(EPOCH FROM (b.min_bid_date - a.date_posted)) / 86400)::numeric(10,2) AS avg_days_to_first_bid
FROM 
    ads a
    JOIN products p ON a.product_id = p.product_id
    JOIN models m ON p.model_id = m.model_id
    JOIN (
        SELECT ad_id, MIN(bid_date) AS min_bid_date
        FROM bids
        GROUP BY ad_id
    ) b ON a.ad_id = b.ad_id
GROUP BY 
    m.model_name
ORDER BY 
    avg_days_to_first_bid ASC;
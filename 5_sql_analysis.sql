USE BanggoodAnalysis;
GO

select count(*) as total_products from products;

-- Top 5 Best Value Products
SELECT TOP 5 product_name, category, price, rating, reviews, ROUND(value_score,3) AS value_score
FROM products ORDER BY value_score DESC;


-- Category Dashboard
SELECT category, COUNT(*) AS products, ROUND(AVG(price),2) AS avg_price, ROUND(AVG(rating),2) AS avg_rating
FROM products GROUP BY category;


-- 1. Average Price, Rating & Product Count per Category
PRINT '1. Category Summary Dashboard';
SELECT 
    category,
    COUNT(*) AS product_count,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(rating), 2) AS avg_rating,
    ROUND(AVG(value_score), 2) AS avg_value_score
FROM products
GROUP BY category
ORDER BY avg_value_score DESC;


-- 2. Average Rating per Category (Sorted Best → Worst)
PRINT '2. Average Rating per Category';
SELECT 
    category,
    ROUND(AVG(rating), 2) AS avg_rating,
    COUNT(*) AS rated_products
FROM products
GROUP BY category
ORDER BY avg_rating DESC;


-- 3. Top 5 Most Reviewed Products per Category
PRINT '3. Top 5 Most Reviewed Products per Category';
WITH Ranked AS (
    SELECT 
        product_name,
        category,
        reviews,
        rating,
        price,
        ROW_NUMBER() OVER (PARTITION BY category ORDER BY reviews DESC) AS rn
    FROM products
)
SELECT 
    category,
    product_name,
    reviews,
    rating,
    price
FROM Ranked
WHERE rn <= 5
ORDER BY category, reviews DESC;


-- 4. Best Value Products Overall (Top 10)
PRINT '4. Top 10 Best Value Products (Highest Value Score)';
SELECT TOP 10
    product_name,
    category,
    price,
    rating,
    reviews,
    ROUND(value_score, 3) AS value_score
FROM products
ORDER BY value_score DESC;


-- 5. Price Tier Distribution
PRINT '5. Product Count by Price Tier';
SELECT 
    price_tier,
    COUNT(*) AS product_count,
    ROUND(AVG(price), 2) AS avg_price_in_tier
FROM products
GROUP BY price_tier
ORDER BY product_count DESC;


-- 6. Hidden Gems: High Rating + Low Price + Decent Reviews
PRINT '6. Hidden Gems (Rating ≥ 4.5, Price < $60, Reviews ≥ 100)';
SELECT 
    product_name,
    category,
    price,
    rating,
    reviews,
    ROUND(value_score, 2) AS value_score
FROM products
WHERE rating >= 4.5 
  AND price < 60 
  AND reviews >= 100
ORDER BY value_score DESC;


-- 7. Popularity Analysis (Popular = Top 25% by Reviews)
PRINT '7. Popular vs Non-Popular Comparison';
SELECT 
    CASE WHEN is_popular = 1 THEN 'Popular (Top 25%)' ELSE 'Regular' END AS popularity_group,
    COUNT(*) AS product_count,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(rating), 2) AS avg_rating,
    ROUND(AVG(reviews), 0) AS avg_reviews
FROM products
GROUP BY is_popular
ORDER BY product_count DESC;


-- 8. STOCK AVAILABILITY ANALYSIS (NEW!)
PRINT '8. Stock Availability Analysis';
SELECT 
    category,
    COUNT(*) AS total_products,
    SUM(CASE WHEN in_stock = 1 THEN 1 ELSE 0 END) AS in_stock_count,
    ROUND(100.0 * SUM(CASE WHEN in_stock = 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS stock_availability_pct,
    SUM(CASE WHEN in_stock = 0 THEN 1 ELSE 0 END) AS out_of_stock_count
FROM products
GROUP BY category
ORDER BY stock_availability_pct ASC;  -- Worst stock first


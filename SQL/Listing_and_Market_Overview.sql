
USE Airbnb

-- Total listings
SELECT
    COUNT(*) AS total_listings,
    COUNT(DISTINCT id) AS unique_listings,
    COUNT(DISTINCT host_id) AS unique_hosts
FROM dbo.listings_cleaned
/*
The dataset contains 43,751 listings managed by 21,024 unique hosts.
*/

-- Top 15 neighbourhoods by listing count
SELECT TOP 15
    neighbourhood_cleansed AS neighbourhood,
    COUNT(*) AS total_listings,
    COUNT(DISTINCT host_id) AS unique_hosts
FROM dbo.listings_cleaned
GROUP BY neighbourhood_cleansed
ORDER BY total_listings DESC
/*
1. Long Beach leads with 1,845 listings and 1,150 hosts.
2. Hollywood ranks second with 1,595 listings.
3. Venice ranks third with 1,535 listings.
4. West Hollywood and Santa Monica are also major listing markets.
5. Exposition Park has 906 listings but only 85 unique hosts, suggesting
 a much higher concentration of listings among fewer hosts.
*/

-- Property type distribution
SELECT
    property_type,
    COUNT(*) AS total_listings,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS listing_percentage
FROM dbo.listings_cleaned
GROUP BY property_type
ORDER BY total_listings DESC
/*
Entire home: 13,553 listings (30.98%) — the largest category
Entire rental unit: 10,209 (23.33%)
Private room in home: 5,571 (12.73%)
Entire guesthouse: 2,926 (6.69%)
Private room in rental unit: 2,373 (5.42%)

The top two categories alone account for 54.31% of all listings. 
This suggests that the market has a strong presence of entire-place accommodation.
*/

-- Room type distribution
SELECT
    room_type,
    COUNT(*) AS total_listings,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER()
        AS DECIMAL(10,2)
    ) AS listing_percentage
FROM dbo.listings_cleaned
GROUP BY room_type
ORDER BY total_listings DESC
/*
Entire homes/apartments dominate the LA Airbnb market, representing nearly
three-quarters of all listings. Private rooms make up another 24.21%, while
hotel and shared rooms have a very small presence.
*/

-- Average price by room type
SELECT
    room_type,
    COUNT(*) AS total_listings,
    COUNT(price) AS listings_with_price,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(MIN(price), 2) AS min_price,
    ROUND(MAX(price), 2) AS max_price
FROM dbo.listings_cleaned
GROUP BY room_type
ORDER BY avg_price DESC

/*
1. Hotel rooms have the highest average price, followed by entire homes/apartments.
2. Private rooms are considerably more affordable.
3. Shared rooms have the lowest average price.
4. The maximum prices are very high in some categories, so outliers may be pulling 
 up the averages.
*/


-- Median price by room type
SELECT DISTINCT
    room_type,
    PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY price)
        OVER (PARTITION BY room_type) AS median_price
FROM dbo.listings_cleaned
WHERE price IS NOT NULL
ORDER BY median_price DESC
/*
Average prices are considerably higher than median prices across all
four room types. This suggests that expensive listings are pulling 
the averages upward.

For example,the median entire home price is $282, compared with an average of $463.59
*/


-- Pricing by neighbourhood
WITH price_stats AS
(
    SELECT
        neighbourhood_cleansed AS neighbourhood,
        COUNT(*) AS total_listings,
        AVG(price) AS avg_price
    FROM dbo.listings_cleaned
    WHERE price IS NOT NULL
    GROUP BY neighbourhood_cleansed
),
median_stats AS
(
    SELECT DISTINCT
        neighbourhood_cleansed AS neighbourhood,
        PERCENTILE_CONT(0.5)
            WITHIN GROUP (ORDER BY price)
            OVER (PARTITION BY neighbourhood_cleansed) AS median_price
    FROM dbo.listings_cleaned
    WHERE price IS NOT NULL
)
SELECT
    p.neighbourhood,
    p.total_listings,
    ROUND(p.avg_price, 2) AS avg_price,
    ROUND(m.median_price, 2) AS median_price
FROM price_stats p
JOIN median_stats m
    ON p.neighbourhood = m.neighbourhood
WHERE p.total_listings >= 50
ORDER BY median_price DESC
/*
1. Bel-Air has the highest median price, around $1,814 per night.
2. Malibu and Hollywood Hills West also show premium pricing.
3. Exposition Park has the lowest median among the neighbourhoods in this result.

These are listing-level prices, not confirmed booking prices. Smaller 
neighbourhood samples should be interpreted carefully.
*/


-- Availability by neighbourhood
SELECT
    neighbourhood_cleansed AS neighbourhood,
    COUNT(*) AS total_listings,
    ROUND(AVG(CAST(availability_365 AS FLOAT)), 2)
        AS avg_available_days,
    ROUND(
        AVG(CAST(availability_365 AS FLOAT)) * 100.0 / 365,
        2
    ) AS availability_percentage
FROM dbo.listings_cleaned
GROUP BY neighbourhood_cleansed
HAVING COUNT(*) >= 50
ORDER BY availability_percentage DESC
/*
1. Exposition Park has high calendar availability (77.26%) and a 
 relatively low median nightly price ($48.13).
2. Bel-Air has both premium pricing ($1,814.18 median) and high 
 calendar availability (76.25%).
3. Venice has lower availability (53.81%) despite having 1,535 listings.
4. High availability does not necessarily mean low demand. Calendar 
 availability is not confirmed occupancy or booking data.
*/


-- Guest ratings by room type
SELECT
    room_type,
    COUNT(*) AS total_listings,
    COUNT(review_scores_rating) AS rated_listings,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(AVG(number_of_reviews), 2) AS avg_reviews
FROM dbo.listings_cleaned
GROUP BY room_type
ORDER BY avg_rating DESC
/*
Entire homes have the highest average rating (4.81), while
hotel rooms have the lowest (4.44). These are listing-level averages, 
not individual review ratings.
*/


-- Average price and rating by guest capacity
SELECT
    accommodates AS guest_capacity,
    COUNT(*) AS total_listings,
    COUNT(price) AS listings_with_price,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating
FROM dbo.listings_cleaned
GROUP BY accommodates
ORDER BY guest_capacity;
/*
1. Capacity of 1 guest: average price $97.38.
2. Capacity of 4 guests: average price $310.35.
3. Capacity of 8 guests: average price $782.28.
4. Capacity of 16 guests: average price $1,885.10.
Average ratings remain relatively stable, between 4.75 and 4.82 across capacities.

Business insight: Larger-capacity properties generally command higher nightly prices, 
while guest ratings remain fairly consistent. This suggests capacity is associated more
strongly with pricing than with average ratings.

Note: These are averages, not proof that capacity alone causes higher prices.
*/

-- Pricing and ratings by bedroom count
SELECT
    bedrooms,
    COUNT(*) AS total_listings,
    COUNT(price) AS listings_with_price,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating
FROM dbo.listings_cleaned
WHERE bedrooms IS NOT NULL
GROUP BY bedrooms
ORDER BY bedrooms;
/*
1-bedroom listings: average price $206.42
2-bedroom listings: $360.81
3-bedroom listings: $561.47
4-bedroom listings: $864.75
5-bedroom listings: $1,441.95

Average ratings remain mostly between 4.71 and 4.89.
*/

-- Superhost performance comparison
SELECT
    host_is_superhost,
    COUNT(*) AS total_listings,
    COUNT(price) AS listings_with_price,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(AVG(number_of_reviews), 2) AS avg_reviews
FROM dbo.listings_cleaned
GROUP BY host_is_superhost
ORDER BY host_is_superhost DESC;
/*
1. Higher ratings: Superhosts have an average rating of 4.88 compared with 4.70
 for non-Superhosts.
2. More reviews: Superhost listings average 72 reviews, compared with 23.
3. Higher prices: Superhost listings have an average price approximately 11.3% 
 higher.
4. Potential pricing advantage: Stronger guest ratings and review activity are 
 associated with Superhost status and higher average prices.

There are also 203 listings with a NULL Superhost status. We'll keep these 
 separate rather than assuming they are non-Superhosts.
*/

-- Host portfolio size and listing performance
WITH host_portfolio AS (
    SELECT
        host_id,
        COUNT(*) AS host_listing_count,
        AVG(price) AS avg_host_price,
        AVG(review_scores_rating) AS avg_host_rating
    FROM dbo.listings_cleaned
    GROUP BY host_id
)
SELECT
    CASE
        WHEN host_listing_count = 1 THEN '1 Listing'
        WHEN host_listing_count BETWEEN 2 AND 5 THEN '2-5 Listings'
        WHEN host_listing_count BETWEEN 6 AND 10 THEN '6-10 Listings'
        ELSE '11+ Listings'
    END AS host_category,
    COUNT(*) AS total_hosts,
    SUM(host_listing_count) AS total_listings,
    ROUND(AVG(avg_host_price), 2) AS avg_price,
    ROUND(AVG(avg_host_rating), 2) AS avg_rating
FROM host_portfolio
GROUP BY
    CASE
        WHEN host_listing_count = 1 THEN '1 Listing'
        WHEN host_listing_count BETWEEN 2 AND 5 THEN '2-5 Listings'
        WHEN host_listing_count BETWEEN 6 AND 10 THEN '6-10 Listings'
        ELSE '11+ Listings'
    END
ORDER BY MIN(host_listing_count);
/*
Key business insights
1. Large portfolios: Just 433 hosts manage 11,280 listings, approximately 
 25.8% of the entire listing inventory.
2. Higher average prices: Hosts with 11+ listings have the highest average 
 price ($420.76).
3. Rating difference: Single-listing hosts have the highest average rating 
 (4.85), while hosts with 11+ listings average 4.67.
4. Potential trade-off: Larger portfolios are associated with higher prices 
 but somewhat lower average ratings.
*/
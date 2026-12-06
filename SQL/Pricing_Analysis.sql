USE Airbnb

-- 1. Overall listing price distribution
WITH price_stats AS
(
    SELECT
        price,
        PERCENTILE_CONT(0.25)
            WITHIN GROUP (ORDER BY price) OVER () AS q1_price,
        PERCENTILE_CONT(0.50)
            WITHIN GROUP (ORDER BY price) OVER () AS median_price,
        PERCENTILE_CONT(0.75)
            WITHIN GROUP (ORDER BY price) OVER () AS q3_price
    FROM dbo.listings_cleaned
    WHERE price IS NOT NULL
)
SELECT
    COUNT(*) AS listings_with_price,
    ROUND(MIN(price), 2) AS min_price,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(MAX(q1_price), 2) AS q1_price,
    ROUND(MAX(median_price), 2) AS median_price,
    ROUND(MAX(q3_price), 2) AS q3_price,
    ROUND(MAX(price), 2) AS max_price
FROM price_stats;
/*
The average ($383.40) is considerably higher than the median ($223.67), 
 suggesting that high-priced listings are pulling the average upward.
*/

-- 2. Listing distribution by price range

WITH price_categories AS
(
    SELECT
        CASE
            WHEN price < 100 THEN 'Budget (<$100)'
            WHEN price < 200 THEN '$100-$199'
            WHEN price < 300 THEN '$200-$299'
            WHEN price < 500 THEN '$300-$499'
            WHEN price < 1000 THEN '$500-$999'
            ELSE 'Premium ($1000+)'
        END AS price_range
    FROM dbo.listings_cleaned
    WHERE price IS NOT NULL
)
SELECT
    price_range,
    COUNT(*) AS total_listings,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(),
        2
    ) AS listing_percentage
FROM price_categories
GROUP BY price_range
ORDER BY
    CASE price_range
        WHEN 'Budget (<$100)' THEN 1
        WHEN '$100-$199' THEN 2
        WHEN '$200-$299' THEN 3
        WHEN '$300-$499' THEN 4
        WHEN '$500-$999' THEN 5
        ELSE 6
    END;
/*
1. 45.55% of listings are priced below $200 per night.
2. The largest segment is $100–$199, with 9,780 listings (25.61%).
3. 17.50% fall in the $200–$299 range.
4. 18.56% are priced at $500 or above.
5. 2,495 listings (6.53%) are in the premium $1,000+ category.

Business insight: The market has a strong concentration of lower-priced listings, 
 but there's also a meaningful premium segment. Hosts can compare their pricing 
 against similar properties rather than relying on the overall average.
*/

-- 3. Price comparison by room type

WITH room_prices AS
(
    SELECT
        room_type,
        price,
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY price)
        OVER (PARTITION BY room_type) AS median_price
    FROM dbo.listings_cleaned
    WHERE price IS NOT NULL
)
SELECT
    room_type,
    COUNT(*) AS listings_with_price,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(MAX(median_price), 2) AS median_price
FROM room_prices
GROUP BY room_type
ORDER BY avg_price DESC;
/*
Entire homes and hotel rooms command significantly higher prices than private
 and shared rooms. Hotel room pricing is based on a smaller sample of 400 
 listings with prices, so interpret it cautiously.
*/

-- 4. Price analysis by guest capacity

WITH capacity_prices AS
(
    SELECT
        accommodates,
        price,
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY price)
        OVER (PARTITION BY accommodates) AS median_price
    FROM dbo.listings_cleaned
    WHERE price IS NOT NULL
)
SELECT
    accommodates AS guest_capacity,
    COUNT(*) AS listings_with_price,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(MAX(median_price), 2) AS median_price
FROM capacity_prices
GROUP BY accommodates
ORDER BY guest_capacity;
/*
1. Listings accommodating 1–2 guests have the lowest average prices ($97.38–$169.98).
2. Average prices generally increase as guest capacity increases.
3. Listings accommodating 16 guests have the highest average price: $1,885.10.
4. The 10, 12 and 14–16 guest categories show particularly high average prices.
5. Median prices are lower than average prices across all capacity groups, suggesting
 that expensive properties influence the averages.

Business insight: Larger-capacity properties generally command higher nightly prices.
 Hosts managing group accommodation can use guest capacity as one factor when 
 benchmarking their prices.
*/

-- 5. Pricing analysis by neighbourhood

WITH neighbourhood_prices AS
(
    SELECT
        neighbourhood_cleansed,
        price,
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY price)
        OVER (
            PARTITION BY neighbourhood_cleansed
        ) AS median_price
    FROM dbo.listings_cleaned
    WHERE price IS NOT NULL
)
SELECT
    neighbourhood_cleansed AS neighbourhood,
    COUNT(*) AS listings_with_price,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(MAX(median_price), 2) AS median_price
FROM neighbourhood_prices
GROUP BY neighbourhood_cleansed
HAVING COUNT(*) >= 50
ORDER BY avg_price DESC;
/*
1. Bel-Air has the highest average and median prices.
2. Beverly Crest and Malibu also show strong premium pricing.
3. Beverly Hills has a high average ($877.30), but its median is much 
 lower ($353.40), suggesting expensive listings influence the average.
4. Exposition Park has the lowest average price among the neighbourhoods
 in your results: $69.18.

Business insight: Premium neighbourhoods provide opportunities for higher
 nightly pricing, but hosts should compare median prices and listing counts 
 as well as averages. A high average alone does not mean every property can 
 command that price.
*/


-- 6. Pricing vs availability analysis

SELECT
    CASE
        WHEN price < 100 THEN 'Budget (<$100)'
        WHEN price < 200 THEN '$100-$199'
        WHEN price < 500 THEN '$200-$499'
        WHEN price < 1000 THEN '$500-$999'
        ELSE 'Premium ($1000+)'
    END AS price_category,

    COUNT(*) AS total_listings,

    ROUND(AVG(price), 2) AS avg_price,

    ROUND(AVG(CAST(availability_365 AS FLOAT)), 2)
        AS avg_available_days,

    ROUND(
        AVG(CAST(availability_365 AS FLOAT)) / 365.0 * 100,
        2
    ) AS availability_percentage

FROM dbo.listings_cleaned
WHERE price IS NOT NULL
GROUP BY
    CASE
        WHEN price < 100 THEN 'Budget (<$100)'
        WHEN price < 200 THEN '$100-$199'
        WHEN price < 500 THEN '$200-$499'
        WHEN price < 1000 THEN '$500-$999'
        ELSE 'Premium ($1000+)'
    END
ORDER BY
    CASE
        WHEN MIN(price) < 100 THEN 1
        WHEN MIN(price) < 200 THEN 2
        WHEN MIN(price) < 500 THEN 3
        WHEN MIN(price) < 1000 THEN 4
        ELSE 5
    END;
/*
Business insights:
1. Availability generally decreases as prices increase up to the $500–$999 segment.
2. Premium listings have the highest availability at 72.89%.
3. Budget listings also have relatively high availability.
4. Premium listings may have different booking patterns, but calendar availability 
 alone cannot establish demand or occupancy.
*/


-- 7. Price category vs guest ratings

SELECT
    CASE
        WHEN price < 100 THEN 'Budget (<$100)'
        WHEN price < 200 THEN '$100-$199'
        WHEN price < 500 THEN '$200-$499'
        WHEN price < 1000 THEN '$500-$999'
        ELSE 'Premium ($1000+)'
    END AS price_category,

    COUNT(*) AS total_listings,

    COUNT(review_scores_rating) AS rated_listings,

    ROUND(AVG(price), 2) AS avg_price,

    ROUND(AVG(review_scores_rating), 2) AS avg_rating,

    ROUND(AVG(number_of_reviews), 2) AS avg_reviews

FROM dbo.listings_cleaned
WHERE price IS NOT NULL
GROUP BY
    CASE
        WHEN price < 100 THEN 'Budget (<$100)'
        WHEN price < 200 THEN '$100-$199'
        WHEN price < 500 THEN '$200-$499'
        WHEN price < 1000 THEN '$500-$999'
        ELSE 'Premium ($1000+)'
    END
ORDER BY MIN(price);
/*
Business insights:
1. Average ratings increase from 4.69 to 4.85 across the price categories.
2. The $200–$499 category has the highest average review count (55).
3. Premium listings have the highest average rating, but the lowest average 
 review count (21).
4. Higher prices are associated with slightly higher ratings in this dataset, 
 but this does not prove that higher prices cause better ratings.
*/


-- 8. Pricing analysis by bedroom count

WITH bedroom_prices AS
(
    SELECT
        bedrooms,
        price,
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY price)
        OVER (PARTITION BY bedrooms) AS median_price
    FROM dbo.listings_cleaned
    WHERE price IS NOT NULL
      AND bedrooms IS NOT NULL
)
SELECT
    bedrooms,
    COUNT(*) AS listings_with_price,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(MAX(median_price), 2) AS median_price
FROM bedroom_prices
GROUP BY bedrooms
ORDER BY bedrooms;
/*
1-bedroom listings: average price $206.42
2-bedroom listings: $360.81
3-bedroom listings: $561.47
4-bedroom listings: $864.75
5-bedroom listings: $1,441.95
8-bedroom listings: $3,668.06
Business insight: Larger properties generally command higher nightly prices. 
 However, bedroom categories with very few listings (especially 8 or more) have
 small samples, so their averages should be interpreted cautiously.
*/


-- 9. Pricing comparison by Superhost status

WITH superhost_prices AS
(
    SELECT
        host_is_superhost,
        price,
        review_scores_rating,
        number_of_reviews,
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY price)
        OVER (PARTITION BY host_is_superhost) AS median_price
    FROM dbo.listings_cleaned
    WHERE price IS NOT NULL
)
SELECT
    host_is_superhost,
    COUNT(*) AS listings_with_price,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(MAX(median_price), 2) AS median_price,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(AVG(number_of_reviews), 2) AS avg_reviews
FROM superhost_prices
GROUP BY host_is_superhost
ORDER BY host_is_superhost DESC;
/*
1. Superhosts charge approximately 11.3% more on average.
2. Their median listing price is also higher.
3. Superhost listings have a higher average rating (4.88 vs 4.69).
4. Superhost listings receive approximately 3 times as many reviews on average.
5. This suggests Superhost status is associated with stronger listing performance,
 but it does not prove that Superhost status causes higher prices or ratings.

There are also 146 listings with NULL Superhost status. We'll keep them separate 
 rather than treating them as regular hosts.
*/


-- 10. Price vs Guest Rating

WITH price_rating AS
(
    SELECT
        CASE
            WHEN price < 100 THEN 'Budget (<$100)'
            WHEN price < 200 THEN '$100-$199'
            WHEN price < 500 THEN '$200-$499'
            WHEN price < 1000 THEN '$500-$999'
            ELSE 'Premium ($1000+)'
        END AS price_category,
        price,
        review_scores_rating,
        number_of_reviews
    FROM dbo.listings_cleaned
    WHERE price IS NOT NULL
)
SELECT
    price_category,
    COUNT(*) AS total_listings,
    COUNT(review_scores_rating) AS rated_listings,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(AVG(number_of_reviews), 2) AS avg_reviews
FROM price_rating
GROUP BY price_category
ORDER BY
    CASE price_category
        WHEN 'Budget (<$100)' THEN 1
        WHEN '$100-$199' THEN 2
        WHEN '$200-$499' THEN 3
        WHEN '$500-$999' THEN 4
        ELSE 5
    END;
/*
Business insights:
1. Average ratings increase from 4.69 to 4.85 across the price categories.
2. The $200–$499 category has the highest average review count (55).
3. Premium listings have the highest average rating, but the lowest average 
 review count (21).
4. Higher prices are associated with slightly higher ratings in this dataset, 
 but this does not prove that higher prices cause better ratings.
*/


-- 11. Neighbourhood Listing Performance

SELECT
    neighbourhood_cleansed AS neighbourhood,
    COUNT(*) AS total_listings,
    COUNT(price) AS listings_with_price,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(AVG(number_of_reviews), 2) AS avg_reviews
FROM dbo.listings_cleaned
GROUP BY neighbourhood_cleansed
HAVING COUNT(*) >= 50
ORDER BY total_listings DESC;
/*
Key findings
1. Highest listing concentration: Long Beach (1,845), Hollywood (1,595) and 
 Venice (1,535).
2. Premium pricing: Bel-Air ($3,093.99), Beverly Crest ($1,878.90) and 
 Malibu ($1,829.84) have the highest average prices.
3. Strong guest ratings: Unincorporated Santa Monica Mountains (4.93), Mount 
 Washington (4.92) and Atwater Village (4.92).
4. Potential concern: Exposition Park has 906 listings but an average rating of 
 4.41 and only 3 average reviews. Investigate before drawing conclusions.
5. Promising combination: Culver City has 687 listings, a $361.99 average price, 
 a 4.83 rating and 74 average reviews.
*/


-- 12. Neighbourhood Guest Engagement

SELECT
    neighbourhood_cleansed AS neighbourhood,
    COUNT(*) AS total_listings,
    ROUND(AVG(number_of_reviews), 2) AS avg_reviews,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    SUM(number_of_reviews) AS total_reviews
FROM dbo.listings_cleaned
GROUP BY neighbourhood_cleansed
HAVING COUNT(*) >= 50
ORDER BY avg_reviews DESC;
/*
1. Del Aire: Highest average reviews (179) across 78 listings, with a 4.89 rating.
2. Topanga: 361 listings, 105 average reviews and a 4.89 rating — a stronger sample 
 for further investigation.
3. Culver City: 687 listings and 51,415 total reviews, showing substantial review activity.
4. Long Beach: Highest total reviews (122,444), supported by 1,845 listings.
5. Exposition Park: 906 listings but only 3 average reviews and a 4.41 rating — worth 
 investigating.
*/


-- 13. Minimum Nights vs Listing Performance

SELECT
    CASE
        WHEN minimum_nights = 1 THEN '1 Night'
        WHEN minimum_nights BETWEEN 2 AND 3 THEN '2-3 Nights'
        WHEN minimum_nights BETWEEN 4 AND 7 THEN '4-7 Nights'
        WHEN minimum_nights BETWEEN 8 AND 14 THEN '8-14 Nights'
        WHEN minimum_nights BETWEEN 15 AND 30 THEN '15-30 Nights'
        ELSE 'Above 30 Nights'
    END AS minimum_stay_category,
    COUNT(*) AS total_listings,
    COUNT(price) AS listings_with_price,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(AVG(number_of_reviews), 2) AS avg_reviews
FROM dbo.listings_cleaned
WHERE minimum_nights IS NOT NULL
GROUP BY
    CASE
        WHEN minimum_nights = 1 THEN '1 Night'
        WHEN minimum_nights BETWEEN 2 AND 3 THEN '2-3 Nights'
        WHEN minimum_nights BETWEEN 4 AND 7 THEN '4-7 Nights'
        WHEN minimum_nights BETWEEN 8 AND 14 THEN '8-14 Nights'
        WHEN minimum_nights BETWEEN 15 AND 30 THEN '15-30 Nights'
        ELSE 'Above 30 Nights'
    END
ORDER BY total_listings DESC;
/*
Key findings
1. 15–30 nights: Largest segment with 16,302 listings, but average reviews are relatively low at 18.
2. 1-night stays: 11,513 listings and the highest average reviews (72).
3. 2–3 nights: Highest average rating (4.83) among the major segments, with an average price of $564.52.
4. 4–7 nights: Highest average price ($571.29), but only 1,594 listings.
5. Above 30 nights: 4,857 listings, with an average price of $224.44.
*/


-- 14. Monthly Availability Trend

SELECT
    YEAR(date) AS calendar_year,
    MONTH(date) AS calendar_month,
    COUNT(*) AS total_calendar_days,
    SUM(CASE WHEN available = 1 THEN 1 ELSE 0 END) AS available_days,
    SUM(CASE WHEN available = 0 THEN 1 ELSE 0 END) AS unavailable_days,
    ROUND(
        100.0 * SUM(CASE WHEN available = 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0), 2
    ) AS availability_percentage
FROM dbo.calendar_cleaned
GROUP BY
    YEAR(date),
    MONTH(date)
ORDER BY
    calendar_year,
    calendar_month;
/*
1. Availability June 2026 mein 41.82% thi, lekin yeh partial month hai.
2. Availability November 2026 mein approximately 70.68% tak pahunchi — highest in 
 the displayed results.
3. January 2027 mein availability 64.74% thi.
4. June 2027 mein availability 49.69% tak gir gayi — this is also a partial month.
5. February–June 2027 mein availability generally declined.
 
Business takeaway: Hosts should monitor seasonal changes in calendar availability and
 review their pricing and availability strategies accordingly.
*/


-- 15. Neighbourhood Opportunity Analysis

SELECT
    neighbourhood_cleansed AS neighbourhood,
    COUNT(*) AS total_listings,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(AVG(number_of_reviews), 0) AS avg_reviews
FROM dbo.listings_cleaned
WHERE price IS NOT NULL
GROUP BY neighbourhood_cleansed
HAVING COUNT(*) >= 100
ORDER BY avg_reviews DESC, avg_rating DESC;
/*
1. Topanga: 320 listings, $529.57 average price, 4.89 rating and 116 average reviews. 
 Strong guest engagement.
2. Silver Lake: 378 listings, $312.17 average price and 4.90 rating. A promising combination 
 of price and guest ratings.
3. Burbank: 546 listings, $355.48 average price and 4.84 rating.
4. Long Beach: 1,644 listings, $293.78 average price and 4.81 rating. Significant listing 
 presence.
5. Venice: 1,259 listings, $506.15 average price and 4.84 rating.
6. Exposition Park: 863 listings but only 3 average reviews and a 4.38 rating. Worth 
 investigating further.

Business takeaway: Silver Lake, Topanga and Burbank show interesting combinations of guest 
 feedback and pricing. Long Beach and Venice have substantial listing supply. These are potential
 areas to investigate, not confirmed investment opportunities.
*/


-- 16. Final Listings Data Validation

SELECT
    COUNT(*) AS total_listings,
    COUNT(DISTINCT id) AS unique_listings,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END) AS missing_prices,
    SUM(CASE WHEN review_scores_rating IS NULL THEN 1 ELSE 0 END) AS missing_ratings,
    SUM(CASE WHEN neighbourhood_cleansed IS NULL THEN 1 ELSE 0 END) AS missing_neighbourhoods
FROM dbo.listings_cleaned;
/*
1. All listing IDs are unique — no duplicate listing records.
2. 12.72% of listings have missing prices.
3. 25.73% have missing guest ratings.
4. Neighbourhood information is complete.
5. Missing values are retained rather than artificially filled.
*/
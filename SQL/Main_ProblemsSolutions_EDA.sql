USE Airbnb

-- 1. Neighbourhood performance comparison

WITH NeighbourhoodPerformance AS (
    SELECT
        neighbourhood_cleansed AS neighbourhood,
        COUNT(*) AS total_listings,
        AVG(price) AS avg_price,
        AVG(review_scores_rating) AS avg_rating,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price)
            OVER (PARTITION BY neighbourhood_cleansed) AS median_price
    FROM dbo.listings_cleaned
    WHERE price IS NOT NULL
      AND review_scores_rating IS NOT NULL
    GROUP BY
        neighbourhood_cleansed,
        price,
        review_scores_rating
)
SELECT
    neighbourhood,
    COUNT(*) AS total_listings,
    ROUND(AVG(avg_price), 2) AS avg_price,
    ROUND(AVG(median_price), 2) AS median_price,
    ROUND(AVG(avg_rating), 2) AS avg_rating
FROM NeighbourhoodPerformance
GROUP BY neighbourhood
HAVING COUNT(*) >= 30
ORDER BY avg_rating DESC, avg_price;
/*
Key findings
- Atwater Village: 4.93 average rating, with an average price of $281.44.
- Silver Lake: 313 listings, $287.17 average price and 4.90 rating — a strong combination of scale and guest satisfaction.
- Topanga: 276 listings, $500.19 average price and 4.89 rating.
- Venice: 930 listings, $465.85 average price and 4.84 rating.
- Exposition Park: $75.93 average price and 4.33 rating — noticeably lower than most neighbourhoods.
- Bel-Air: $1,942.65 average price, but its median is $1,142, showing a premium pricing market.

Business insight: Silver Lake and Venice are interesting neighbourhoods to investigate because they combine substantial listing supply with strong guest ratings. Exposition Park may need further investigation into its lower pricing and ratings.
*/


-- 2. Price segment vs guest ratings

SELECT
    CASE
        WHEN price < 100 THEN 'Under $100'
        WHEN price < 200 THEN '$100-$199'
        WHEN price < 300 THEN '$200-$299'
        WHEN price < 500 THEN '$300-$499'
        WHEN price < 1000 THEN '$500-$999'
        ELSE '$1000+'
    END AS price_category,
    COUNT(*) AS total_listings,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(AVG(price), 2) AS avg_price
FROM dbo.listings_cleaned
WHERE price IS NOT NULL
  AND review_scores_rating IS NOT NULL
GROUP BY
    CASE
        WHEN price < 100 THEN 'Under $100'
        WHEN price < 200 THEN '$100-$199'
        WHEN price < 300 THEN '$200-$299'
        WHEN price < 500 THEN '$300-$499'
        WHEN price < 1000 THEN '$500-$999'
        ELSE '$1000+'
    END
ORDER BY MIN(price);
/*
Key findings — Price vs guest ratings
- Under $100 listings have the lowest average rating: 4.69.
- Ratings gradually increase as price increases.
- Listings priced at $500–999 average 4.83.
- Listings priced above $1,000 average 4.85.
- The highest price segment has an average price of $1,824.98.
Business insight: Higher-priced listings tend to have slightly higher guest ratings in this dataset. However, the difference is relatively small, and this does not establish that higher prices cause better guest experiences.
*/


-- 3. Amenities vs average listing price

WITH AmenityAnalysis AS (
    SELECT
        LTRIM(RTRIM(a.value)) AS amenity,
        l.price
    FROM dbo.listings_cleaned l
    CROSS APPLY OPENJSON(l.amenities) a
    WHERE l.price IS NOT NULL
      AND l.amenities IS NOT NULL
)
SELECT
    amenity,
    COUNT(*) AS total_listings,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(
        AVG(price) - (SELECT AVG(price)
                      FROM dbo.listings_cleaned
                      WHERE price IS NOT NULL), 2
    ) AS price_difference_from_overall
FROM AmenityAnalysis
GROUP BY amenity
HAVING COUNT(*) >= 100
ORDER BY avg_price DESC;
/*
Business insights:
- Premium amenities such as private pools, saunas and hot tubs are associated with higher average listing prices.
- Movie theaters and ocean views also appear in relatively expensive listings.
- Common amenities such as Wi-Fi and smoke alarms have average prices close to the overall average.
- Some amenities have very small sample sizes, so their average prices should be interpreted cautiously.
Important: These are associations, not proof that adding an amenity will increase a property's price. Location, property size and property type may also explain the differences.
*/


-- 4. Review volume vs guest ratings

SELECT
    CASE
        WHEN number_of_reviews < 10 THEN 'Under 10 Reviews'
        WHEN number_of_reviews < 50 THEN '10-49 Reviews'
        WHEN number_of_reviews < 100 THEN '50-99 Reviews'
        WHEN number_of_reviews < 200 THEN '100-199 Reviews'
        ELSE '200+ Reviews'
    END AS review_category,
    COUNT(*) AS total_listings,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(AVG(CAST(number_of_reviews AS FLOAT)), 2)
        AS avg_reviews
FROM dbo.listings_cleaned
WHERE review_scores_rating IS NOT NULL
GROUP BY
    CASE
        WHEN number_of_reviews < 10 THEN 'Under 10 Reviews'
        WHEN number_of_reviews < 50 THEN '10-49 Reviews'
        WHEN number_of_reviews < 100 THEN '50-99 Reviews'
        WHEN number_of_reviews < 200 THEN '100-199 Reviews'
        ELSE '200+ Reviews'
    END
ORDER BY MIN(number_of_reviews);
/*
Business insights:
- Listings with 200+ reviews have the highest average rating of 4.87.
- Listings with fewer than 10 reviews average 4.71.
- Average ratings generally increase with review volume.
- This suggests a positive association between review activity and guest ratings, but doesn't prove that more reviews cause better ratings.
*/
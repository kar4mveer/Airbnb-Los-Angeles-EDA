-- 1. Verified vs unverified host performance

SELECT
    host_identity_verified,
    COUNT(*) AS total_listings,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(AVG(CAST(number_of_reviews AS FLOAT)), 2) AS avg_reviews
FROM dbo.listings_cleaned
GROUP BY host_identity_verified
ORDER BY total_listings DESC;
/*Key findings
1. 42,839 listings (97.9%) have identity-verified hosts.
2. Verified-host listings have an average rating of 4.79, compared with 4.68 for unverified hosts.
2. Verified-host listings also have a higher average review count: 42.63 vs 30.15.
4. 203 listings have missing verification status.
*/


-- 2. Host portfolio concentration

WITH HostPortfolio AS (
    SELECT
        host_id,
        MAX(calculated_host_listings_count) AS host_listing_count
    FROM dbo.listings_cleaned
    WHERE host_id IS NOT NULL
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
    SUM(host_listing_count) AS total_listings
FROM HostPortfolio
GROUP BY
    CASE
        WHEN host_listing_count = 1 THEN '1 Listing'
        WHEN host_listing_count BETWEEN 2 AND 5 THEN '2-5 Listings'
        WHEN host_listing_count BETWEEN 6 AND 10 THEN '6-10 Listings'
        ELSE '11+ Listings'
    END
ORDER BY total_listings DESC;
/*
Business insights:
1. 15,287 hosts manage just one listing.
2. Only 433 hosts manage 11,280 listings — around 25.8% of total listings.
3. A relatively small group of multi-listing hosts controls a significant share of 
 the listing supply.
*/
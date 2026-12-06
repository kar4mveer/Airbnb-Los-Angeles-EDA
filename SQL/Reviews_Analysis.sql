-- 1. Yearly review volume trend

SELECT
    YEAR(date) AS review_year,
    COUNT(*) AS total_reviews
FROM dbo.reviews_cleaned
GROUP BY YEAR(date)
ORDER BY review_year;
/*
Key findings
1. Review volume increased significantly over the years.
2. 2025 recorded the highest number of reviews: 329,633.
3. Review volume grew from 19 in 2009 to over 329K in 2025.
4. 2020 saw a decline compared with 2019, followed by a recovery from 2021 onwards.

**Note - 2026 has only partial-year data (through June 22)
*/


-- 2. Listing rating distribution

SELECT
    CASE
        WHEN review_scores_rating >= 4.8 THEN 'Excellent (4.8–5.0)'
        WHEN review_scores_rating >= 4.5 THEN 'Very Good (4.5–4.79)'
        WHEN review_scores_rating >= 4.0 THEN 'Good (4.0–4.49)'
        WHEN review_scores_rating < 4.0 THEN 'Below 4.0'
    END AS rating_category,
    COUNT(*) AS total_listings,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating
FROM dbo.listings_cleaned
WHERE review_scores_rating IS NOT NULL
GROUP BY
    CASE
        WHEN review_scores_rating >= 4.8 THEN 'Excellent (4.8–5.0)'
        WHEN review_scores_rating >= 4.5 THEN 'Very Good (4.5–4.79)'
        WHEN review_scores_rating >= 4.0 THEN 'Good (4.0–4.49)'
        WHEN review_scores_rating < 4.0 THEN 'Below 4.0'
    END
ORDER BY avg_rating DESC;
/*
1. 71.8% of rated listings fall in the Excellent category.
2. Only 828 listings have ratings below 4.0.
3. Overall, most rated listings have strong guest ratings.

**Note - 11,257 listings have no rating and are excluded from this analysis.
*/



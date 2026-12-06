USE Airbnb;

-- 1. Monthly availability trend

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
GROUP BY YEAR(date), MONTH(date)
ORDER BY calendar_year, calendar_month;
/*
Insights
1. Availability is highest in November 2026 (70.68%).
2. Availability gradually declines from January 2027 (64.74%) to May 2027 (53.27%).
3. June 2026 has only 41.82% availability, but it is a partial month in this dataset.
4. June 2027 is also partial, so avoid comparing it directly with full months.
Business takeaway: Calendar availability is relatively high during late summer and autumn 2026, 
 then declines through spring 2027. This shows a change in calendar availability, not confirmed 
 occupancy or booking demand.
*/


-- 2. Availability by neighbourhood

SELECT
    l.neighbourhood_cleansed AS neighbourhood,
    COUNT(c.listing_id) AS total_calendar_days,
    SUM(CASE WHEN c.available = 1 THEN 1 ELSE 0 END) AS available_days,
    ROUND(
        100.0 * SUM(CASE WHEN c.available = 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(c.listing_id), 0), 2
    ) AS availability_percentage
FROM dbo.calendar_cleaned c
JOIN dbo.listings_cleaned l
    ON c.listing_id = l.id
GROUP BY l.neighbourhood_cleansed
ORDER BY availability_percentage DESC;
/*
Key insights:
1. Cudahy has the highest availability at 99.73%, but only 365 calendar records, so the sample 
 is very small.
2. Exposition Park has 77.26% availability across 906 listings.
3. Bel-Air has 76.25% availability, despite its premium pricing.
4. Long Beach has approximately 59.73% availability across 1,845 listings.
5. Venice has 53.86% availability across 1,535 listings.
6. Veterans Administration has only 40.66% availability.

Business takeaway: Availability varies considerably across neighbourhoods. Exposition Park and 
 Bel-Air have relatively high calendar availability, while Venice and Long Beach have lower 
 availability despite their substantial listing counts.
*/


-- 3. Listing-level availability distribution

SELECT
    CASE
        WHEN availability_365 < 90 THEN 'Low Availability'
        WHEN availability_365 < 180 THEN 'Medium Availability'
        WHEN availability_365 < 270 THEN 'High Availability'
        ELSE 'Very High Availability'
    END AS availability_category,
    COUNT(*) AS total_listings,
    ROUND(AVG(CAST(availability_365 AS FLOAT)), 2)
        AS avg_available_days
FROM dbo.listings_cleaned
GROUP BY
    CASE
        WHEN availability_365 < 90 THEN 'Low Availability'
        WHEN availability_365 < 180 THEN 'Medium Availability'
        WHEN availability_365 < 270 THEN 'High Availability'
        ELSE 'Very High Availability'
    END
ORDER BY avg_available_days;
/*
Key findings:
1. Around 46.7% of listings fall under Very High Availability.
2. 9,904 listings have fewer than 90 available days.
3. The largest group has an average of 337 available days.
Important: Low availability may indicate booked dates or dates blocked by hosts. We cannot
 treat it as confirmed occupancy.
*/
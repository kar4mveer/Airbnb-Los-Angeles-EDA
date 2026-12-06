CREATE DATABASE Airbnb


USE Airbnb


SELECT COUNT(*) AS total_rows
FROM dbo.listings_cleaned


SELECT COLUMN_NAME, DATA_TYPE, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'listings_cleaned'
ORDER BY ORDINAL_POSITION


SELECT DISTINCT high_bed_count, zero_bedroom
FROM dbo.listings_cleaned

ALTER TABLE dbo.listings_cleaned
ALTER COLUMN high_bed_count bit NULL

ALTER TABLE dbo.listings_cleaned
ALTER COLUMN zero_bedroom bit NULL


SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'listings_cleaned'
AND COLUMN_NAME IN ('high_bed_count', 'zero_bedroom')


SELECT COUNT(*) AS total_rows
FROM dbo.calendar_cleaned


SELECT MIN([date]) AS first_date,MAX([date]) AS last_date, COUNT(DISTINCT listing_id) AS unique_listings,
    SUM(CASE WHEN available = 1 THEN 1 ELSE 0 END) AS available_days,
    SUM(CASE WHEN available = 0 THEN 1 ELSE 0 END) AS unavailable_days
FROM dbo.calendar_cleaned


SELECT COUNT(*) AS total_rows
FROM dbo.reviews_cleaned


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS unique_review_ids,
    COUNT(*) - COUNT(DISTINCT id) AS duplicate_review_ids,
    COUNT(DISTINCT listing_id) AS unique_listings
FROM dbo.reviews_cleaned


SELECT 'Listings' AS table_name, COUNT(*) AS total_rows
FROM dbo.listings_cleaned

UNION ALL

SELECT 'Calendar', COUNT(*)
FROM dbo.calendar_cleaned

UNION ALL

SELECT 'Reviews', COUNT(*)
FROM dbo.reviews_cleaned


SELECT
    COUNT(DISTINCT c.listing_id) AS calendar_listing_ids,
    COUNT(DISTINCT l.id) AS matched_listing_ids,
    COUNT(DISTINCT CASE
        WHEN l.id IS NULL THEN c.listing_id
    END) AS unmatched_listing_ids
FROM dbo.calendar_cleaned c
LEFT JOIN dbo.listings_cleaned l
    ON c.listing_id = l.id;


    SELECT
    COUNT(DISTINCT r.listing_id) AS review_listing_ids,
    COUNT(DISTINCT CASE
        WHEN l.id IS NOT NULL THEN r.listing_id
    END) AS matched_listing_ids,
    COUNT(DISTINCT CASE
        WHEN l.id IS NULL THEN r.listing_id
    END) AS unmatched_listing_ids
FROM dbo.reviews_cleaned r
LEFT JOIN dbo.listings_cleaned l
    ON r.listing_id = l.id


    SELECT COUNT(*) AS total_rows
FROM dbo.neighbourhoods_cleaned
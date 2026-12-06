import pandas as pd
import os

# File paths
raw_path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Raw\calendar.csv"
output_path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Processed\calendar_cleaned.csv"
listings_path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Processed\listings_cleaned.csv"

# Load valid listing IDs
listings = pd.read_csv(listings_path, usecols=["id"])
listing_ids = set(listings["id"])

print("Valid listing IDs loaded:", len(listing_ids))

# Process calendar in chunks
chunk_size = 500000
total_rows = 0
unmatched_rows = 0
missing_values = 0
invalid_dates = 0
invalid_availability = 0

first_date = None
last_date = None

if os.path.exists(output_path):
    os.remove(output_path)

for chunk in pd.read_csv(raw_path, chunksize=chunk_size):

    # Convert data types
    chunk["date"] = pd.to_datetime(chunk["date"], errors="coerce")

    chunk["available"] = (
        chunk["available"].str.lower().map({"t": 1, "f": 0})
    )

    chunk["minimum_nights"] = pd.to_numeric(
        chunk["minimum_nights"], errors="coerce"
    )

    chunk["maximum_nights"] = pd.to_numeric(
        chunk["maximum_nights"], errors="coerce"
    )

    # Track data quality issues
    missing_values += chunk.isnull().sum().sum()

    invalid_dates += chunk["date"].isna().sum()
    invalid_availability += chunk["available"].isna().sum()

    unmatched_rows += (~chunk["listing_id"].isin(listing_ids)).sum()

    # Track date range
    chunk_min = chunk["date"].min()
    chunk_max = chunk["date"].max()

    if pd.notna(chunk_min):
        first_date = min(first_date, chunk_min) if first_date else chunk_min

    if pd.notna(chunk_max):
        last_date = max(last_date, chunk_max) if last_date else chunk_max

    # Save cleaned chunk
    chunk.to_csv(
        output_path,
        mode="a",
        index=False,
        header=(total_rows == 0)
    )

    total_rows += len(chunk)

    print("Processed rows:", total_rows)

# Final report
print("\nCALENDAR CLEANING COMPLETED")
print("Total rows:", total_rows)
print("Unmatched listing rows:", unmatched_rows)
print("Missing values:", missing_values)
print("Invalid dates:", invalid_dates)
print("Invalid availability values:", invalid_availability)
print("First date:", first_date)
print("Last date:", last_date)
print("Saved file:", output_path)

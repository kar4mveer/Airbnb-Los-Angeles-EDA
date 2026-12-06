import pandas as pd
import os

# File paths
input_path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Raw\reviews.csv"
output_path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Processed\reviews_cleaned.csv"

# Load cleaned Listings IDs for relationship validation
listings_path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Processed\listings_cleaned.csv"

listings = pd.read_csv(listings_path, usecols=["id"])
valid_listing_ids = set(listings["id"].dropna())

print("Valid listing IDs loaded:", len(valid_listing_ids))

# Cleaning configuration
chunksize = 200000
first_chunk = True

total_rows = 0
missing_names = 0
missing_comments = 0
invalid_dates = 0
unmatched_rows = 0

first_date = None
last_date = None

# Remove old output if it exists
if os.path.exists(output_path):
    os.remove(output_path)

# Process reviews in chunks
for chunk in pd.read_csv(input_path, chunksize=chunksize):

    total_rows += len(chunk)

    # Convert date column
    chunk["date"] = pd.to_datetime(
        chunk["date"], errors="coerce"
    )

    invalid_dates += chunk["date"].isna().sum()

    # Track date range
    chunk_dates = chunk["date"].dropna()

    if not chunk_dates.empty:
        chunk_min = chunk_dates.min()
        chunk_max = chunk_dates.max()

        if first_date is None or chunk_min < first_date:
            first_date = chunk_min

        if last_date is None or chunk_max > last_date:
            last_date = chunk_max

    # Count missing values
    missing_names += chunk["reviewer_name"].isna().sum()
    missing_comments += chunk["comments"].isna().sum()

    # Validate listing IDs
    unmatched_rows += (
        ~chunk["listing_id"].isin(valid_listing_ids)
    ).sum()

    # Save cleaned chunk
    chunk.to_csv(
        output_path,
        mode="a",
        index=False,
        header=first_chunk
    )

    first_chunk = False

    print("Processed rows:", total_rows)

# Final report
print("\nREVIEWS CLEANING COMPLETED")
print("Total rows:", total_rows)
print("Missing reviewer names:", missing_names)
print("Missing comments:", missing_comments)
print("Invalid dates:", invalid_dates)
print("Unmatched listing rows:", unmatched_rows)
print("First review date:", first_date)
print("Last review date:", last_date)
print("Saved file:", output_path)

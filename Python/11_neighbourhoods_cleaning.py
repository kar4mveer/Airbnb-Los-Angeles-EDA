import pandas as pd
import os

# File paths
input_path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Raw\neighbourhoods.csv"
output_path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Processed\neighbourhoods_cleaned.csv"

listings_path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Processed\listings_cleaned.csv"

# Load datasets
df = pd.read_csv(input_path)
listings = pd.read_csv(listings_path, usecols=["neighbourhood_cleansed"])

print("INITIAL DATASET PROFILE")
print("Rows:", len(df))
print("Columns:", len(df.columns))
print("\nMissing values:")
print(df.isnull().sum())

# Check duplicate rows
print("\nExact duplicate rows:", df.duplicated().sum())

# Check duplicate neighbourhood names
print(
    "Duplicate neighbourhood names:",
    df["neighbourhood"].duplicated().sum()
)

# Check blank values
for col in df.columns:
    df[col] = df[col].astype("string").str.strip()
    df[col] = df[col].replace("", pd.NA)

# Check missing values after trimming
print("\nMissing values after trimming:")
print(df.isnull().sum())

# Validate against listings
listing_neighbourhoods = set(
    listings["neighbourhood_cleansed"].dropna().str.strip()
)

reference_neighbourhoods = set(
    df["neighbourhood"].dropna()
)

unmatched_neighbourhoods = (
    listing_neighbourhoods - reference_neighbourhoods
)

neighbourhoods_without_listings = (
    reference_neighbourhoods - listing_neighbourhoods
)

print("\nRELATIONSHIP VALIDATION")
print("Unique listing neighbourhoods:", len(listing_neighbourhoods))
print("Reference neighbourhoods:", len(reference_neighbourhoods))
print("Unmatched listing neighbourhoods:", len(unmatched_neighbourhoods))
print("Reference neighbourhoods without listings:", len(neighbourhoods_without_listings))

if unmatched_neighbourhoods:
    print("\nUnmatched names:", unmatched_neighbourhoods)

# Save cleaned dataset
df.to_csv(output_path, index=False)

print("\nNEIGHBOURHOODS CLEANING COMPLETED")
print("Final shape:", df.shape)
print("Saved file:", output_path)

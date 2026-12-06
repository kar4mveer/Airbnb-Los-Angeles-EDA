import pandas as pd
import os

# File paths
raw_path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Raw\listings.csv"
output_path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Processed\listings_cleaned.csv"

# Load raw dataset
df = pd.read_csv(
    raw_path,
    dtype={"host_profile_id": "string"}
)

print("Original Shape:", df.shape)

# Check missing values percentage
missing = pd.DataFrame({
    "Missing_Count": df.isnull().sum(),
    "Missing_Percentage": (df.isnull().mean() * 100).round(2)
})

print("\nMissing Value Analysis:")
print(missing[missing["Missing_Count"] > 0].sort_values(
    "Missing_Percentage", ascending=False
))

# Check duplicate IDs
print("\nDuplicate Listing IDs:", df["id"].duplicated().sum())

# Check price format
print("\nSample Prices:")
print(df["price"].head(10))

# Identify completely empty columns

empty_columns = df.columns[df.isnull().all()].tolist()

print("\nCompletely Empty Columns:", len(empty_columns))
print(empty_columns)

# Remove completely empty columns

empty_columns = df.columns[df.isnull().all()].tolist()

df = df.drop(columns=empty_columns)

print("Removed Columns:", len(empty_columns))
print("Removed Column Names:", empty_columns)

print("Updated Dataset Shape:", df.shape)

# Clean price column

df["price"] = (
    df["price"]
    .str.replace("$", "", regex=False)
    .str.replace(",", "", regex=False)
)

df["price"] = pd.to_numeric(df["price"], errors="coerce")

print("\nPrice Data Type:", df["price"].dtype)
print("Missing Prices:", df["price"].isnull().sum())
print("Price Sample:")
print(df["price"].head(10))

# Investigate missing listing prices

missing_price = df[df["price"].isna()]

print("\nMissing Price Investigation")
print("Listings with missing price:", len(missing_price))

print("Quote price available:",
      missing_price["price_quote_price_per_night"].notna().sum())

print("\nSample Missing Price Records:")
print(missing_price[[
    "id",
    "price_quote_checkin_date",
    "price_quote_checkout_date",
    "price_quote_price_per_night"
]].head(10))

print("\nPRICE DISTRIBUTION")
print(df["price"].describe(
    percentiles=[0.25, 0.50, 0.75, 0.90, 0.95, 0.99]
))

print("\nZero or Negative Prices:",
      (df["price"] <= 0).sum())

print("\nHighest 10 Prices:")
print(df["price"].nlargest(10))

Q1 = df["price"].quantile(0.25)
Q3 = df["price"].quantile(0.75)

IQR = Q3 - Q1
upper_limit = Q3 + (1.5 * IQR)

outliers = df[df["price"] > upper_limit]

print("\nPRICE OUTLIER ANALYSIS")
print("Q1:", Q1)
print("Q3:", Q3)
print("IQR:", IQR)
print("Upper Limit:", upper_limit)
print("Outlier Listings:", len(outliers))

print("\nTop 10 Expensive Listings:")
print(outliers[
    ["id", "name", "price", "property_type",
     "room_type", "neighbourhood_cleansed"]
].nlargest(10, "price"))


df["price_outlier"] = df["price"] > upper_limit

print("\nOutlier Flag Summary:")
print(df["price_outlier"].value_counts(dropna=False))

print("\nOutlier Percentage:")
print(round(df["price_outlier"].mean() * 100, 2), "%")


key_columns = [
    "price",
    "property_type",
    "room_type",
    "accommodates",
    "bedrooms",
    "beds",
    "bathrooms",
    "review_scores_rating",
    "number_of_reviews",
    "availability_365",
    "neighbourhood_cleansed"
]

print("\nKEY BUSINESS COLUMNS - MISSING VALUES")

print(df[key_columns].isnull().sum())

print("\nMISSING VALUE PERCENTAGE")

print((df[key_columns].isnull().mean() * 100).round(2))


numeric_columns = [
    "accommodates",
    "bedrooms",
    "beds",
    "bathrooms"
]

for col in numeric_columns:
    print(f"\n{col.upper()}")
    print("Minimum:", df[col].min())
    print("Zero values:", (df[col] == 0).sum())
    print("Negative values:", (df[col] < 0).sum())
    print("Maximum:", df[col].max())


print("\nZERO BEDROOM LISTINGS:")
print(df[df["bedrooms"] == 0][
    ["id", "name", "property_type", "room_type",
     "accommodates", "bedrooms", "beds"]
])

print("\nLISTINGS WITH MORE THAN 10 BEDS:")
print(df[df["beds"] > 10][
    ["id", "name", "property_type", "room_type",
     "accommodates", "bedrooms", "beds"]
])

print("\nLISTINGS WITH MORE THAN 10 BATHROOMS:")
print(df[df["bathrooms"] > 10][
    ["id", "name", "property_type", "room_type",
     "accommodates", "bathrooms"]
])


# Flag unusual property configurations

df["high_bed_count"] = df["beds"] > 10
df["high_bathroom_count"] = df["bathrooms"] > 10
df["zero_bedroom"] = df["bedrooms"] == 0

print("\nPROPERTY VALIDATION FLAGS")

print("High bed count:", df["high_bed_count"].sum())
print("High bathroom count:", df["high_bathroom_count"].sum())
print("Zero bedrooms:", df["zero_bedroom"].sum())

print("\nTotal Rows:", len(df))


date_columns = [
    "last_scraped",
    "calendar_last_scraped",
    "first_review",
    "last_review",
    "price_quote_checkin_date",
    "price_quote_checkout_date"
]

for col in date_columns:
    print(f"\n{col}")
    print("Data Type:", df[col].dtype)
    print("Sample Values:")
    print(df[col].dropna().head(5).tolist())


# Convert date columns to datetime

date_columns = [
    "last_scraped",
    "calendar_last_scraped",
    "first_review",
    "last_review",
    "price_quote_checkin_date",
    "price_quote_checkout_date"
]

for col in date_columns:
    df[col] = pd.to_datetime(df[col], errors="coerce")

print("\nDATE CONVERSION RESULTS")

for col in date_columns:
    print(col, ":", df[col].dtype)

print("\nMissing dates after conversion:")
print(df[date_columns].isnull().sum())


# Save cleaned dataset

df.to_csv(output_path, index=False)

print("\nCLEANING COMPLETED")
print("Original Rows: 43751")
print("Final Shape:", df.shape)
print("Final Columns:", len(df.columns))
print("Saved File:", output_path)

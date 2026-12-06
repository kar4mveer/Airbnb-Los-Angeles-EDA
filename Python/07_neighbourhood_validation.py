import pandas as pd

base = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Raw"

listings = pd.read_csv(
    base + r"\listings.csv",
    usecols=["neighbourhood_cleansed"]
)

neighbourhoods = pd.read_csv(
    base + r"\neighbourhoods.csv"
)

listing_areas = set(listings["neighbourhood_cleansed"].dropna().str.strip())
reference_areas = set(neighbourhoods["neighbourhood"].dropna().str.strip())

unmatched = listing_areas - reference_areas

print("Unique listing neighbourhoods:", len(listing_areas))
print("Reference neighbourhoods:", len(reference_areas))
print("Unmatched neighbourhoods:", len(unmatched))
print("Unmatched names:", sorted(unmatched))

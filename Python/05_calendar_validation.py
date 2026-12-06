import pandas as pd

path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Raw\calendar.csv"

seen = set()
duplicates = 0

for chunk in pd.read_csv(
    path,
    usecols=["listing_id", "date"],
    chunksize=500000
):
    for key in zip(chunk["listing_id"], chunk["date"]):
        if key in seen:
            duplicates += 1
        else:
            seen.add(key)

print("Total records checked:", len(seen) + duplicates)
print("Duplicate listing-date records:", duplicates)
print("Unique combinations:", len(seen))

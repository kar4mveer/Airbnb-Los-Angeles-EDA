import pandas as pd

path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Raw\reviews.csv"

seen = set()
duplicates = 0

for chunk in pd.read_csv(path, usecols=["id"], chunksize=200000):
    for review_id in chunk["id"]:
        if review_id in seen:
            duplicates += 1
        else:
            seen.add(review_id)

print("Total review IDs:", len(seen) + duplicates)
print("Unique review IDs:", len(seen))
print("Duplicate review IDs:", duplicates)

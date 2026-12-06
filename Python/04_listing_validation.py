import pandas as pd

path = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Raw\listings.csv"

df = pd.read_csv(path, usecols=["id"])

print("Total listings:", len(df))
print("Unique listing IDs:", df["id"].nunique())
print("Duplicate listing IDs:", df["id"].duplicated().sum())
print("Missing listing IDs:", df["id"].isnull().sum())

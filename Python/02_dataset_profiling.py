import pandas as pd
import os

DATA_FOLDER = r"F:\Manjeet\DA Projects\Airbnb\Dataset\Raw"

files = {
    "Listings": "listings.csv",
    "Calendar": "calendar.csv",
    "Reviews": "reviews.csv",
    "Neighbourhoods": "neighbourhoods.csv"
}

for name, filename in files.items():

    path = os.path.join(DATA_FOLDER, filename)

    print("\n" + "=" * 60)
    print(name.upper())
    print("=" * 60)

    total_rows = 0
    missing_values = {}
    duplicate_rows = 0
    first_chunk = True

    for chunk in pd.read_csv(path, chunksize=100000, low_memory=False):

        total_rows += len(chunk)

        missing = chunk.isnull().sum()
        for col, count in missing.items():
            missing_values[col] = missing_values.get(col, 0) + count

        duplicate_rows += chunk.duplicated().sum()

        if first_chunk:
            print("Columns:", len(chunk.columns))
            print("Column Names:", chunk.columns.tolist())
            print("\nData Types:")
            print(chunk.dtypes)
            print("\nFirst 5 Rows:")
            print(chunk.head())
            first_chunk = False

    print("\nTotal Rows:", total_rows)
    print("\nMissing Values:")
    print({k: v for k, v in missing_values.items() if v > 0})
    print("\nDuplicate Rows within chunks:", duplicate_rows)

print("\nPROFILING COMPLETED!")

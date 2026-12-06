import csv
import gzip
import os

base = r"F:\Manjeet\DA Projects\Airbnb\Dataset"

files = ["listings", "calendar", "reviews"]

for name in files:
    print("\n", name.upper())

    original = os.path.join(base, name + ".csv.gz")
    extracted = os.path.join(base, "Raw", name + ".csv")

    with gzip.open(original, "rt", encoding="utf-8", newline="") as f:
        original_rows = sum(1 for _ in csv.reader(f)) - 1

    with open(extracted, "r", encoding="utf-8", newline="") as f:
        extracted_rows = sum(1 for _ in csv.reader(f)) - 1

    print("Original records:", original_rows)
    print("Extracted records:", extracted_rows)
    print("Match:", original_rows == extracted_rows)

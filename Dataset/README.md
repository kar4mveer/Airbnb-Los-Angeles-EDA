# Dataset

The raw data files are **not** included in this repository because of their size (several GB) and the source's terms.

## Source

**Inside Airbnb — Get the Data:** https://insideairbnb.com/get-the-data/

- City: Los Angeles, California, USA
- Snapshot date: **15 June 2026**

## Files used

| File | Rows | Columns |
|---|---|---|
| `listings.csv.gz` | 43,751 | 90 |
| `calendar.csv.gz` | 16,035,198 | 5 |
| `reviews.csv.gz` | 1,856,294 | 6 |
| `neighbourhoods.csv` | 270 | 2 |
| `neighbourhoods.geojson` | — | — |

## How to recreate the data folders

1. Download the files above from the source link, choosing the Los Angeles snapshot dated 15 June 2026.
2. Extract the `.csv.gz` files into `Dataset/Raw/`.
3. Run the Python cleaning scripts in the `Python/` folder to create the cleaned files in `Dataset/Processed/`.

## Attribution

Data source: Inside Airbnb, Los Angeles, snapshot dated 15 June 2026, https://insideairbnb.com/get-the-data/. Accessed for educational and portfolio analysis. Inside Airbnb is the publisher of the data; the underlying listing content may remain subject to the rights of its owners and applicable terms.

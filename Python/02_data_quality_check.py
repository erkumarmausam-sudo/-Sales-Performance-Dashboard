import pandas as pd
from pathlib import Path

# ==========================================
# 1. PROJECT PATH AND DATASET LOADING
# ==========================================

project_path = Path(__file__).resolve().parent.parent

file_path = project_path / "Dataset" / "Raw" / "superstore_sales_raw.xlsx"

df = pd.read_excel(file_path)

print("\n========== DATA QUALITY ANALYSIS ==========")

print("\nOriginal Dataset Shape:", df.shape)


# ==========================================
# 2. MISSING VALUE ANALYSIS
# ==========================================

print("\n----- MISSING VALUES -----")

missing_values = df.isnull().sum()

print(missing_values)

total_missing = df.isnull().sum().sum()

print("\nTotal missing values:", total_missing)


# ==========================================
# 3. DUPLICATE RECORD ANALYSIS
# ==========================================

print("\n----- DUPLICATE RECORDS -----")

duplicate_count = df.duplicated().sum()

print("Total duplicate rows:", duplicate_count)


# ==========================================
# 4. DATA TYPE ANALYSIS
# ==========================================

print("\n----- DATA TYPES -----")

print(df.dtypes)


# ==========================================
# 5. DATE CONVERSION
# ==========================================

if pd.api.types.is_numeric_dtype(df["Order Date"]):

    df["Order Date"] = pd.to_datetime(
        df["Order Date"],
        unit="D",
        origin="1899-12-30"
    )

else:

    df["Order Date"] = pd.to_datetime(df["Order Date"])


df["Ship Date"] = pd.to_datetime(df["Ship Date"])


print("\n----- CONVERTED ORDER DATE -----")

print(df["Order Date"].head())


# ==========================================
# 6. ORDER DATE RANGE
# ==========================================

print("\n----- ORDER DATE RANGE -----")

print("Earliest Order:", df["Order Date"].min())

print("Latest Order:", df["Order Date"].max())


# ==========================================
# 7. SALES AND PROFIT ANALYSIS
# ==========================================

print("\n----- SALES AND PROFIT ANALYSIS -----")

negative_sales = (df["Sales"] < 0).sum()

negative_profit = (df["Profit"] < 0).sum()

print("Negative Sales:", negative_sales)

print("Negative Profit:", negative_profit)


# ==========================================
# 8. UPDATED DATA TYPE ANALYSIS
# ==========================================

print("\n----- UPDATED DATA TYPES -----")

print(df.dtypes)


# ==========================================
# 9. DUPLICATE RECORD INVESTIGATION
# ==========================================

print("\n========== DUPLICATE RECORD INVESTIGATION ==========")

duplicate_records = df[df.duplicated(keep=False)]

if not duplicate_records.empty:

    print("Duplicate records:")

    print(duplicate_records)

    print("\nTotal duplicate records:", len(duplicate_records))

else:

    print("No duplicate records found.")


# ==========================================
# 10. DUPLICATE REMOVAL
# ==========================================

print("\n========== DUPLICATE REMOVAL ==========")

original_rows = len(df)

df = df.drop_duplicates()

remaining_rows = len(df)

removed_rows = original_rows - remaining_rows

print("Original rows:", original_rows)

print("Remaining rows:", remaining_rows)

print("Duplicate rows removed:", removed_rows)


# ==========================================
# 11. FINAL DATA VALIDATION
# ==========================================

print("\n========== FINAL DATA VALIDATION ==========")

print("Final Dataset Shape:", df.shape)

print("Remaining Missing Values:", df.isnull().sum().sum())

print("Remaining Duplicate Rows:", df.duplicated().sum())


# ==========================================
# 12. CLEANED DATASET EXPORT
# ==========================================

print("\n========== CLEANED DATASET EXPORT ==========")

cleaned_folder = project_path / "Dataset" / "Cleaned"

if cleaned_folder.exists() and not cleaned_folder.is_dir():

    raise NotADirectoryError(
        f"{cleaned_folder} exists as a file. "
        "Rename or remove that file and create a folder named Cleaned."
    )

cleaned_folder.mkdir(parents=True, exist_ok=True)

output_path = cleaned_folder / "superstore_sales_cleaned.xlsx"

df.to_excel(output_path, index=False)

print("\nCleaned dataset exported successfully!")

print("File location:", output_path)

print("Final number of rows:", len(df))

print("Final number of columns:", len(df.columns))

print("\n========== DATA QUALITY CHECK COMPLETED ==========")
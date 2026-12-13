import pandas as pd
from pathlib import Path

# Find the main project folder
project_path = Path(__file__).resolve().parent.parent

# Locate the Excel dataset
file_path = project_path / "Dataset" / "Raw" / "superstore_sales_raw.xlsx"

# Load the dataset
df = pd.read_excel(file_path)

print("\n========== DATASET LOADED SUCCESSFULLY ==========")

# 1. Display first five records
print("\n========== FIRST FIVE RECORDS ==========")
print(df.head())

# 2. Display last five records
print("\n========== LAST FIVE RECORDS ==========")
print(df.tail())

# 3. Display dataset dimensions
print("\n========== DATASET SHAPE ==========")
print("Rows and Columns:", df.shape)

# 4. Display column names
print("\n========== COLUMN NAMES ==========")
print(df.columns.tolist())

# 5. Display dataset information
print("\n========== DATASET INFORMATION ==========")
df.info()

# 6. Display statistical summary
print("\n========== STATISTICAL SUMMARY ==========")
print(df.describe())
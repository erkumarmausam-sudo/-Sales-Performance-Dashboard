import pandas as pd
import matplotlib.pyplot as plt
from pathlib import Path

# ==========================================
# 1. LOAD CLEANED DATASET
# ==========================================

project_path = Path(__file__).resolve().parent.parent

file_path = (
    project_path
    / "Dataset"
    / "Cleaned"
    / "superstore_sales_cleaned.xlsx"
)

df = pd.read_excel(file_path)

print("\n========== EXPLORATORY DATA ANALYSIS ==========")

print("\nDataset Shape:", df.shape)


# ==========================================
# 2. BASIC BUSINESS STATISTICS
# ==========================================

print("\n========== BUSINESS OVERVIEW ==========")

total_sales = df["Sales"].sum()

total_profit = df["Profit"].sum()

total_orders = df["Order ID"].nunique()

total_customers = df["Customer ID"].nunique()

total_quantity = df["Quantity"].sum()

print("Total Sales:", round(total_sales, 2))

print("Total Profit:", round(total_profit, 2))

print("Total Orders:", total_orders)

print("Total Customers:", total_customers)

print("Total Quantity Sold:", total_quantity)


# ==========================================
# 3. CATEGORY-WISE SALES ANALYSIS
# ==========================================

print("\n========== CATEGORY-WISE SALES ==========")

category_sales = df.groupby("Category")["Sales"].sum()

print(category_sales.sort_values(ascending=False))


# ==========================================
# 4. CATEGORY-WISE PROFIT ANALYSIS
# ==========================================

print("\n========== CATEGORY-WISE PROFIT ==========")

category_profit = df.groupby("Category")["Profit"].sum()

print(category_profit.sort_values(ascending=False))


# ==========================================
# 5. REGION-WISE SALES ANALYSIS
# ==========================================

print("\n========== REGION-WISE SALES ==========")

region_sales = df.groupby("Region")["Sales"].sum()

print(region_sales.sort_values(ascending=False))


# ==========================================
# 6. REGION-WISE PROFIT ANALYSIS
# ==========================================

print("\n========== REGION-WISE PROFIT ==========")

region_profit = df.groupby("Region")["Profit"].sum()

print(region_profit.sort_values(ascending=False))


# ==========================================
# 7. CUSTOMER SEGMENT ANALYSIS
# ==========================================

print("\n========== CUSTOMER SEGMENT ANALYSIS ==========")

segment_analysis = df.groupby("Segment").agg(
    Total_Sales=("Sales", "sum"),
    Total_Profit=("Profit", "sum"),
    Total_Orders=("Order ID", "nunique")
)

print(segment_analysis.sort_values(
    by="Total_Sales",
    ascending=False
))


# ==========================================
# 8. TOP 10 PRODUCTS BY SALES
# ==========================================

print("\n========== TOP 10 PRODUCTS BY SALES ==========")

top_products = (
    df.groupby("Product Name")["Sales"]
    .sum()
    .sort_values(ascending=False)
    .head(10)
)

print(top_products)


# ==========================================
# 9. SUB-CATEGORY ANALYSIS
# ==========================================

print("\n========== SUB-CATEGORY ANALYSIS ==========")

subcategory_analysis = df.groupby("Sub-Category").agg(
    Total_Sales=("Sales", "sum"),
    Total_Profit=("Profit", "sum")
)

print(subcategory_analysis.sort_values(
    by="Total_Sales",
    ascending=False
))


# ==========================================
# 10. MONTHLY SALES TREND
# ==========================================

print("\n========== MONTHLY SALES TREND ==========")

df["Order Date"] = pd.to_datetime(df["Order Date"])

df["Year-Month"] = df["Order Date"].dt.to_period("M")

monthly_sales = df.groupby("Year-Month")["Sales"].sum()

print(monthly_sales)


# ==========================================
# 11. CREATE REPORT FOLDER
# ==========================================

report_folder = project_path / "Reports"

report_folder.mkdir(parents=True, exist_ok=True)


# ==========================================
# 12. CATEGORY-WISE SALES CHART
# ==========================================

plt.figure(figsize=(9, 5))

category_sales.sort_values().plot(kind="barh")

plt.title("Category-wise Sales")

plt.xlabel("Total Sales")

plt.ylabel("Category")

plt.tight_layout()

plt.savefig(report_folder / "category_sales.png")

plt.show()


# ==========================================
# 13. REGION-WISE PROFIT CHART
# ==========================================

plt.figure(figsize=(9, 5))

region_profit.sort_values().plot(kind="bar")

plt.title("Region-wise Profit")

plt.xlabel("Region")

plt.ylabel("Total Profit")

plt.xticks(rotation=0)

plt.tight_layout()

plt.savefig(report_folder / "region_profit.png")

plt.show()


# ==========================================
# 14. MONTHLY SALES TREND CHART
# ==========================================

plt.figure(figsize=(12, 5))

monthly_sales.plot(kind="line", marker="o")

plt.title("Monthly Sales Trend")

plt.xlabel("Month")

plt.ylabel("Sales")

plt.xticks(rotation=45)

plt.tight_layout()

plt.savefig(report_folder / "monthly_sales_trend.png")

plt.show()


# ==========================================
# 15. CUSTOMER SEGMENT SALES CHART
# ==========================================

plt.figure(figsize=(8, 5))

segment_analysis["Total_Sales"].sort_values().plot(kind="barh")

plt.title("Customer Segment-wise Sales")

plt.xlabel("Total Sales")

plt.ylabel("Customer Segment")

plt.tight_layout()

plt.savefig(report_folder / "customer_segment_sales.png")

plt.show()


# ==========================================
# 16. FINAL SUMMARY
# ==========================================

print("\n========== EDA COMPLETED ==========")

print("\nTotal Records Analysed:", len(df))

print("Total Sales:", round(total_sales, 2))

print("Total Profit:", round(total_profit, 2))

print("Total Orders:", total_orders)

print("\nCharts saved successfully in Reports folder.")
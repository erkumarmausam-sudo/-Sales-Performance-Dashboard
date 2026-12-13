# 📊 Sales Performance Dashboard

### An End-to-End Retail Sales Data Analysis & Visualization Project

![Python](https://img.shields.io/badge/Python-Data%20Analysis-blue?logo=python)
![MySQL](https://img.shields.io/badge/MySQL-Database-orange?logo=mysql)
![Power%20BI](https://img.shields.io/badge/Power%20BI-Dashboard-yellow?logo=powerbi)
![Excel](https://img.shields.io/badge/Excel-Dataset-green?logo=microsoftexcel)
![Status](https://img.shields.io/badge/Project-Completed-success)

---

## 📌 Project Overview

The **Sales Performance Dashboard** is an end-to-end data analytics project developed to analyse retail sales data, identify business trends, evaluate profitability and present meaningful insights through interactive visualizations.

The project uses Python for data cleaning and exploratory data analysis, MySQL for database management and business queries, and Microsoft Power BI for interactive dashboard development.

The primary objective is to transform raw sales data into meaningful business insights that can support better decision-making.

---

## 🎯 Project Objectives

- Analyse overall sales and profit performance.
- Identify high-performing and low-performing product categories.
- Understand regional sales performance.
- Analyse monthly sales trends.
- Identify top-performing products.
- Evaluate customer segment performance.
- Examine the relationship between sales and profit.
- Build an interactive dashboard for business reporting.

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Python | Data cleaning and analysis |
| Pandas | Data manipulation |
| NumPy | Numerical operations |
| Matplotlib | Data visualization |
| Seaborn | Statistical visualization |
| Excel | Dataset management |
| MySQL | Database management and SQL analysis |
| Power BI | Interactive dashboard |
| Visual Studio Code | Development environment |
| Git & GitHub | Version control and project hosting |

---

# 📁 Project Structure

```text
Sales-Performance-Dashboard/
│
├── Dataset/
│   ├── Raw/
│   └── Cleaned/
│
├── Python/
│   ├── 01_data_exploration.py
│   ├── 02_data_quality_check.py
│   └── 03_exploratory_data_analysis.py
│
├── SQL/
│   └── 04_Business_Analysis/
│       └── business_insights.sql
│
├── PowerBI/
│   └── Sales_Performance_Dashboard_Final.pbix
│
├── Documentation/
│   └── Project_Report.pdf
│
├── Reports/
│
├── Screenshots/
│
├── README.md
└── .gitignore
```

---

# 🐍 1. Python — Data Cleaning & Exploratory Data Analysis

Python is used to explore, clean and analyse the sales dataset before performing further business analysis.

### Libraries Used

- Pandas
- NumPy
- Matplotlib
- Seaborn
- OpenPyXL

### Python Activities

- Loading the Excel dataset.
- Exploring dataset structure and data types.
- Checking missing values.
- Identifying duplicate records.
- Performing data quality checks.
- Analysing sales and profit distributions.
- Creating visualizations for business insights.

### Exploratory Analysis

The analysis includes:

- Sales by Category.
- Profit by Region.
- Monthly Sales Trends.
- Customer Segment Sales.
- Product and Sub-Category Analysis.

### How to Run Python Scripts

Install the required libraries:

```bash
pip install pandas numpy matplotlib seaborn openpyxl
```

Run the scripts:

```bash
python Python/01_data_exploration.py
```

```bash
python Python/02_data_quality_check.py
```

```bash
python Python/03_exploratory_data_analysis.py
```

---

# 🗄️ 2. SQL — Database Management & Business Analysis

MySQL is used to store and analyse the sales dataset.

### Database Information

- Database: `superstore_db`
- Table: `superstore_sales`
- Database System: MySQL

### SQL Analysis

The business analysis covers:

- Overall sales and profit.
- Category-wise performance.
- Region-wise performance.
- State-wise sales analysis.
- Sub-category profitability.
- Top-performing products.
- Loss-making products.
- Discount impact.
- Customer analysis.
- Shipping method analysis.
- Monthly sales trends.

### Purpose of SQL Analysis

SQL queries help extract meaningful business information from the structured sales database and support the analysis presented in the Power BI dashboard.

---

# 📊 3. Power BI — Interactive Sales Dashboard

Microsoft Power BI is used to create an interactive dashboard that presents key business performance indicators and visual insights.

### Key Performance Indicators (KPIs)

- Total Sales
- Total Profit
- Total Orders
- Average Order Value

### Dashboard Visualizations

1. Monthly Sales Trend
2. Profit by Category
3. Sales by Region
4. Sales by Sub-Category
5. Sales by Customer Segment
6. Top 10 Products by Sales
7. Sales vs Profit Comparison

### Interactive Filters (Slicers)

- Year
- Region
- Category
- Segment

These slicers allow users to filter the dashboard and explore different aspects of sales performance.

### Dashboard File

`PowerBI/Sales_Performance_Dashboard_Final.pbix`

Open this file using Microsoft Power BI Desktop to explore the interactive report.

---

# 📈 Key Business Insights

The project is designed to help identify:

- Sales trends across different months and years.
- Categories contributing to overall revenue.
- Regional differences in sales performance.
- Products generating higher sales.
- Profitability across categories and sub-categories.
- Differences in customer segment performance.

Actual business findings should be documented here after reviewing the final analysis results.

---

# ⚙️ Installation & Setup

### Requirements

- Python 3.x
- MySQL Server
- MySQL Workbench
- Microsoft Power BI Desktop
- Visual Studio Code

### Step 1: Clone the Repository

```bash
git clone https://github.com/YOUR-USERNAME/Sales-Performance-Dashboard.git
```

### Step 2: Open the Project

```bash
cd Sales-Performance-Dashboard
```

### Step 3: Install Python Libraries

```bash
pip install pandas numpy matplotlib seaborn openpyxl
```

### Step 4: Configure MySQL

1. Open MySQL Workbench.
2. Connect to your MySQL server.
3. Create or select the `superstore_db` database.
4. Import the sales dataset.
5. Run the SQL analysis scripts.

### Step 5: Open Power BI

Open the `.pbix` file inside the PowerBI folder using Microsoft Power BI Desktop.

If your database connection uses local settings, configure the appropriate data source before refreshing the report.

---

# 🖼️ Dashboard Preview

Add your dashboard screenshot here:

```markdown
![Sales Performance Dashboard](Screenshots/dashboard_preview.png)
```

---

# 🚀 Future Improvements

- Automated data refresh.
- Advanced DAX calculations.
- Customer segmentation analysis.
- Sales forecasting.
- Additional business KPIs.
- Automated reporting.

---

# 👨‍💻 Author

**Mausam Kumar**

Project: Sales Performance Dashboard

Domain: Data Analytics & Business Intelligence

Technologies: Python | MySQL | Power BI | Excel

GitHub: [Add Your GitHub Profile Link](https://github.com/YOUR-USERNAME)

---

## ⭐ Support This Project

If you found this project useful or interesting, please consider giving this repository a **Star ⭐** on GitHub.

Your support and feedback are appreciated!

---

## 💡 Final Quote

> "Data is the foundation, analytics is the vision, and insights are the power behind smarter business decisions."

**Thank you for visiting my project!**

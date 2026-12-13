USE superstore_db;

-- ==========================================
-- 1. TOTAL RECORDS
-- ==========================================

SELECT
    COUNT(*) AS Total_Records
FROM superstore_sales;


-- ==========================================
-- 2. TOTAL SALES
-- ==========================================

SELECT
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore_sales;


-- ==========================================
-- 3. TOTAL PROFIT
-- ==========================================

SELECT
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore_sales;


-- ==========================================
-- 4. TOTAL ORDERS
-- ==========================================

SELECT
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM superstore_sales;


-- ==========================================
-- 5. TOTAL CUSTOMERS
-- ==========================================

SELECT
    COUNT(DISTINCT `Customer ID`) AS Total_Customers
FROM superstore_sales;


-- ==========================================
-- 6. CATEGORY-WISE SALES
-- ==========================================

SELECT
    Category,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore_sales
GROUP BY Category
ORDER BY Total_Sales DESC;


-- ==========================================
-- 7. REGION-WISE SALES
-- ==========================================

SELECT
    Region,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore_sales
GROUP BY Region
ORDER BY Total_Sales DESC;


-- ==========================================
-- 8. TOP 10 CUSTOMERS BY SALES
-- ==========================================

SELECT
    `Customer Name`,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore_sales
GROUP BY `Customer Name`
ORDER BY Total_Sales DESC
LIMIT 10;


-- ==========================================
-- 9. CATEGORY-WISE PROFIT
-- ==========================================

SELECT
    Category
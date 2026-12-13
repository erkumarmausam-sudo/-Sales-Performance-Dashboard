USE superstore_db;


-- =====================================================
-- 1. CATEGORY-WISE SALES AND PROFIT ANALYSIS
-- =====================================================

SELECT
    Category,

    ROUND(SUM(Sales), 2) AS Total_Sales,

    ROUND(SUM(Profit), 2) AS Total_Profit,

    ROUND(
        SUM(Profit) * 100 /
        NULLIF(SUM(Sales), 0),
        2
    ) AS Profit_Margin,

    SUM(Quantity) AS Total_Quantity

FROM superstore_sales

GROUP BY Category

ORDER BY Total_Sales DESC;


-- =====================================================
-- 2. REGION-WISE BUSINESS PERFORMANCE
-- =====================================================

SELECT
    Region,

    COUNT(DISTINCT `Order ID`) AS Total_Orders,

    COUNT(DISTINCT `Customer ID`) AS Total_Customers,

    ROUND(SUM(Sales), 2) AS Total_Sales,

    ROUND(SUM(Profit), 2) AS Total_Profit,

    ROUND(
        SUM(Profit) * 100 /
        NULLIF(SUM(Sales), 0),
        2
    ) AS Profit_Margin

FROM superstore_sales

GROUP BY Region

ORDER BY Total_Profit DESC;


-- =====================================================
-- 3. TOP 20 LOSS-MAKING PRODUCTS
-- =====================================================

SELECT
    `Product ID`,

    `Product Name`,

    Category,

    `Sub-Category`,

    ROUND(SUM(Sales), 2) AS Total_Sales,

    ROUND(SUM(Profit), 2) AS Total_Profit,

    ROUND(AVG(Discount), 3) AS Average_Discount

FROM superstore_sales

GROUP BY
    `Product ID`,
    `Product Name`,
    Category,
    `Sub-Category`

HAVING SUM(Profit) < 0

ORDER BY Total_Profit ASC

LIMIT 20;


-- =====================================================
-- 4. IMPACT OF DISCOUNTS ON PROFITABILITY
-- =====================================================

SELECT

    CASE
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount <= 0.20 THEN 'Low Discount'
        WHEN Discount <= 0.40 THEN 'Medium Discount'
        ELSE 'High Discount'
    END AS Discount_Level,

    COUNT(*) AS Total_Records,

    ROUND(SUM(Sales), 2) AS Total_Sales,

    ROUND(SUM(Profit), 2) AS Total_Profit,

    ROUND(AVG(Profit), 2) AS Average_Profit,

    ROUND(AVG(Discount), 3) AS Average_Discount

FROM superstore_sales

GROUP BY Discount_Level

ORDER BY Average_Discount;


-- =====================================================
-- 5. TOP 10 CUSTOMERS BY REVENUE
-- =====================================================

SELECT

    `Customer ID`,

    `Customer Name`,

    COUNT(DISTINCT `Order ID`) AS Total_Orders,

    ROUND(SUM(Sales), 2) AS Total_Revenue,

    ROUND(SUM(Profit), 2) AS Total_Profit,

    ROUND(AVG(Discount), 3) AS Average_Discount

FROM superstore_sales

GROUP BY
    `Customer ID`,
    `Customer Name`

ORDER BY Total_Revenue DESC

LIMIT 10;


-- =====================================================
-- 6. SHIPPING METHOD PERFORMANCE
-- =====================================================

SELECT

    `Ship Mode`,

    COUNT(DISTINCT `Order ID`) AS Total_Orders,

    ROUND(SUM(Sales), 2) AS Total_Sales,

    ROUND(SUM(Profit), 2) AS Total_Profit,

    ROUND(AVG(`Delivery Days`), 2) AS Average_Delivery_Days,

    MIN(`Delivery Days`) AS Minimum_Delivery_Days,

    MAX(`Delivery Days`) AS Maximum_Delivery_Days

FROM superstore_sales

GROUP BY `Ship Mode`

ORDER BY Average_Delivery_Days ASC;


-- =====================================================
-- 7. SUB-CATEGORY PERFORMANCE ANALYSIS
-- =====================================================

SELECT

    Category,

    `Sub-Category`,

    ROUND(SUM(Sales), 2) AS Total_Sales,

    ROUND(SUM(Profit), 2) AS Total_Profit,

    ROUND(
        SUM(Profit) * 100 /
        NULLIF(SUM(Sales), 0),
        2
    ) AS Profit_Margin,

    SUM(Quantity) AS Total_Quantity

FROM superstore_sales

GROUP BY
    Category,
    `Sub-Category`

ORDER BY Total_Profit DESC;


-- =====================================================
-- 8. STATE-WISE BUSINESS PERFORMANCE
-- =====================================================

SELECT

    State,

    COUNT(DISTINCT `Order ID`) AS Total_Orders,

    ROUND(SUM(Sales), 2) AS Total_Sales,

    ROUND(SUM(Profit), 2) AS Total_Profit,

    ROUND(
        SUM(Profit) * 100 /
        NULLIF(SUM(Sales), 0),
        2
    ) AS Profit_Margin

FROM superstore_sales

GROUP BY State

ORDER BY Total_Profit DESC;


-- =====================================================
-- 9. TOP 15 MOST PROFITABLE PRODUCTS
-- =====================================================

SELECT

    `Product ID`,

    `Product Name`,

    Category,

    `Sub-Category`,

    ROUND(SUM(Sales), 2) AS Total_Sales,

    ROUND(SUM(Profit), 2) AS Total_Profit,

    SUM(Quantity) AS Total_Quantity

FROM superstore_sales

GROUP BY
    `Product ID`,
    `Product Name`,
    Category,
    `Sub-Category`

HAVING SUM(Profit) > 0

ORDER BY Total_Profit DESC

LIMIT 15;


-- =====================================================
-- 10. MONTHLY BUSINESS PERFORMANCE
-- =====================================================

WITH Monthly_Performance AS
(
    SELECT

        YEAR(`Order Date`) AS Order_Year,

        MONTH(`Order Date`) AS Order_Month,

        DATE_FORMAT(`Order Date`, '%Y-%m') AS Sales_Month,

        SUM(Sales) AS Total_Sales,

        SUM(Profit) AS Total_Profit,

        SUM(Quantity) AS Total_Quantity

    FROM superstore_sales

    GROUP BY
        YEAR(`Order Date`),
        MONTH(`Order Date`),
        DATE_FORMAT(`Order Date`, '%Y-%m')
)

SELECT

    Sales_Month,

    Total_Sales,

    Total_Profit,

    Total_Quantity,

    ROUND(
        Total_Profit * 100 /
        NULLIF(Total_Sales, 0),
        2
    ) AS Profit_Margin,

    ROUND(
        Total_Sales -
        LAG(Total_Sales) OVER (
            ORDER BY Order_Year, Order_Month
        ),
        2
    ) AS Sales_Change

FROM Monthly_Performance

ORDER BY Order_Year, Order_Month;


-- =====================================================
-- 11. BUSINESS RECOMMENDATION CATEGORIES
-- =====================================================

WITH Subcategory_Performance AS
(
    SELECT

        Category,

        `Sub-Category`,

        SUM(Sales) AS Total_Sales,

        SUM(Profit) AS Total_Profit,

        SUM(Quantity) AS Total_Quantity

    FROM superstore_sales

    GROUP BY Category, `Sub-Category`
)

SELECT

    Category,

    `Sub-Category`,

    ROUND(Total_Sales, 2) AS Total_Sales,

    ROUND(Total_Profit, 2) AS Total_Profit,

    CASE

        WHEN Total_Profit < 0
            THEN 'Needs Immediate Improvement'

        WHEN Total_Profit > 0
             AND Total_Profit / NULLIF(Total_Sales, 0) < 0.05
            THEN 'Needs Profitability Improvement'

        WHEN Total_Profit / NULLIF(Total_Sales, 0) >= 0.20
            THEN 'High Profitability'

        ELSE 'Stable Performance'

    END AS Business_Recommendation

FROM Subcategory_Performance

ORDER BY Total_Profit ASC;


-- =====================================================
-- 12. OVERALL BUSINESS PERFORMANCE
-- =====================================================

SELECT

    COUNT(DISTINCT `Order ID`) AS Total_Orders,

    COUNT(DISTINCT `Customer ID`) AS Total_Customers,

    COUNT(DISTINCT `Product ID`) AS Total_Products,

    COUNT(DISTINCT State) AS Total_States,

    COUNT(DISTINCT Region) AS Total_Regions,

    ROUND(SUM(Sales), 2) AS Total_Revenue,

    ROUND(SUM(Profit), 2) AS Total_Profit,

    ROUND(
        SUM(Profit) * 100 /
        NULLIF(SUM(Sales), 0),
        2
    ) AS Overall_Profit_Margin,

    ROUND(AVG(Discount), 3) AS Average_Discount,

    ROUND(AVG(`Delivery Days`), 2) AS Average_Delivery_Days

FROM superstore_sales;


-- =====================================================
-- END OF BUSINESS ANALYSIS
-- =====================================================
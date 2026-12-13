USE superstore_db;


-- =====================================================
-- 1. MONTHLY SALES GROWTH ANALYSIS
-- Using LAG()
-- =====================================================

WITH Monthly_Sales AS
(
    SELECT
        DATE_FORMAT(`Order Date`, '%Y-%m') AS Sales_Month,
        SUM(Sales) AS Total_Sales

    FROM superstore_sales

    GROUP BY DATE_FORMAT(`Order Date`, '%Y-%m')
),

Sales_Growth AS
(
    SELECT
        Sales_Month,
        Total_Sales,

        LAG(Total_Sales) OVER (
            ORDER BY Sales_Month
        ) AS Previous_Month_Sales

    FROM Monthly_Sales
)

SELECT
    Sales_Month,
    ROUND(Total_Sales, 2) AS Total_Sales,

    ROUND(Previous_Month_Sales, 2) AS Previous_Month_Sales,

    ROUND(
        (Total_Sales - Previous_Month_Sales)
        / NULLIF(Previous_Month_Sales, 0) * 100,
        2
    ) AS Growth_Percentage

FROM Sales_Growth

ORDER BY Sales_Month;


-- =====================================================
-- 2. RUNNING TOTAL OF SALES
-- Using SUM() OVER()
-- =====================================================

WITH Monthly_Sales AS
(
    SELECT
        DATE_FORMAT(`Order Date`, '%Y-%m') AS Sales_Month,
        SUM(Sales) AS Total_Sales

    FROM superstore_sales

    GROUP BY DATE_FORMAT(`Order Date`, '%Y-%m')
)

SELECT
    Sales_Month,

    ROUND(Total_Sales, 2) AS Monthly_Sales,

    ROUND(
        SUM(Total_Sales) OVER (
            ORDER BY Sales_Month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS Running_Total_Sales

FROM Monthly_Sales

ORDER BY Sales_Month;


-- =====================================================
-- 3. THREE MONTH MOVING AVERAGE
-- =====================================================

WITH Monthly_Sales AS
(
    SELECT
        DATE_FORMAT(`Order Date`, '%Y-%m') AS Sales_Month,
        SUM(Sales) AS Total_Sales

    FROM superstore_sales

    GROUP BY DATE_FORMAT(`Order Date`, '%Y-%m')
)

SELECT
    Sales_Month,

    ROUND(Total_Sales, 2) AS Monthly_Sales,

    ROUND(
        AVG(Total_Sales) OVER (
            ORDER BY Sales_Month
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS Three_Month_Average

FROM Monthly_Sales

ORDER BY Sales_Month;


-- =====================================================
-- 4. TOP 3 SUB-CATEGORIES IN EACH CATEGORY
-- =====================================================

WITH Subcategory_Sales AS
(
    SELECT
        Category,
        `Sub-Category`,

        SUM(Sales) AS Total_Sales

    FROM superstore_sales

    GROUP BY Category, `Sub-Category`
),

Ranked_Subcategories AS
(
    SELECT
        Category,
        `Sub-Category`,
        Total_Sales,

        DENSE_RANK() OVER (
            PARTITION BY Category
            ORDER BY Total_Sales DESC
        ) AS Sales_Rank

    FROM Subcategory_Sales
)

SELECT
    Category,
    `Sub-Category`,

    ROUND(Total_Sales, 2) AS Total_Sales,

    Sales_Rank

FROM Ranked_Subcategories

WHERE Sales_Rank <= 3

ORDER BY Category, Sales_Rank;


-- =====================================================
-- 5. TOP 3 PRODUCTS IN EACH CATEGORY
-- =====================================================

WITH Product_Sales AS
(
    SELECT
        Category,
        `Product ID`,
        `Product Name`,

        SUM(Sales) AS Total_Sales

    FROM superstore_sales

    GROUP BY
        Category,
        `Product ID`,
        `Product Name`
),

Product_Ranking AS
(
    SELECT
        Category,
        `Product ID`,
        `Product Name`,
        Total_Sales,

        ROW_NUMBER() OVER (
            PARTITION BY Category
            ORDER BY Total_Sales DESC, `Product ID`
        ) AS Product_Rank

    FROM Product_Sales
)

SELECT
    Category,
    `Product Name`,

    ROUND(Total_Sales, 2) AS Total_Sales,

    Product_Rank

FROM Product_Ranking

WHERE Product_Rank <= 3

ORDER BY Category, Product_Rank;


-- =====================================================
-- 6. CUSTOMER VALUE ANALYSIS
-- =====================================================

WITH Customer_Metrics AS
(
    SELECT
        `Customer ID`,
        `Customer Name`,

        COUNT(DISTINCT `Order ID`) AS Total_Orders,

        SUM(Sales) AS Total_Sales,

        SUM(Profit) AS Total_Profit,

        AVG(Sales) AS Average_Row_Sales,

        MAX(`Order Date`) AS Last_Order_Date

    FROM superstore_sales

    GROUP BY `Customer ID`, `Customer Name`
)

SELECT
    `Customer ID`,
    `Customer Name`,

    Total_Orders,

    ROUND(Total_Sales, 2) AS Total_Sales,

    ROUND(Total_Profit, 2) AS Total_Profit,

    Last_Order_Date,

    CASE
        WHEN Total_Sales >= 5000 THEN 'High Value'
        WHEN Total_Sales >= 2000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS Customer_Segment

FROM Customer_Metrics

ORDER BY Total_Sales DESC;


-- =====================================================
-- 7. REPEAT CUSTOMER ANALYSIS
-- =====================================================

WITH Customer_Orders AS
(
    SELECT
        `Customer ID`,
        `Customer Name`,

        COUNT(DISTINCT `Order ID`) AS Total_Orders,

        SUM(Sales) AS Total_Sales

    FROM superstore_sales

    GROUP BY `Customer ID`, `Customer Name`
)

SELECT
    CASE
        WHEN Total_Orders = 1 THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS Customer_Type,

    COUNT(*) AS Number_Of_Customers,

    ROUND(SUM(Total_Sales), 2) AS Total_Sales

FROM Customer_Orders

GROUP BY Customer_Type;


-- =====================================================
-- 8. CUSTOMER SALES CONTRIBUTION
-- =====================================================

WITH Customer_Sales AS
(
    SELECT
        `Customer ID`,
        `Customer Name`,

        SUM(Sales) AS Total_Sales

    FROM superstore_sales

    GROUP BY `Customer ID`, `Customer Name`
)

SELECT
    `Customer Name`,

    ROUND(Total_Sales, 2) AS Total_Sales,

    ROUND(
        Total_Sales * 100 /
        SUM(Total_Sales) OVER (),
        2
    ) AS Sales_Contribution_Percentage,

    RANK() OVER (
        ORDER BY Total_Sales DESC
    ) AS Customer_Rank

FROM Customer_Sales

ORDER BY Total_Sales DESC;


-- =====================================================
-- 9. REGION AND CATEGORY PERFORMANCE
-- =====================================================

SELECT
    Region,
    Category,

    ROUND(SUM(Sales), 2) AS Total_Sales,

    ROUND(SUM(Profit), 2) AS Total_Profit,

    ROUND(
        SUM(Profit) * 100 /
        NULLIF(SUM(Sales), 0),
        2
    ) AS Profit_Margin

FROM superstore_sales

GROUP BY Region, Category

ORDER BY Region, Total_Sales DESC;


-- =====================================================
-- 10. LOSS-MAKING PRODUCTS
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
-- 11. DISCOUNT AND PROFIT RELATIONSHIP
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

    ROUND(AVG(Profit), 2) AS Average_Profit

FROM superstore_sales

GROUP BY Discount_Level

ORDER BY Average_Profit DESC;


-- =====================================================
-- 12. SHIPPING PERFORMANCE ANALYSIS
-- =====================================================

SELECT
    `Ship Mode`,

    COUNT(DISTINCT `Order ID`) AS Total_Orders,

    ROUND(AVG(`Delivery Days`), 2) AS Average_Delivery_Days,

    MIN(`Delivery Days`) AS Minimum_Delivery_Days,

    MAX(`Delivery Days`) AS Maximum_Delivery_Days,

    ROUND(SUM(Sales), 2) AS Total_Sales

FROM superstore_sales

GROUP BY `Ship Mode`

ORDER BY Average_Delivery_Days;


-- =====================================================
-- 13. ORDER-LEVEL SALES ANALYSIS
-- =====================================================

WITH Order_Summary AS
(
    SELECT
        `Order ID`,
        `Customer Name`,

        MIN(`Order Date`) AS Order_Date,

        SUM(Sales) AS Order_Sales,

        SUM(Profit) AS Order_Profit,

        SUM(Quantity) AS Total_Quantity

    FROM superstore_sales

    GROUP BY `Order ID`, `Customer Name`
)

SELECT
    `Order ID`,
    `Customer Name`,
    Order_Date,

    ROUND(Order_Sales, 2) AS Order_Sales,

    ROUND(Order_Profit, 2) AS Order_Profit,

    Total_Quantity

FROM Order_Summary

ORDER BY Order_Sales DESC

LIMIT 20;


-- =====================================================
-- 14. CUSTOMER RANKING BY PROFIT
-- =====================================================

WITH Customer_Profit AS
(
    SELECT
        `Customer ID`,
        `Customer Name`,

        SUM(Profit) AS Total_Profit

    FROM superstore_sales

    GROUP BY `Customer ID`, `Customer Name`
)

SELECT
    `Customer Name`,

    ROUND(Total_Profit, 2) AS Total_Profit,

    DENSE_RANK() OVER (
        ORDER BY Total_Profit DESC
    ) AS Profit_Rank

FROM Customer_Profit

ORDER BY Profit_Rank

LIMIT 20;


-- =====================================================
-- 15. PRODUCT SALES DISTRIBUTION
-- Using NTILE()
-- =====================================================

WITH Product_Sales AS
(
    SELECT
        `Product ID`,
        `Product Name`,

        SUM(Sales) AS Total_Sales

    FROM superstore_sales

    GROUP BY `Product ID`, `Product Name`
),

Product_Groups AS
(
    SELECT
        `Product ID`,
        `Product Name`,
        Total_Sales,

        NTILE(4) OVER (
            ORDER BY Total_Sales DESC
        ) AS Sales_Quartile

    FROM Product_Sales
)

SELECT
    `Product Name`,

    ROUND(Total_Sales, 2) AS Total_Sales,

    Sales_Quartile,

    CASE
        WHEN Sales_Quartile = 1 THEN 'Top Performing'
        WHEN Sales_Quartile = 2 THEN 'Good Performing'
        WHEN Sales_Quartile = 3 THEN 'Average Performing'
        ELSE 'Low Performing'
    END AS Performance_Group

FROM Product_Groups

ORDER BY Sales_Quartile, Total_Sales DESC;


-- =====================================================
-- 16. YEARLY SALES AND PROFIT COMPARISON
-- =====================================================

WITH Yearly_Analysis AS
(
    SELECT
        YEAR(`Order Date`) AS Order_Year,

        SUM(Sales) AS Total_Sales,

        SUM(Profit) AS Total_Profit

    FROM superstore_sales

    GROUP BY YEAR(`Order Date`)
),

Yearly_Comparison AS
(
    SELECT
        Order_Year,
        Total_Sales,
        Total_Profit,

        LAG(Total_Sales) OVER (
            ORDER BY Order_Year
        ) AS Previous_Year_Sales,

        LAG(Total_Profit) OVER (
            ORDER BY Order_Year
        ) AS Previous_Year_Profit

    FROM Yearly_Analysis
)

SELECT
    Order_Year,

    ROUND(Total_Sales, 2) AS Total_Sales,

    ROUND(Total_Profit, 2) AS Total_Profit,

    ROUND(
        (Total_Sales - Previous_Year_Sales)
        / NULLIF(Previous_Year_Sales, 0) * 100,
        2
    ) AS Sales_Growth_Percentage,

    ROUND(
        (Total_Profit - Previous_Year_Profit)
        / NULLIF(ABS(Previous_Year_Profit), 0) * 100,
        2
    ) AS Profit_Change_Percentage

FROM Yearly_Comparison

ORDER BY Order_Year;


-- =====================================================
-- 17. PROFIT MARGIN RANKING BY SUB-CATEGORY
-- =====================================================

WITH Subcategory_Profit AS
(
    SELECT
        `Sub-Category`,

        SUM(Sales) AS Total_Sales,

        SUM(Profit) AS Total_Profit

    FROM superstore_sales

    GROUP BY `Sub-Category`
)

SELECT
    `Sub-Category`,

    ROUND(Total_Sales, 2) AS Total_Sales,

    ROUND(Total_Profit, 2) AS Total_Profit,

    ROUND(
        Total_Profit * 100 /
        NULLIF(Total_Sales, 0),
        2
    ) AS Profit_Margin,

    DENSE_RANK() OVER (
        ORDER BY
        Total_Profit / NULLIF(Total_Sales, 0) DESC
    ) AS Margin_Rank

FROM Subcategory_Profit

ORDER BY Margin_Rank;


-- =====================================================
-- 18. CITY-WISE CUSTOMER PERFORMANCE
-- =====================================================

SELECT
    City,

    COUNT(DISTINCT `Customer ID`) AS Total_Customers,

    COUNT(DISTINCT `Order ID`) AS Total_Orders,

    ROUND(SUM(Sales), 2) AS Total_Sales,

    ROUND(SUM(Profit), 2) AS Total_Profit

FROM superstore_sales

GROUP BY City

ORDER BY Total_Sales DESC

LIMIT 20;


-- =====================================================
-- 19. CUSTOMER ORDER FREQUENCY
-- =====================================================

WITH Customer_Frequency AS
(
    SELECT
        `Customer ID`,
        `Customer Name`,

        COUNT(DISTINCT `Order ID`) AS Order_Count

    FROM superstore_sales

    GROUP BY `Customer ID`, `Customer Name`
)

SELECT
    Order_Count,

    COUNT(*) AS Number_Of_Customers,

    ROUND(
        COUNT(*) * 100 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS Customer_Percentage

FROM Customer_Frequency

GROUP BY Order_Count

ORDER BY Order_Count;


-- =====================================================
-- 20. OVERALL BUSINESS PERFORMANCE SUMMARY
-- =====================================================

SELECT

    COUNT(DISTINCT `Order ID`) AS Total_Orders,

    COUNT(DISTINCT `Customer ID`) AS Total_Customers,

    COUNT(DISTINCT `Product ID`) AS Total_Products,

    ROUND(SUM(Sales), 2) AS Total_Sales,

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
-- END OF ADVANCED SQL ANALYSIS
-- =====================================================
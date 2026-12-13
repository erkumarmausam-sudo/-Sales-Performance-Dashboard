USE superstore_db;


-- =====================================================
-- 1. PROFITABILITY STATUS USING CASE
-- =====================================================

SELECT
    Category,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,

    CASE
        WHEN SUM(Profit) > 0 THEN 'Profitable'
        WHEN SUM(Profit) < 0 THEN 'Loss Making'
        ELSE 'Break Even'
    END AS Profit_Status

FROM superstore_sales
GROUP BY Category;


-- =====================================================
-- 2. DISCOUNT CLASSIFICATION
-- =====================================================

SELECT
    `Product Name`,
    Discount,

    CASE
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount <= 0.20 THEN 'Low Discount'
        WHEN Discount <= 0.40 THEN 'Medium Discount'
        ELSE 'High Discount'
    END AS Discount_Category

FROM superstore_sales;


-- =====================================================
-- 3. SALES PERFORMANCE BY REGION
-- =====================================================

SELECT
    Region,
    ROUND(SUM(Sales), 2) AS Total_Sales,

    CASE
        WHEN SUM(Sales) >= 100000 THEN 'High Sales'
        WHEN SUM(Sales) >= 50000 THEN 'Medium Sales'
        ELSE 'Low Sales'
    END AS Sales_Performance

FROM superstore_sales
GROUP BY Region;


-- =====================================================
-- 4. CATEGORY HAVING PROFIT ABOVE 10000
-- =====================================================

SELECT
    Category,
    ROUND(SUM(Profit), 2) AS Total_Profit

FROM superstore_sales
GROUP BY Category
HAVING SUM(Profit) > 10000
ORDER BY Total_Profit DESC;


-- =====================================================
-- 5. SUB-CATEGORIES WITH SALES ABOVE 25000
-- =====================================================

SELECT
    `Sub-Category`,
    ROUND(SUM(Sales), 2) AS Total_Sales

FROM superstore_sales
GROUP BY `Sub-Category`
HAVING SUM(Sales) > 25000
ORDER BY Total_Sales DESC;


-- =====================================================
-- 6. CUSTOMERS WITH SALES ABOVE AVERAGE
-- SUBQUERY
-- =====================================================

SELECT
    `Customer Name`,
    ROUND(SUM(Sales), 2) AS Total_Sales

FROM superstore_sales
GROUP BY `Customer Name`

HAVING SUM(Sales) >
(
    SELECT AVG(Customer_Sales)
    FROM
    (
        SELECT
            SUM(Sales) AS Customer_Sales
        FROM superstore_sales
        GROUP BY `Customer ID`
    ) AS Customer_Totals
)

ORDER BY Total_Sales DESC;


-- =====================================================
-- 7. PRODUCTS WITH ABOVE-AVERAGE SALES
-- =====================================================

SELECT
    `Product Name`,
    ROUND(SUM(Sales), 2) AS Total_Sales

FROM superstore_sales
GROUP BY `Product Name`

HAVING SUM(Sales) >
(
    SELECT AVG(Product_Sales)
    FROM
    (
        SELECT
            SUM(Sales) AS Product_Sales
        FROM superstore_sales
        GROUP BY `Product ID`
    ) AS Product_Totals
)

ORDER BY Total_Sales DESC;


-- =====================================================
-- 8. TOP 5 CUSTOMERS USING RANK()
-- WINDOW FUNCTION
-- =====================================================

SELECT *
FROM
(
    SELECT
        `Customer Name`,
        ROUND(SUM(Sales), 2) AS Total_Sales,

        RANK() OVER (
            ORDER BY SUM(Sales) DESC
        ) AS Sales_Rank

    FROM superstore_sales
    GROUP BY `Customer ID`, `Customer Name`

) AS Customer_Ranking

WHERE Sales_Rank <= 5;


-- =====================================================
-- 9. CATEGORY-WISE PRODUCT RANKING
-- =====================================================

SELECT *
FROM
(
    SELECT
        Category,
        `Sub-Category`,
        ROUND(SUM(Sales), 2) AS Total_Sales,

        DENSE_RANK() OVER (
            PARTITION BY Category
            ORDER BY SUM(Sales) DESC
        ) AS Category_Rank

    FROM superstore_sales
    GROUP BY Category, `Sub-Category`

) AS Ranked_Products

ORDER BY Category, Category_Rank;


-- =====================================================
-- 10. REGION-WISE SALES RANKING
-- =====================================================

SELECT
    Region,
    ROUND(SUM(Sales), 2) AS Total_Sales,

    RANK() OVER (
        ORDER BY SUM(Sales) DESC
    ) AS Region_Rank

FROM superstore_sales
GROUP BY Region;


-- =====================================================
-- 11. COMMON TABLE EXPRESSION (CTE)
-- CATEGORY PERFORMANCE
-- =====================================================

WITH Category_Analysis AS
(
    SELECT
        Category,
        SUM(Sales) AS Total_Sales,
        SUM(Profit) AS Total_Profit

    FROM superstore_sales
    GROUP BY Category
)

SELECT
    Category,
    ROUND(Total_Sales, 2) AS Total_Sales,
    ROUND(Total_Profit, 2) AS Total_Profit

FROM Category_Analysis

ORDER BY Total_Sales DESC;


-- =====================================================
-- 12. CTE: CUSTOMER PERFORMANCE
-- =====================================================

WITH Customer_Analysis AS
(
    SELECT
        `Customer ID`,
        `Customer Name`,
        SUM(Sales) AS Total_Sales,
        SUM(Profit) AS Total_Profit

    FROM superstore_sales

    GROUP BY `Customer ID`, `Customer Name`
)

SELECT
    `Customer Name`,
    ROUND(Total_Sales, 2) AS Total_Sales,
    ROUND(Total_Profit, 2) AS Total_Profit

FROM Customer_Analysis

ORDER BY Total_Profit DESC

LIMIT 10;


-- =====================================================
-- 13. MONTH-WISE SALES ANALYSIS
-- =====================================================

SELECT
    YEAR(`Order Date`) AS Order_Year,
    MONTH(`Order Date`) AS Order_Month,
    MONTHNAME(`Order Date`) AS Month_Name,

    ROUND(SUM(Sales), 2) AS Total_Sales

FROM superstore_sales

GROUP BY
    YEAR(`Order Date`),
    MONTH(`Order Date`),
    MONTHNAME(`Order Date`)

ORDER BY Order_Year, Order_Month;


-- =====================================================
-- 14. PROFIT MARGIN BY CATEGORY
-- =====================================================

SELECT
    Category,

    ROUND(SUM(Sales), 2) AS Total_Sales,

    ROUND(SUM(Profit), 2) AS Total_Profit,

    ROUND(
        (SUM(Profit) / NULLIF(SUM(Sales), 0)) * 100,
        2
    ) AS Profit_Margin_Percentage

FROM superstore_sales

GROUP BY Category

ORDER BY Profit_Margin_Percentage DESC;


-- =====================================================
-- 15. CONDITIONAL AGGREGATION
-- =====================================================

SELECT
    Region,

    ROUND(
        SUM(CASE
            WHEN Profit > 0 THEN Sales
            ELSE 0
        END), 2
    ) AS Sales_From_Profitable_Records,

    ROUND(
        SUM(CASE
            WHEN Profit < 0 THEN Sales
            ELSE 0
        END), 2
    ) AS Sales_From_Loss_Making_Records

FROM superstore_sales

GROUP BY Region;


-- =====================================================
-- 16. CUSTOMER SEGMENT PERFORMANCE
-- =====================================================

SELECT
    Segment,

    COUNT(DISTINCT `Customer ID`) AS Total_Customers,

    COUNT(DISTINCT `Order ID`) AS Total_Orders,

    ROUND(SUM(Sales), 2) AS Total_Sales,

    ROUND(SUM(Profit), 2) AS Total_Profit

FROM superstore_sales

GROUP BY Segment

ORDER BY Total_Sales DESC;


-- =====================================================
-- 17. SHIPPING DAYS ANALYSIS
-- =====================================================

SELECT
    `Ship Mode`,

    ROUND(AVG(`Delivery Days`), 2) AS Average_Delivery_Days,

    MIN(`Delivery Days`) AS Minimum_Delivery_Days,

    MAX(`Delivery Days`) AS Maximum_Delivery_Days

FROM superstore_sales

GROUP BY `Ship Mode`

ORDER BY Average_Delivery_Days;


-- =====================================================
-- 18. SALES CONTRIBUTION BY REGION
-- =====================================================

SELECT
    Region,

    ROUND(SUM(Sales), 2) AS Total_Sales,

    ROUND(
        SUM(Sales) * 100 /
        (SELECT SUM(Sales) FROM superstore_sales),
        2
    ) AS Sales_Contribution_Percentage

FROM superstore_sales

GROUP BY Region

ORDER BY Sales_Contribution_Percentage DESC;


-- =====================================================
-- 19. YEARLY PROFIT RANKING
-- =====================================================

SELECT
    Order_Year,
    Total_Profit,

    DENSE_RANK() OVER (
        ORDER BY Total_Profit DESC
    ) AS Profit_Rank

FROM
(
    SELECT
        YEAR(`Order Date`) AS Order_Year,
        ROUND(SUM(Profit), 2) AS Total_Profit

    FROM superstore_sales

    GROUP BY YEAR(`Order Date`)

) AS Yearly_Profit;


-- =====================================================
-- 20. CUSTOMER SALES CLASSIFICATION
-- =====================================================

SELECT
    `Customer Name`,
    ROUND(SUM(Sales), 2) AS Total_Sales,

    CASE
        WHEN SUM(Sales) >= 5000 THEN 'High Value'
        WHEN SUM(Sales) >= 2000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS Customer_Category

FROM superstore_sales

GROUP BY `Customer ID`, `Customer Name`

ORDER BY Total_Sales DESC;


-- =====================================================
-- END OF INTERMEDIATE SQL ANALYSIS
-- =====================================================
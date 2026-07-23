-- ============================================================================
-- SUPERSTORE SALES ANALYTICS - POSTGRESQL QUERIES
-- ============================================================================
-- 
-- Project: Superstore Sales Analytics Dashboard
-- Database: PostgreSQL
-- Data Source: Sample - Superstore.csv
-- Purpose: Extract insights for Power BI visualization
-- 
-- NOTE: Run these queries in order for best results
-- Each query extracts data for specific Power BI visualizations
--
-- ============================================================================


-- ============================================================================
-- SETUP: CREATE TABLE FROM CSV
-- ============================================================================
-- Run this first to create the Superstore table
-- 
-- Method 1: Using COPY (Recommended)
-- ============================================================================

CREATE TABLE Superstore (
    Row_ID INTEGER PRIMARY KEY,
    Order_ID VARCHAR(50),
    Order_Date VARCHAR(20),
    Ship_Date VARCHAR(20),
    Ship_Mode VARCHAR(50),
    Customer_ID VARCHAR(50),
    Customer_Name VARCHAR(100),
    Segment VARCHAR(50),
    Country VARCHAR(50),
    City VARCHAR(100),
    State VARCHAR(50),
    Region VARCHAR(50),
    Category VARCHAR(50),
    Sub_Category VARCHAR(50),
    Product_Name VARCHAR(200),
    Sales DECIMAL(10,2),
    Quantity INTEGER,
    Discount DECIMAL(10,4),
    Profit DECIMAL(10,2),
    Row_ID_dup INTEGER
);

-- Copy CSV data into table (adjust file path as needed)
COPY Superstore FROM '/path/to/Sample - Superstore.csv' 
WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', ENCODING 'LATIN1');

-- Create indexes for performance
CREATE INDEX idx_order_id ON Superstore(Order_ID);
CREATE INDEX idx_customer_id ON Superstore(Customer_ID);
CREATE INDEX idx_category ON Superstore(Category);
CREATE INDEX idx_region ON Superstore(Region);
CREATE INDEX idx_segment ON Superstore(Segment);
CREATE INDEX idx_order_date ON Superstore(Order_Date);

-- Verify data loaded successfully
SELECT COUNT(*) as total_records FROM Superstore;



-- ============================================================================
-- QUERY 1: TOTAL OVERVIEW
-- ============================================================================
-- Purpose: Display overall business metrics at a glance
-- Powers: Descriptive Statistics page (KPI cards)
-- 
-- Data Retrieved:
--   - Total Records: Total number of transactions
--   - Unique Orders: Count of distinct orders
--   - Unique Customers: Count of distinct customers
--   - Unique Products: Count of distinct products
--   - Total Sales: Sum of all revenue
--   - Total Profit: Sum of all profit
--   - Profit Margin: Overall profitability percentage
--
-- Business Value: Quick overview of business performance
-- ============================================================================

SELECT 
    COUNT(*) as Total_Records,
    COUNT(DISTINCT Order_ID) as Unique_Orders,
    COUNT(DISTINCT Customer_ID) as Unique_Customers,
    COUNT(DISTINCT Product_Name) as Unique_Products,
    ROUND(SUM(Sales)::NUMERIC, 2) as Total_Sales,
    ROUND(SUM(Profit)::NUMERIC, 2) as Total_Profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::NUMERIC, 2) as Profit_Margin_Percent
FROM Superstore;

-- ============================================================================
-- QUERY 2: SALES BY REGION
-- ============================================================================
-- Purpose: Analyze sales performance across geographic regions
-- Powers: Executive Dashboard (regional chart), Univariate Analysis
-- 
-- Data Retrieved:
--   - Region: East, West, South, Central
--   - Order Count: Number of orders per region
--   - Unique Customers: Number of customers per region
--   - Total Sales: Revenue per region
--   - Total Profit: Profit per region
--   - Profit Margin: Profitability percentage per region
--
-- Business Value: Identify best and worst performing regions
-- ============================================================================

SELECT 
    Region,
    COUNT(*) as Order_Count,
    COUNT(DISTINCT Customer_ID) as Customers,
    ROUND(SUM(Sales)::NUMERIC, 2) as Total_Sales,
    ROUND(SUM(Profit)::NUMERIC, 2) as Total_Profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::NUMERIC, 2) as Profit_Margin
FROM Superstore
GROUP BY Region
ORDER BY Total_Sales DESC;

-- ============================================================================
-- QUERY 3: SALES BY CATEGORY
-- ============================================================================
-- Purpose: Analyze sales performance across product categories
-- Powers: Executive Dashboard, Univariate Analysis
-- 
-- Data Retrieved:
--   - Category: Product categories (Furniture, Technology, Office Supplies)
--   - Order Count: Number of orders per category
--   - Total Sales: Revenue per category
--   - Total Profit: Profit per category
--   - Profit Margin: Profitability percentage per category
--   - Average Sales: Average revenue per order
--
-- Business Value: Understand product category performance
-- ============================================================================

SELECT 
    Category,
    COUNT(*) as Order_Count,
    ROUND(SUM(Sales)::NUMERIC, 2) as Total_Sales,
    ROUND(SUM(Profit)::NUMERIC, 2) as Total_Profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::NUMERIC, 2) as Profit_Margin,
    ROUND(AVG(Sales)::NUMERIC, 2) as Average_Sales
FROM Superstore
GROUP BY Category
ORDER BY Total_Sales DESC;

-- ============================================================================
-- QUERY 4: SALES BY SEGMENT
-- ============================================================================
-- Purpose: Analyze sales by customer segment
-- Powers: Executive Dashboard (segment visualization)
-- 
-- Data Retrieved:
--   - Segment: Consumer, Corporate, Home Office
--   - Order Count: Number of orders per segment
--   - Unique Customers: Number of customers per segment
--   - Total Sales: Revenue per segment
--   - Total Profit: Profit per segment
--   - Average Order Value: Average revenue per order
--
-- Business Value: Identify most valuable customer segments
-- ============================================================================

SELECT 
    Segment,
    COUNT(*) as Order_Count,
    COUNT(DISTINCT Customer_ID) as Unique_Customers,
    ROUND(SUM(Sales)::NUMERIC, 2) as Total_Sales,
    ROUND(SUM(Profit)::NUMERIC, 2) as Total_Profit,
    ROUND(AVG(Sales)::NUMERIC, 2) as Average_Order_Value
FROM Superstore
GROUP BY Segment
ORDER BY Total_Sales DESC;

-- ============================================================================
-- QUERY 5: TOP 10 PRODUCTS
-- ============================================================================
-- Purpose: Identify best-selling products
-- Powers: Executive Dashboard
-- 
-- Data Retrieved:
--   - Product Name: Product identifier
--   - Category & Sub-Category: Product classification
--   - Order Count: Number of orders
--   - Total Sales: Revenue per product
--   - Total Profit: Profit per product
--   - Profit Margin: Profitability percentage
--
-- Business Value: Focus inventory and marketing on top performers
-- ============================================================================

SELECT 
    Product_Name,
    Category,
    Sub_Category,
    COUNT(*) as Orders_Count,
    ROUND(SUM(Sales)::NUMERIC, 2) as Total_Sales,
    ROUND(SUM(Profit)::NUMERIC, 2) as Total_Profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::NUMERIC, 2) as Profit_Margin
FROM Superstore
GROUP BY Product_Name, Category, Sub_Category
ORDER BY Total_Sales DESC
LIMIT 10;

-- ============================================================================
-- QUERY 6: LOSS-MAKING PRODUCTS
-- ============================================================================
-- Purpose: Identify unprofitable products
-- Powers: Analysis and optimization
-- 
-- Data Retrieved:
--   - Product Name: Product identifier
--   - Category & Sub-Category: Product classification
--   - Order Count: Number of orders
--   - Total Sales: Revenue per product
--   - Total Loss: Negative profit (loss) per product
--   - Avg Loss Per Order: Average loss per transaction
--
-- Business Value: Stop or revise unprofitable products
-- ============================================================================

SELECT 
    Product_Name,
    Category,
    Sub_Category,
    COUNT(*) as Orders_Count,
    ROUND(SUM(Sales)::NUMERIC, 2) as Total_Sales,
    ROUND(SUM(Profit)::NUMERIC, 2) as Total_Loss,
    ROUND(AVG(Profit)::NUMERIC, 2) as Avg_Loss_Per_Order
FROM Superstore
WHERE Profit < 0
GROUP BY Product_Name, Category, Sub_Category
ORDER BY Total_Loss ASC
LIMIT 15;

-- ============================================================================
-- QUERY 7: TOP 20 CUSTOMERS
-- ============================================================================
-- Purpose: Identify high-value customers
-- Powers: Customer Analysis Dashboard
-- 
-- Data Retrieved:
--   - Customer ID & Name: Customer identifier
--   - Segment & Location: Customer classification
--   - Order Count: Number of orders per customer
--   - Total Sales: Revenue per customer
--   - Total Profit: Profit per customer
--   - Average Order Value: Average revenue per transaction
--
-- Business Value: Target loyalty programs at high-value customers
-- ============================================================================

SELECT 
    Customer_ID,
    Customer_Name,
    Segment,
    City,
    State,
    COUNT(*) as Order_Count,
    ROUND(SUM(Sales)::NUMERIC, 2) as Total_Sales,
    ROUND(SUM(Profit)::NUMERIC, 2) as Total_Profit,
    ROUND(AVG(Sales)::NUMERIC, 2) as Average_Order_Value
FROM Superstore
GROUP BY Customer_ID, Customer_Name, Segment, City, State
ORDER BY Total_Sales DESC
LIMIT 20;

-- ============================================================================
-- QUERY 8: DISCOUNT IMPACT ANALYSIS
-- ============================================================================
-- Purpose: Analyze how discounts affect profitability
-- Powers: Product Analysis, Executive Dashboard
-- 
-- Data Retrieved:
--   - Discount Range: Categories of discount levels
--   - Order Count: Number of orders per discount range
--   - Total Sales: Revenue per discount range
--   - Total Profit: Profit per discount range
--   - Average Profit: Average profit per order
--   - Profit Margin: Profitability percentage
--
-- Business Value: Optimize discount strategy
-- ============================================================================

SELECT 
    CASE 
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount > 0 AND Discount <= 0.1 THEN '1-10% Discount'
        WHEN Discount > 0.1 AND Discount <= 0.2 THEN '11-20% Discount'
        ELSE 'Above 20% Discount'
    END as Discount_Range,
    COUNT(*) as Order_Count,
    ROUND(SUM(Sales)::NUMERIC, 2) as Total_Sales,
    ROUND(SUM(Profit)::NUMERIC, 2) as Total_Profit,
    ROUND(AVG(Profit)::NUMERIC, 2) as Average_Profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::NUMERIC, 2) as Profit_Margin_Percent
FROM Superstore
GROUP BY 
    CASE 
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount > 0 AND Discount <= 0.1 THEN '1-10% Discount'
        WHEN Discount > 0.1 AND Discount <= 0.2 THEN '11-20% Discount'
        ELSE 'Above 20% Discount'
    END
ORDER BY Discount_Range;

-- ============================================================================
-- QUERY 9: SALES BY REGION & CATEGORY
-- ============================================================================
-- Purpose: Cross-dimensional analysis of regions and categories
-- Powers: Bivariate Analysis
-- 
-- Data Retrieved:
--   - Region & Category: Combined dimensions
--   - Total Sales: Revenue per combination
--   - Total Profit: Profit per combination
--   - Profit Margin: Profitability percentage
--   - Order Count: Number of orders
--
-- Business Value: Identify best category-region combinations
-- ============================================================================

SELECT 
    Region,
    Category,
    ROUND(SUM(Sales)::NUMERIC, 2) as Total_Sales,
    ROUND(SUM(Profit)::NUMERIC, 2) as Total_Profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::NUMERIC, 2) as Profit_Margin,
    COUNT(*) as Order_Count
FROM Superstore
GROUP BY Region, Category
ORDER BY Total_Sales DESC;

-- ============================================================================
-- QUERY 10: SHIPPING MODE ANALYSIS
-- ============================================================================
-- Purpose: Analyze shipping method performance
-- Powers: Univariate Analysis
-- 
-- Data Retrieved:
--   - Ship Mode: Standard, First, Second, Same Day
--   - Order Count: Number of orders per mode
--   - Unique Customers: Number of customers per mode
--   - Total Sales: Revenue per mode
--   - Total Profit: Profit per mode
--   - Average Sales: Average revenue per order
--   - Profit Margin: Profitability percentage
--
-- Business Value: Evaluate shipping method profitability
-- ============================================================================

SELECT 
    Ship_Mode,
    COUNT(*) as Order_Count,
    COUNT(DISTINCT Customer_ID) as Unique_Customers,
    ROUND(SUM(Sales)::NUMERIC, 2) as Total_Sales,
    ROUND(SUM(Profit)::NUMERIC, 2) as Total_Profit,
    ROUND(AVG(Sales)::NUMERIC, 2) as Average_Sales,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::NUMERIC, 2) as Profit_Margin
FROM Superstore
GROUP BY Ship_Mode
ORDER BY Total_Sales DESC;

-- ============================================================================
-- QUERY 11: TOP 20 STATES
-- ============================================================================
-- Purpose: Geographic sales analysis by state
-- Powers: Geographic analysis
-- 
-- Data Retrieved:
--   - State: State breakdown
--   - Region: Region assignment
--   - Order Count: Number of orders
--   - Unique Customers: Number of customers
--   - Total Sales: Revenue
--   - Total Profit: Profit
--   - Profit Margin: Profitability percentage
--
-- Business Value: Identify high-potential states
-- ============================================================================

SELECT 
    State,
    Region,
    COUNT(*) as Order_Count,
    COUNT(DISTINCT Customer_ID) as Unique_Customers,
    ROUND(SUM(Sales)::NUMERIC, 2) as Total_Sales,
    ROUND(SUM(Profit)::NUMERIC, 2) as Total_Profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::NUMERIC, 2) as Profit_Margin
FROM Superstore
GROUP BY State, Region
ORDER BY Total_Sales DESC
LIMIT 20;

-- ============================================================================
-- QUERY 12: CUSTOMER SEGMENTATION
-- ============================================================================
-- Purpose: Analyze customer purchasing patterns by segment
-- Powers: Customer Analysis
-- 
-- Data Retrieved:
--   - Segment: Customer segment classification
--   - Unique Customers: Number of unique customers
--   - Total Orders: Number of orders
--   - Total Sales: Revenue
--   - Average Order Value: Average revenue per order
--   - Customer Lifetime Value: Average revenue per customer
--   - Total Profit: Profit
--
-- Business Value: Understand customer value distribution
-- ============================================================================

SELECT 
    Segment,
    COUNT(DISTINCT Customer_ID) as Unique_Customers,
    COUNT(*) as Total_Orders,
    ROUND(SUM(Sales)::NUMERIC, 2) as Total_Sales,
    ROUND(AVG(Sales)::NUMERIC, 2) as Average_Order_Value,
    ROUND((SUM(Sales) / COUNT(DISTINCT Customer_ID))::NUMERIC, 2) as Customer_Lifetime_Value,
    ROUND(SUM(Profit)::NUMERIC, 2) as Total_Profit
FROM Superstore
GROUP BY Segment
ORDER BY Total_Sales DESC;


-- ============================================================================
-- PERFORMANCE OPTIMIZATION
-- ============================================================================
-- Create these indexes for faster query execution

CREATE INDEX IF NOT EXISTS idx_order_id ON Superstore(Order_ID);
CREATE INDEX IF NOT EXISTS idx_customer_id ON Superstore(Customer_ID);
CREATE INDEX IF NOT EXISTS idx_category ON Superstore(Category);
CREATE INDEX IF NOT EXISTS idx_region ON Superstore(Region);
CREATE INDEX IF NOT EXISTS idx_segment ON Superstore(Segment);
CREATE INDEX IF NOT EXISTS idx_order_date ON Superstore(Order_Date);
CREATE INDEX IF NOT EXISTS idx_product_name ON Superstore(Product_Name);
CREATE INDEX IF NOT EXISTS idx_ship_mode ON Superstore(Ship_Mode);

-- ============================================================================
-- VERIFICATION
-- ============================================================================
-- Run these to verify data and query results

-- Check table statistics
SELECT 
    COUNT(*) as total_records,
    COUNT(DISTINCT Order_ID) as unique_orders,
    COUNT(DISTINCT Customer_ID) as unique_customers,
    MIN(Sales) as min_sales,
    MAX(Sales) as max_sales,
    ROUND(AVG(Sales)::NUMERIC, 2) as avg_sales
FROM Superstore;

-- Check for null values
SELECT 
    SUM(CASE WHEN Order_ID IS NULL THEN 1 ELSE 0 END) as null_order_id,
    SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END) as null_customer_id,
    SUM(CASE WHEN Sales IS NULL THEN 1 ELSE 0 END) as null_sales,
    SUM(CASE WHEN Profit IS NULL THEN 1 ELSE 0 END) as null_profit
FROM Superstore;

-- ============================================================================
-- END OF POSTGRESQL QUERIES
-- ============================================================================
-- 
-- Notes:
-- 1. All monetary values are rounded to 2 decimal places
-- 2. Profit margins are calculated as (Profit/Sales)*100
-- 3. Queries use NULLIF to prevent division by zero errors
-- 4. All queries are optimized for PostgreSQL
-- 5. Results can be exported to CSV for Power BI import
-- 
-- ============================================================================

-- =====================================================================
--  SALES PERFORMANCE ANALYSIS  |  SQL PHASE  (MySQL Workbench)
--  Table: sales   |   Rows: 1,00,000   |   Data: India store sales 2019-2023
-- =====================================================================
--  Pehle Python se cleaned CSV save karo (column names mein underscore):
--      df.columns = df.columns.str.replace(" ", "_").str.replace("-", "_")
--      df.to_csv("cleaned_sales_data.csv", index=False)
--  Isse SQL mein backticks ( ` ` ) lagane ki zaroorat nahi padegi.
-- =====================================================================


-- ============ TASK 1: DATABASE SETUP ============
CREATE DATABASE IF NOT EXISTS sales_analysis;
USE sales_analysis;
SHOW DATABASES;
SELECT DATABASE();

-- Table banao (pehle structure, phir data)
CREATE TABLE sales (
    Customer_ID       VARCHAR(20),
    Customer_Name     VARCHAR(50),
    Last_Name         VARCHAR(50),
    Date_of_Birth     DATE,
    Sales             DECIMAL(12,2),
    Year              INT,
    Outlet_Type       VARCHAR(20),
    City_Type         VARCHAR(20),
    Category_of_Goods VARCHAR(50),
    Region            VARCHAR(20),
    Country           VARCHAR(20),
    Segment           VARCHAR(20),
    Sales_Date        DATE,
    Order_ID          VARCHAR(20),
    Order_Date        DATE,
    Ship_Date         DATE,
    Ship_Mode         VARCHAR(30),
    State             VARCHAR(50),
    Postal_Code       INT,
    Product_ID        VARCHAR(20),
    Sub_Category      VARCHAR(50),
    Product_Name      VARCHAR(80),
    Quantity          INT,
    Discount          DECIMAL(4,2),
    Profit            DECIMAL(12,2),
    Order_Year        INT,
    Order_Month       INT,
    Delivery_Days     INT,
    Discount_Group    VARCHAR(10)
);
-- Data import: Workbench mein sales table par right-click ->
-- "Table Data Import Wizard" -> cleaned_sales_data.csv select karo.

-- Import check karo
SELECT COUNT(*) AS total_rows FROM sales;      -- 100000 aana chahiye
SELECT * FROM sales LIMIT 5;


-- ============ TASK 2: BASIC DATA EXPLORATION ============
-- Total records
SELECT COUNT(*) AS total_records FROM sales;

-- Saare columns
DESCRIBE sales;

-- Pehle 10 records
SELECT * FROM sales LIMIT 10;

-- Unique categories
SELECT DISTINCT Category_of_Goods FROM sales;

-- Unique states
SELECT DISTINCT State FROM sales ORDER BY State;

-- Kitni unique categories / states hain
SELECT COUNT(DISTINCT Category_of_Goods) AS categories,
       COUNT(DISTINCT State)             AS states
FROM sales;


-- ============ TASK 3: MAIN BUSINESS KPIs ============
SELECT SUM(Sales) AS total_sales FROM sales;
SELECT SUM(Profit) AS total_profit FROM sales;
SELECT COUNT(DISTINCT Order_ID) AS total_orders FROM sales;
SELECT SUM(Quantity) AS total_quantity FROM sales;

-- Sab KPIs ek saath (dashboard jaisa)
SELECT
    ROUND(SUM(Sales), 2)                      AS total_sales,
    ROUND(SUM(Profit), 2)                     AS total_profit,
    COUNT(DISTINCT Order_ID)                  AS total_orders,
    SUM(Quantity)                             AS total_quantity,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2)  AS profit_margin_pct
FROM sales;


-- ============ TASK 4: CATEGORY-WISE ANALYSIS ============
-- Category-wise sales aur profit
SELECT Category_of_Goods,
       ROUND(SUM(Sales), 2)                     AS total_sales,
       ROUND(SUM(Profit), 2)                    AS total_profit,
       ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS margin_pct
FROM sales
GROUP BY Category_of_Goods
ORDER BY total_sales DESC;

-- Sub-category-wise sales
SELECT Category_of_Goods, Sub_Category,
       ROUND(SUM(Sales), 2)  AS total_sales,
       ROUND(SUM(Profit), 2) AS total_profit
FROM sales
GROUP BY Category_of_Goods, Sub_Category
ORDER BY total_sales DESC;

-- Sabse zyada profit wali category
SELECT Category_of_Goods, ROUND(SUM(Profit), 2) AS total_profit
FROM sales
GROUP BY Category_of_Goods
ORDER BY total_profit DESC
LIMIT 1;

-- Sabse kam profit wali category
SELECT Category_of_Goods, ROUND(SUM(Profit), 2) AS total_profit
FROM sales
GROUP BY Category_of_Goods
ORDER BY total_profit ASC
LIMIT 1;


-- ============ TASK 5: STATE AND CITY ANALYSIS ============
-- State-wise sales aur profit
SELECT State,
       ROUND(SUM(Sales), 2)  AS total_sales,
       ROUND(SUM(Profit), 2) AS total_profit
FROM sales
GROUP BY State
ORDER BY total_sales DESC;

-- City-wise: dataset mein city naam nahi hai, sirf City_Type (Tier 1 / Tier 2 / Village)
SELECT City_Type,
       ROUND(SUM(Sales), 2)  AS total_sales,
       ROUND(SUM(Profit), 2) AS total_profit,
       COUNT(*)              AS orders
FROM sales
GROUP BY City_Type
ORDER BY total_sales DESC;

-- Top 10 states by sales (dataset mein 10 hi states hain)
SELECT State, ROUND(SUM(Sales), 2) AS total_sales
FROM sales
GROUP BY State
ORDER BY total_sales DESC
LIMIT 10;

-- Sabse kam perform karne wale 3 states
SELECT State, ROUND(SUM(Sales), 2) AS total_sales
FROM sales
GROUP BY State
ORDER BY total_sales ASC
LIMIT 3;


-- ============ TASK 6: TIME-BASED ANALYSIS ============
-- Year-wise sales aur profit
SELECT Order_Year,
       ROUND(SUM(Sales), 2)  AS total_sales,
       ROUND(SUM(Profit), 2) AS total_profit
FROM sales
GROUP BY Order_Year
ORDER BY Order_Year;

-- Month-wise sales (sabhi saalon ko jod kar)
SELECT Order_Month, MONTHNAME(Order_Date) AS month_name,
       ROUND(SUM(Sales), 2) AS total_sales
FROM sales
GROUP BY Order_Month, MONTHNAME(Order_Date)
ORDER BY Order_Month;

-- Monthly trend (har saal ka har mahina)
SELECT Order_Year, Order_Month,
       ROUND(SUM(Sales), 2)  AS total_sales,
       ROUND(SUM(Profit), 2) AS total_profit
FROM sales
GROUP BY Order_Year, Order_Month
ORDER BY Order_Year, Order_Month;


-- ============ TASK 7: PRODUCT ANALYSIS ============
-- NOTE: Product_ID har row mein alag hai, isliye Product_Name par group karte hain.
-- Top 10 selling products (sales ke hisaab se)
SELECT Product_Name, ROUND(SUM(Sales), 2) AS total_sales, SUM(Quantity) AS qty
FROM sales
GROUP BY Product_Name
ORDER BY total_sales DESC
LIMIT 10;

-- Top 10 profitable products
SELECT Product_Name, ROUND(SUM(Profit), 2) AS total_profit
FROM sales
GROUP BY Product_Name
ORDER BY total_profit DESC
LIMIT 10;

-- Lowest selling products
SELECT Product_Name, ROUND(SUM(Sales), 2) AS total_sales
FROM sales
GROUP BY Product_Name
ORDER BY total_sales ASC
LIMIT 10;

-- Quantity analysis (sub-category ke hisaab se)
SELECT Sub_Category, SUM(Quantity) AS total_qty
FROM sales
GROUP BY Sub_Category
ORDER BY total_qty DESC;


-- ============ TASK 8: DISCOUNT ANALYSIS ============
-- Discount group-wise sales aur profit
SELECT Discount_Group,
       ROUND(SUM(Sales), 2)  AS total_sales,
       ROUND(SUM(Profit), 2) AS total_profit,
       COUNT(*)              AS orders
FROM sales
GROUP BY Discount_Group
ORDER BY Discount_Group;

-- Average discount
SELECT ROUND(AVG(Discount) * 100, 2) AS avg_discount_pct FROM sales;

-- Discount ka profit par asar (average profit per order)
SELECT Discount_Group,
       ROUND(AVG(Sales), 2)  AS avg_sales,
       ROUND(AVG(Profit), 2) AS avg_profit
FROM sales
GROUP BY Discount_Group
ORDER BY Discount_Group;

-- CASE WHEN: discount ko High / Medium / Low mein baantna
SELECT CASE
           WHEN Discount >= 0.35 THEN 'High'
           WHEN Discount >= 0.15 THEN 'Medium'
           ELSE 'Low'
       END AS discount_level,
       COUNT(*)              AS orders,
       ROUND(AVG(Profit), 2) AS avg_profit
FROM sales
GROUP BY discount_level
ORDER BY avg_profit DESC;


-- ============ TASK 9: CUSTOMER ANALYSIS ============
-- Total unique customers
SELECT COUNT(DISTINCT Customer_ID) AS unique_customers FROM sales;

-- Top 10 customers by sales
-- NOTE: is dataset mein har Customer_ID sirf ek baar aaya hai, isliye ye "top 10 orders" jaisa hai
SELECT Customer_ID, Customer_Name, Last_Name, ROUND(SUM(Sales), 2) AS total_sales
FROM sales
GROUP BY Customer_ID, Customer_Name, Last_Name
ORDER BY total_sales DESC
LIMIT 10;

-- Customer segment analysis
SELECT Segment,
       COUNT(*)               AS orders,
       ROUND(SUM(Sales), 2)   AS total_sales,
       ROUND(SUM(Profit), 2)  AS total_profit,
       ROUND(AVG(Sales), 2)   AS avg_order_value
FROM sales
GROUP BY Segment;

-- Purchasing behaviour: kaunsa Segment kaunsi Category zyada khareedta hai
SELECT Segment, Category_of_Goods, ROUND(SUM(Sales), 2) AS total_sales
FROM sales
GROUP BY Segment, Category_of_Goods
ORDER BY Segment, total_sales DESC;


-- ============ TASK 10: ADVANCED SQL ============
-- 1) GROUP BY + HAVING: wo sub-categories jinki total sales 10 crore (100000000) se zyada hai
SELECT Sub_Category, ROUND(SUM(Sales), 2) AS total_sales
FROM sales
GROUP BY Sub_Category
HAVING SUM(Sales) > 100000000
ORDER BY total_sales DESC;

-- 2) Subquery: wo states jinki sales overall state-average se zyada hai
SELECT State, ROUND(SUM(Sales), 2) AS total_sales
FROM sales
GROUP BY State
HAVING SUM(Sales) > (SELECT SUM(Sales) / COUNT(DISTINCT State) FROM sales)
ORDER BY total_sales DESC;

-- 3) CTE: state-wise summary ko temporary table ki tarah use karna
WITH state_summary AS (
    SELECT State,
           SUM(Sales)  AS total_sales,
           SUM(Profit) AS total_profit
    FROM sales
    GROUP BY State
)
SELECT State,
       ROUND(total_sales, 2)                    AS total_sales,
       ROUND(total_profit / total_sales * 100, 2) AS margin_pct
FROM state_summary
ORDER BY margin_pct DESC;

-- 4) Window function RANK(): states ko sales ke hisaab se rank karna
SELECT State,
       ROUND(SUM(Sales), 2) AS total_sales,
       RANK() OVER (ORDER BY SUM(Sales) DESC) AS sales_rank
FROM sales
GROUP BY State;

-- 5) Har category ke andar top 3 sub-categories (RANK + PARTITION BY)
WITH sub_sales AS (
    SELECT Category_of_Goods, Sub_Category, SUM(Sales) AS total_sales
    FROM sales
    GROUP BY Category_of_Goods, Sub_Category
)
SELECT * FROM (
    SELECT Category_of_Goods, Sub_Category,
           ROUND(total_sales, 2) AS total_sales,
           RANK() OVER (PARTITION BY Category_of_Goods ORDER BY total_sales DESC) AS rnk
    FROM sub_sales
) ranked
WHERE rnk <= 3;

-- 6) LAG(): pichle saal se sales kitni badhi / ghati
WITH yearly AS (
    SELECT Order_Year, SUM(Sales) AS total_sales
    FROM sales
    GROUP BY Order_Year
)
SELECT Order_Year,
       ROUND(total_sales, 2) AS total_sales,
       ROUND((total_sales - LAG(total_sales) OVER (ORDER BY Order_Year))
             / LAG(total_sales) OVER (ORDER BY Order_Year) * 100, 2) AS growth_pct
FROM yearly;

-- 7) JOIN: dataset ek hi table hai, isliye JOIN ki zaroorat nahi.
--    Practice ke liye state-summary table banakar original table se jodte hain:
CREATE TABLE state_target AS
SELECT State, ROUND(AVG(Sales), 2) AS avg_order_sales FROM sales GROUP BY State;

SELECT s.State, COUNT(*) AS orders, t.avg_order_sales
FROM sales s
JOIN state_target t ON s.State = t.State
GROUP BY s.State, t.avg_order_sales;


-- ============ TASK 11: EXPORT RESULTS FOR POWER BI ============
-- Query chalao -> neeche Result Grid mein "Export" button -> CSV save karo.
-- In 4 queries ke results export karna:

-- (a) category_summary.csv
SELECT Category_of_Goods, Sub_Category, ROUND(SUM(Sales),2) AS total_sales,
       ROUND(SUM(Profit),2) AS total_profit, SUM(Quantity) AS quantity
FROM sales GROUP BY Category_of_Goods, Sub_Category;

-- (b) state_summary.csv
SELECT State, Region, ROUND(SUM(Sales),2) AS total_sales, ROUND(SUM(Profit),2) AS total_profit
FROM sales GROUP BY State, Region;

-- (c) monthly_summary.csv
SELECT Order_Year, Order_Month, ROUND(SUM(Sales),2) AS total_sales, ROUND(SUM(Profit),2) AS total_profit
FROM sales GROUP BY Order_Year, Order_Month ORDER BY Order_Year, Order_Month;

-- (d) discount_summary.csv
SELECT Discount_Group, ROUND(AVG(Sales),2) AS avg_sales, ROUND(AVG(Profit),2) AS avg_profit
FROM sales GROUP BY Discount_Group;
-- ================================ END ================================
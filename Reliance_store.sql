--CREATE TABLE 

CREATE TABLE SalesTransactions (
    TransactionID      SERIAL PRIMARY KEY,
    SalesDate          DATE,
    PurchaseDate       DATE,
    ProductID          VARCHAR(20),  -- changed from INTEGER
    ProductName        VARCHAR(100),
    Category           VARCHAR(50),
    Supplier           VARCHAR(100),
    SupplyLocation     VARCHAR(100),
    Region             VARCHAR(50),
    SalesQty           INTEGER,
    SalesPricePer      INTEGER,
    CostPricePer       INTEGER,
    SalesAmount        INTEGER,
    CostAmount         INTEGER,
    Profit             INTEGER,
    StockAvailable     INTEGER,
    ReturnQty          INTEGER,
    PaymentMethod      VARCHAR(50),
    OrderStatus        VARCHAR(50)
);

--RUN TABLE
SELECT * FROM SalesTransactions;


--drop table
DROP TABLE IF EXISTS SalesTransactions;



-- Retrive the total number of order place
SELECT COUNT(*) AS total_orders
FROM SalesTransactions;


-- calculate the total revenue generated of clothing, electronics, furniture
SELECT Category, SUM(SalesAmount) AS total_revenue
FROM SalesTransactions
WHERE Category IN ('Clothing', 'Electronics', 'Furniture')
GROUP BY Category
ORDER BY total_revenue DESC;


--identified the highest priced product
SELECT ProductName, SalesPricePer
FROM SalesTransactions
ORDER BY SalesPricePer DESC
LIMIT 1;


--list the top 5 most saling product along with their quantities
SELECT ProductName, SUM(SalesQty) AS total_quantity_sold
FROM SalesTransactions
GROUP BY ProductName
ORDER BY total_quantity_sold DESC
LIMIT 5;

--list the top 5 most saling product along with their quantities and revenue
SELECT 
  ProductName, 
  SUM(SalesQty) AS total_quantity_sold,
  SUM(SalesAmount) AS total_revenue
FROM SalesTransactions
GROUP BY ProductName
ORDER BY total_quantity_sold DESC
LIMIT 5;


--Profit margin % per product, supplier, category
SELECT 
  ProductName,
  ROUND(SUM(Profit) * 100.0 / NULLIF(SUM(SalesAmount), 0), 2) AS profit_margin_percent
FROM SalesTransactions
GROUP BY ProductName
ORDER BY profit_margin_percent DESC;


--Contribution % of each product/category in total profit (Pareto 80/20 analysis)
SELECT 
  ProductName,
  SUM(Profit) AS product_profit,
  ROUND(SUM(Profit) * 100.0 / NULLIF((SELECT SUM(Profit) FROM SalesTransactions), 0), 2) AS contribution_percent
FROM SalesTransactions
GROUP BY ProductName
ORDER BY contribution_percent DESC;


--REturnt Rate %
SELECT 
  ProductName,
  SUM(ReturnQty) AS total_returns,
  SUM(SalesQty) AS total_sales,
  ROUND(SUM(ReturnQty) * 100.0 / NULLIF(SUM(SalesQty), 0), 2) AS return_rate_percent
FROM SalesTransactions
GROUP BY ProductName
ORDER BY return_rate_percent DESC;



--Orders with cancelled and pending
SELECT *
FROM SalesTransactions
WHERE OrderStatus IN ('Cancelled', 'Pending');


--Orders with cancelled total revenue

SELECT 
  SUM(SalesAmount) AS cancelled_order_revenue
FROM SalesTransactions
WHERE OrderStatus = 'Cancelled';


--Orders with cancelled total profit
SELECT 
  SUM(Profit) AS cancelled_order_revenue
FROM SalesTransactions
WHERE OrderStatus = 'Cancelled';




--Fast-moving vs slow-moving products
SELECT 
  ProductName,
  SUM(SalesQty) AS total_quantity_sold
FROM SalesTransactions
GROUP BY ProductName
ORDER BY total_quantity_sold DESC;


--Days of stock left
SELECT
  ProductName,
  AVG(StockAvailable) AS current_stock,
  ROUND(SUM(SalesQty) / 30.0, 2) AS avg_daily_sales,
  ROUND(AVG(StockAvailable) / NULLIF(SUM(SalesQty) / 30.0, 0), 2) AS days_of_stock_left
FROM SalesTransactions
GROUP BY ProductName
ORDER BY days_of_stock_left ASC;


--Which suppliers give best cost-to-profit ratio
SELECT 
  Supplier,
  SUM(CostAmount) AS total_cost,
  SUM(Profit) AS total_profit,
  ROUND(SUM(CostAmount)::numeric / NULLIF(SUM(Profit), 0), 2) AS cost_to_profit_ratio
FROM SalesTransactions
GROUP BY Supplier
ORDER BY cost_to_profit_ratio ASC;


--Purchase vs Sales gap (avg days between PurchaseDate and SalesDate
SELECT 
  ProductName,
  ROUND(AVG(SalesDate - PurchaseDate), 2) AS avg_days_gap
FROM SalesTransactions
WHERE SalesDate IS NOT NULL AND PurchaseDate IS NOT NULL
GROUP BY ProductName
ORDER BY avg_days_gap ASC;


--top 5 product by profit magine
SELECT 
  ProductName,
  SUM(Profit) AS total_profit,
  SUM(SalesAmount) AS total_sales,
  ROUND(SUM(Profit) * 100.0 / NULLIF(SUM(SalesAmount), 0), 2) AS profit_margin_percent
FROM SalesTransactions
GROUP BY ProductName
ORDER BY profit_margin_percent DESC
LIMIT 5;




--CASE WHEN → Categorize profit as "High / Medium / Low"
SELECT 
  ProductName,
  SUM(Profit) AS total_profit,
  CASE 
    WHEN SUM(Profit) >= 100000 THEN 'High'
    WHEN SUM(Profit) BETWEEN 30000 AND 99999 THEN 'Medium'
    ELSE 'Low'
  END AS profit_category
FROM SalesTransactions
GROUP BY ProductName
ORDER BY total_profit DESC;




--Window Functions → Running total, Moving Average Sales, Rank products by sales.
SELECT 
  ProductName,
  SalesDate,
  SalesQty,
  SUM(SalesQty) OVER (PARTITION BY ProductName ORDER BY SalesDate) AS running_total_qty
FROM SalesTransactions
ORDER BY ProductName, SalesDate;

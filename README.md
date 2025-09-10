# SQL-PROJECT
# 📊 **Sales Transactions SQL Project**

## 📝 **Project Overview**
This project is an **end-to-end SQL case study** built on a sample sales dataset.  
The analysis was performed using **PostgreSQL**, and queries were written with the assistance of **GitHub Copilot**, showcasing the use of **AI-powered coding tools** for faster development and clean query generation.  

The goal was to analyze **sales, revenue, profit, returns, and supplier performance** to generate actionable business insights.

---

## 🗂️ **Dataset Information**
The dataset contains **transaction-level details** of sales including:  
- Transaction ID  
- Sales Date & Purchase Date  
- Product Information (ID, Name, Category)  
- Supplier & Region  
- Sales Quantity, Sales Price, Cost Price  
- Revenue, Cost, Profit  
- Stock Availability & Return Quantity  
- Payment Method & Order Status  

---

## 🛠️ **SQL Queries & Business Insights**


### **1. Total Orders Placed**
```sql
SELECT COUNT(*) AS total_orders
FROM SalesTransactions;


### **2. Revenue by Category**
SELECT Category, SUM(SalesAmount) AS total_revenue
FROM SalesTransactions
WHERE Category IN ('Clothing', 'Electronics', 'Furniture')
GROUP BY Category
ORDER BY total_revenue DESC;

### **3. Highest Priced Product**
SELECT ProductName, SalesPricePer
FROM SalesTransactions
ORDER BY SalesPricePer DESC
LIMIT 1;

### **4. Top 5 Most Selling Products (by Quantity)**
SELECT ProductName, SUM(SalesQty) AS total_quantity_sold
FROM SalesTransactions
GROUP BY ProductName
ORDER BY total_quantity_sold DESC
LIMIT 5;

### **5. Top 5 Products (by Quantity & Revenue)**
SELECT 
  ProductName, 
  SUM(SalesQty) AS total_quantity_sold,
  SUM(SalesAmount) AS total_revenue
FROM SalesTransactions
GROUP BY ProductName
ORDER BY total_quantity_sold DESC
LIMIT 5;

### **6. Profit Margin % per Product**
SELECT 
  ProductName,
  ROUND(SUM(Profit) * 100.0 / NULLIF(SUM(SalesAmount), 0), 2) AS profit_margin_percent
FROM SalesTransactions
GROUP BY ProductName
ORDER BY profit_margin_percent DESC;

### **7. Contribution % in Total Profit (Pareto Analysis)**
SELECT 
  ProductName,
  SUM(Profit) AS product_profit,
  ROUND(SUM(Profit) * 100.0 / NULLIF((SELECT SUM(Profit) FROM SalesTransactions), 0), 2) AS contribution_percent
FROM SalesTransactions
GROUP BY ProductName
ORDER BY contribution_percent DESC;

### **8. Return Rate % per Product**
SELECT 
  ProductName,
  SUM(ReturnQty) AS total_returns,
  SUM(SalesQty) AS total_sales,
  ROUND(SUM(ReturnQty) * 100.0 / NULLIF(SUM(SalesQty), 0), 2) AS return_rate_percent
FROM SalesTransactions
GROUP BY ProductName
ORDER BY return_rate_percent DESC;

### **9. Orders with Cancelled & Pending Status**
SELECT *
FROM SalesTransactions
WHERE OrderStatus IN ('Cancelled', 'Pending');

### **10. Cancelled Order Revenue**
SELECT 
  SUM(SalesAmount) AS cancelled_order_revenue
FROM SalesTransactions
WHERE OrderStatus = 'Cancelled';

### **11. Cancelled Order Profit**
SELECT 
  SUM(Profit) AS cancelled_order_profit
FROM SalesTransactions
WHERE OrderStatus = 'Cancelled';

### **12. Fast-Moving vs Slow-Moving Products**
SELECT 
  ProductName,
  SUM(SalesQty) AS total_quantity_sold
FROM SalesTransactions
GROUP BY ProductName
ORDER BY total_quantity_sold DESC;

### **13. Days of Stock Left**
SELECT
  ProductName,
  AVG(StockAvailable) AS current_stock,
  ROUND(SUM(SalesQty) / 30.0, 2) AS avg_daily_sales,
  ROUND(AVG(StockAvailable) / NULLIF(SUM(SalesQty) / 30.0, 0), 2) AS days_of_stock_left
FROM SalesTransactions
GROUP BY ProductName
ORDER BY days_of_stock_left ASC;

### **14. Supplier Cost-to-Profit Ratio**o
SELECT 
  Supplier,
  SUM(CostAmount) AS total_cost,
  SUM(Profit) AS total_profit,
  ROUND(SUM(CostAmount)::numeric / NULLIF(SUM(Profit), 0), 2) AS cost_to_profit_ratio
FROM SalesTransactions
GROUP BY Supplier
ORDER BY cost_to_profit_ratio ASC;

### **15. Purchase vs Sales Gap (Days)**
SELECT 
  ProductName,
  ROUND(AVG(SalesDate - PurchaseDate), 2) AS avg_days_gap
FROM SalesTransactions
WHERE SalesDate IS NOT NULL AND PurchaseDate IS NOT NULL
GROUP BY ProductName
ORDER BY avg_days_gap ASC;

### **16. Top 5 Products by Profit Margin**n
SELECT 
  ProductName,
  SUM(Profit) AS total_profit,
  SUM(SalesAmount) AS total_sales,
  ROUND(SUM(Profit) * 100.0 / NULLIF(SUM(SalesAmount), 0), 2) AS profit_margin_percent
FROM SalesTransactions
GROUP BY ProductName
ORDER BY profit_margin_percent DESC
LIMIT 5;

### **17. Profit Categorization (High / Medium / Low)**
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

### **18. Window Functions (Running Total of Sales)**
SELECT 
  ProductName,
  SalesDate,
  SalesQty,
  SUM(SalesQty) OVER (PARTITION BY ProductName ORDER BY SalesDate) AS running_total_qty
FROM SalesTransactions
ORDER BY ProductName, SalesDate;

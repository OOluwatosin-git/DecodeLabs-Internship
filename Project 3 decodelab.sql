CREATE DATABASE ecommerce_db;
USE ecommerce_db;

CREATE TABLE orders (
    OrderID         VARCHAR(20)    PRIMARY KEY,
    Date            DATE,
    CustomerID      VARCHAR(20),
    Product         VARCHAR(50),
    Quantity        INT,
    UnitPrice       DECIMAL(10,2),
    TotalPrice      DECIMAL(10,2),
    ShippingAddress VARCHAR(100),
    PaymentMethod   VARCHAR(30),
    OrderStatus     VARCHAR(20),
    TrackingNumber  VARCHAR(30),
    ItemsInCart     INT,
    CouponCode      VARCHAR(20),
    ReferralSource  VARCHAR(30)
);

SELECT COUNT(*) AS TotalRows FROM orders;

-- Total Business Overview --
SELECT 
    COUNT(OrderID)            AS Total_Orders,
    ROUND(SUM(TotalPrice),2)  AS Total_Revenue,
    ROUND(AVG(TotalPrice),2)  AS Avg_Order_Value,
    ROUND(MIN(TotalPrice),2)  AS Min_Order_Value,
    ROUND(MAX(TotalPrice),2)  AS Max_Order_Value,
    COUNT(DISTINCT CustomerID) AS Unique_Customers
FROM orders;

-- Query 2 — Revenue By Order Status
-- Business Question: How much revenue are we losing to cancellations and returns?
SELECT 
    OrderStatus,
    COUNT(OrderID)                                    AS Order_Count,
    ROUND(SUM(TotalPrice),2)                          AS Total_Revenue,
    ROUND(AVG(TotalPrice),2)                          AS Avg_Order_Value,
    ROUND(SUM(TotalPrice) / 
        (SELECT SUM(TotalPrice) FROM orders) * 100,2) AS Revenue_Share_Pct
FROM orders
GROUP BY OrderStatus
ORDER BY Total_Revenue DESC;

-- Query 3 — Product Performance
-- Business Question: Which products generate the most revenue and which have the worst cancellation rates?
SELECT 
    Product,
    COUNT(OrderID)                                              AS Total_Orders,
    ROUND(SUM(TotalPrice),2)                                    AS Total_Revenue,
    ROUND(AVG(UnitPrice),2)                                     AS Avg_Unit_Price,
    SUM(CASE WHEN OrderStatus = 'Cancelled' THEN 1 ELSE 0 END)  AS Cancelled_Orders,
    SUM(CASE WHEN OrderStatus = 'Returned'  THEN 1 ELSE 0 END)  AS Returned_Orders,
    SUM(CASE WHEN OrderStatus = 'Delivered' THEN 1 ELSE 0 END)  AS Delivered_Orders,
    ROUND(SUM(CASE WHEN OrderStatus = 'Cancelled' THEN 1 ELSE 0 END) 
        / COUNT(OrderID) * 100, 2)                              AS Cancel_Rate_Pct
FROM orders
GROUP BY Product
ORDER BY Total_Revenue DESC;

-- Query 4 — Referral Source Performance
-- Business Question: Which marketing channel brings the best quality customers?
SELECT 
    ReferralSource,
    COUNT(OrderID)                                                AS Total_Orders,
    ROUND(SUM(TotalPrice),2)                                      AS Total_Revenue,
    ROUND(AVG(TotalPrice),2)                                      AS Avg_Order_Value,
    SUM(CASE WHEN OrderStatus = 'Delivered' THEN 1 ELSE 0 END)    AS Delivered_Orders,
    ROUND(SUM(CASE WHEN OrderStatus = 'Delivered' THEN 1 ELSE 0 END)
        / COUNT(OrderID) * 100, 2)                                AS Delivery_Rate_Pct
FROM orders
GROUP BY ReferralSource
ORDER BY Delivery_Rate_Pct DESC;

-- Query 5 — Year Over Year Trend
-- Business Question: Is our business growing or declining?
SELECT 
    YEAR(Date)                                                     AS Year,
    COUNT(OrderID)                                                 AS Total_Orders,
    ROUND(SUM(TotalPrice),2)                                       AS Total_Revenue,
    SUM(CASE WHEN OrderStatus = 'Delivered'  THEN 1 ELSE 0 END)   AS Delivered,
    SUM(CASE WHEN OrderStatus = 'Cancelled'  THEN 1 ELSE 0 END)   AS Cancelled,
    ROUND(SUM(CASE WHEN OrderStatus = 'Cancelled' THEN 1 ELSE 0 END)
        / COUNT(OrderID) * 100, 2)                                 AS Cancel_Rate_Pct
FROM orders
GROUP BY YEAR(Date)
ORDER BY Year;

-- Query 6 — Coupon Code Impact
-- Business Question: Are our discount codes helping or hurting the business?
SELECT 
    COALESCE(CouponCode, 'No Coupon')                              AS Coupon,
    COUNT(OrderID)                                                 AS Total_Orders,
    ROUND(SUM(TotalPrice),2)                                       AS Total_Revenue,
    ROUND(AVG(TotalPrice),2)                                       AS Avg_Order_Value,
    SUM(CASE WHEN OrderStatus = 'Cancelled' THEN 1 ELSE 0 END)    AS Cancelled_Orders,
    ROUND(SUM(CASE WHEN OrderStatus = 'Cancelled' THEN 1 ELSE 0 END)
        / COUNT(OrderID) * 100, 2)                                 AS Cancel_Rate_Pct
FROM orders
GROUP BY CouponCode
ORDER BY Total_Revenue DESC;

-- Query 7 — Payment Method Analysis
-- Business Question: Which payment methods lead to the most successful orders?
SELECT 
    PaymentMethod,
    COUNT(OrderID)                                                AS Total_Orders,
    ROUND(SUM(TotalPrice),2)                                      AS Total_Revenue,
    SUM(CASE WHEN OrderStatus = 'Delivered' THEN 1 ELSE 0 END)   AS Delivered_Orders,
    ROUND(SUM(CASE WHEN OrderStatus = 'Delivered' THEN 1 ELSE 0 END)
        / COUNT(OrderID) * 100, 2)                                AS Delivery_Rate_Pct
FROM orders
GROUP BY PaymentMethod
ORDER BY Delivery_Rate_Pct DESC;

-- Query 8 — High Value Lost Orders
-- Business Question: Which high value orders were cancelled or returned — and how much did that cost us?
SELECT 
    OrderID,
    Date,
    Product,
    Quantity,
    ROUND(TotalPrice,2)   AS Order_Value,
    OrderStatus,
    PaymentMethod,
    ReferralSource
FROM orders
WHERE OrderStatus IN ('Cancelled', 'Returned')
    AND TotalPrice > 3330.41
ORDER BY TotalPrice DESC;

-- SQL ANALYSIS — ecommerce_db.orders
-- Tool: MySQL Workbench
-- Table: orders | Rows: 1,200 | Primary Key: OrderID

-- OBJECTIVE:
-- To query the dataset and extract business insights around revenue performance, product quality, marketing effectiveness and fulfillment trends.

-- QUERIES WRITTEN: 8
-- 1. Business Overview
-- 2. Revenue by Order Status
-- 3. Product Performance
-- 4. Referral Source Analysis
-- 5. Year-over-Year Trend
-- 6. Coupon Code Impact
-- 7. Payment Method Analysis
-- 8. High Value Lost Orders

-- KEY FINDINGS:
-- Query 1 
-- "The business processed 1,200 orders generating $1,264,761.96 total revenue with an average order value of $1,053.97 across 1189 unique customers."

-- Query 3 
-- "Chair has the highest cancellation rate at 25.28% while chair leads total revenue at $195,620.11."

-- Query 4
-- "Email referral source achieves the highest delivery rate at 24% making it our most valuable marketing channel."

-- Query 5
-- "Order volume declined from 510 orders in 2023 to 459 in 2024 signalling a negative growth trend."

-- Query 6 
-- "Coupon code WINTER15 has the highest cancellation rate at 22.95% suggesting it attracts low-intent customers."

-- Query 7 
-- "Online payment method achieves the highest delivery rate at 24.42% while Gift card performs worst at 16.09%."

-- Query 8
-- "Product with high-value orders above $3,330 were either Cancelled or Returned representing significant lost premium revenue."

-- RECOMMENDATION:
-- Based on SQL analysis, the most urgent business problem is the fulfillment gap only 19% of orders are confirmed delivered while 41% are cancelled or returned. 
-- Immediate investigation into Chair cancellations (25.28%) and Tablet returns (24.02%) is recommended.
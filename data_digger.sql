CREATE DATABASE IF NOT EXISTS data_digger;
USE data_digger;

-- Drop child tables before parent tables so the script can be rerun.
DROP TABLE IF EXISTS OrderDetails;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Customers;

CREATE TABLE Customers (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(255) NOT NULL UNIQUE,
    Address VARCHAR(255) NOT NULL
);

CREATE TABLE Products (
    ProductID INT AUTO_INCREMENT PRIMARY KEY,
    ProductName VARCHAR(120) NOT NULL,
    Price DECIMAL(10, 2) NOT NULL CHECK (Price >= 0),
    Stock INT NOT NULL DEFAULT 0 CHECK (Stock >= 0)
);

CREATE TABLE Orders (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATE NOT NULL,
    TotalAmount DECIMAL(10, 2) NOT NULL CHECK (TotalAmount >= 0),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE OrderDetails (
    OrderDetailID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    SubTotal DECIMAL(10, 2) NOT NULL CHECK (SubTotal >= 0),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- Add sample customers
INSERT INTO Customers (Name, Email, Address) VALUES
('Alice', 'alice@example.com', '12 Garden Road'),
('Bob', 'bob@example.com', '8 Lake Street'),
('Alice', 'alice.j@example.com', '44 Market Lane'),
('Carla', 'carla@example.com', '5 Hill Avenue'),
('Dev', 'dev@example.com', '21 Park View');

-- Add sample products
INSERT INTO Products (ProductName, Price, Stock) VALUES
('Wireless Mouse', 799.00, 25),
('Mechanical Keyboard', 2499.00, 12),
('USB-C Hub', 1599.00, 0),
('Laptop Stand', 1199.00, 18),
('Headphones', 3499.00, 7);

-- Add sample orders
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES
(1, CURDATE() - INTERVAL 2 DAY, 1998.00),
(2, CURDATE() - INTERVAL 8 DAY, 2499.00),
(3, CURDATE() - INTERVAL 16 DAY, 1599.00),
(1, CURDATE() - INTERVAL 35 DAY, 5097.00),
(4, CURDATE() - INTERVAL 1 DAY, 3499.00);

-- Add sample order details
INSERT INTO OrderDetails (OrderID, ProductID, Quantity, SubTotal) VALUES
(1, 1, 1, 799.00),
(1, 4, 1, 1199.00),
(2, 2, 1, 2499.00),
(3, 3, 1, 1599.00),
(4, 1, 2, 1598.00),
(4, 5, 1, 3499.00),
(5, 5, 1, 3499.00);

-- CUSTOMERS

-- Retrieve all customer details
SELECT * FROM Customers;

-- Display customers named Alice
SELECT * FROM Customers
WHERE Name = 'Alice';

-- Update a customer's address
UPDATE Customers
SET Address = '99 New Road'
WHERE CustomerID = 1;

-- Delete a customer
DELETE FROM Customers
WHERE CustomerID = 5;


-- ORDERS

-- Retrieve orders made by a specific customer
SELECT * FROM Orders
WHERE CustomerID = 1;

-- Retrieve orders placed in the last 30 days
SELECT * FROM Orders
WHERE OrderDate >= CURDATE() - INTERVAL 30 DAY
  AND OrderDate <= CURDATE()
ORDER BY OrderDate DESC;

-- Find highest, lowest, and average order amount
SELECT
    MAX(TotalAmount) AS HighestOrder,
    MIN(TotalAmount) AS LowestOrder,
    AVG(TotalAmount) AS AverageOrder
FROM Orders;

-- Update an order's total amount
UPDATE Orders
SET TotalAmount = 2750.00
WHERE OrderID = 2;

-- Delete an order (delete its details first)
DELETE FROM OrderDetails
WHERE OrderID = 5;

DELETE FROM Orders
WHERE OrderID = 5;


-- PRODUCTS

-- Retrieve products sorted by price, highest first
SELECT * FROM Products
ORDER BY Price DESC;

-- Find products priced between ₹500 and ₹2000
SELECT * FROM Products
WHERE Price BETWEEN 500 AND 2000
ORDER BY Price;

-- Find the most expensive and cheapest product prices
SELECT
    MAX(Price) AS MostExpensive,
    MIN(Price) AS Cheapest
FROM Products;

-- Update a product's price
UPDATE Products
SET Price = 899.00
WHERE ProductID = 1;

-- Delete the out-of-stock product (delete its details first)
DELETE FROM OrderDetails
WHERE ProductID = 3;

DELETE FROM Products
WHERE ProductID = 3
  AND Stock = 0;


-- ORDER DETAILS

-- Retrieve details for a specific order
SELECT * FROM OrderDetails
WHERE OrderID = 1;

-- Calculate total revenue from all order details
SELECT SUM(SubTotal) AS TotalRevenue
FROM OrderDetails;

-- Retrieve the top 3 most ordered products
SELECT
    p.ProductID,
    p.ProductName,
    SUM(od.Quantity) AS UnitsOrdered
FROM OrderDetails AS od
JOIN Products AS p ON p.ProductID = od.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY UnitsOrdered DESC, p.ProductName
LIMIT 3;

-- Count how many units of a specific product have been sold
SELECT
    p.ProductID,
    p.ProductName,
    COALESCE(SUM(od.Quantity), 0) AS UnitsSold
FROM Products AS p
LEFT JOIN OrderDetails AS od ON od.ProductID = p.ProductID
WHERE p.ProductID = 1
GROUP BY p.ProductID, p.ProductName;


create database sales;
use sales;

-- Customers table
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    Name VARCHAR(100),
    Email VARCHAR(100)
);

-- Products table
CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Price DECIMAL(10, 2)
);

-- Orders table
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATE,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- OrderDetails table (line items)
CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);



-- Insert data into Customers table
INSERT INTO Customers (CustomerID, Name, Email) VALUES
(1, 'Alice Johnson', 'alice.j@email.com'),
(2, 'Bob Smith', 'bob.s@email.com'),
(3, 'Charlie Brown', 'charlie.b@email.com');

select * from Customers;

-- Insert data into Products table
INSERT INTO Products (ProductID, ProductName, Price) VALUES
(101, 'Laptop', 1200.00),
(102, 'Mouse', 25.50),
(103, 'Keyboard', 75.00),
(104, 'Monitor', 300.00),
(105, 'Webcam', 50.00);

select * from Products;

-- Insert data into Orders table
-- Note: The current date is September 26, 2025
INSERT INTO Orders (OrderID, CustomerID, OrderDate) VALUES
(1001, 1, '2025-09-20'),
(1002, 2, '2025-09-22'),
(1003, 1, '2025-09-25');

select * from Orders;

-- Insert data into OrderDetails table

INSERT INTO OrderDetails (OrderDetailID, OrderID, ProductID, Quantity) VALUES
(1, 1001, 101, 1), 
(2, 1001, 102, 1),
(3, 1002, 104, 2), 
(4, 1002, 103, 1), 
(5, 1003, 102, 2), 
(6, 1003, 105, 1); 

SELECT * FROM OrderDetails;


SELECT c.Name,
    SUM(p.Price * od.Quantity) AS TotalSpent
    FROM Customers c
    JOIN
    Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY c.CustomerID, c.Name
ORDER BY TotalSpent DESC;


SELECT O.OrderID,C.Name AS CustomerName,O.OrderDate,SUM(P.Price * OD.Quantity) AS TotalOrderValue
FROM Orders O
JOIN Customers C ON O.CustomerID = C.CustomerID
JOIN OrderDetails OD ON O.OrderID = OD.OrderID
JOIN Products P ON OD.ProductID = P.ProductID
WHERE
    O.OrderDate BETWEEN '2025-01-01' AND '2025-12-31' -- Date range filter
GROUP BY O.OrderID, C.Name, O.OrderDate
ORDER BY O.OrderDate DESC;

--executed some queries using where,orderby n joins

--now index optimization for slow queries
SELECT * FROM Orders WHERE CustomerID = 123;
 --there is no index on customerId so it will do fulln table scan
 CREATE INDEX idx_orders_customer_id ON Orders(CustomerID);


 SELECT * FROM OrderDetails WHERE OrderID = 1001;
--Problem: OrderID is a foreign key but not indexed. Foreign keys do not automatically create indexes.

CREATE INDEX idx_orderdetails_orderid ON OrderDetails(OrderID);

CREATE INDEX idx_customers_customerid ON Customers(CustomerID);
CREATE INDEX idx_orders_customerid ON Orders(CustomerID);
CREATE INDEX idx_orderdetails_productid ON OrderDetails(ProductID);
CREATE INDEX idx_products_productid ON Products(ProductID);


SET SHOWPLAN_ALL ON;
GO
SELECT c.Name, o.OrderDate, p.ProductName
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
WHERE c.CustomerID = 123;
GO
SET SHOWPLAN_ALL OFF;


SET STATISTICS IO ON;
SET STATISTICS TIME ON;



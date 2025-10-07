 use MyStore
 go

 -- Stored procedure
 -- AddOrder stored procedure
CREATE PROCEDURE AddOrder
  @CustomerID int,
  @OrderDate date,
  @TotalCost decimal(10,2)
AS
BEGIN
  INSERT INTO Orders (CustomerID, OrderDate, TotalCost)
  VALUES (@CustomerID, @OrderDate, @TotalCost);
END;
GO

-- UpdateProductStock stored procedure
CREATE PROCEDURE UpdateProductStock
  @ProductID int,
  @QuantitySold int
AS
BEGIN
  UPDATE Products
  SET StockLevel = StockLevel - @QuantitySold
  WHERE ProductID = @ProductID;
END;
GO

-- Views
-- HighValueCustomersView view
CREATE VIEW HighValueCustomersView AS
SELECT c.CustomerID, c.CustomerName, SUM(o.TotalCost) AS TotalPurchaseAmount
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.CustomerName
HAVING SUM(o.TotalCost) > 100; -- Threshold set to 100, adjust as needed
GO

-- EmployeeDetailsView view
CREATE VIEW EmployeeDetailsView AS
SELECT EmployeeID, EmployeeName, JobTitle, Phone, Email, Salary
FROM Employees;
GO

--Queries
-- Best-Seller Query
SELECT TOP 5 ProductID, ProductName, COUNT(*) AS TotalOrders
FROM Products
GROUP BY ProductID, ProductName
ORDER BY TotalOrders DESC;

-- Customers who Haven't Ordered a Specific Product Query
SELECT CustomerID, CustomerName
FROM Customers
WHERE CustomerID NOT IN (
  SELECT DISTINCT c.CustomerID
  FROM Customers c
  JOIN Orders o ON c.CustomerID = o.CustomerID
  JOIN Products od ON o.OrderID = od.OrderID
);

-- Total Revenue per Category Query
SELECT c.CategoryID, c.CategoryName, SUM(p.Price * od.Quantity) AS TotalRevenue
FROM Categories c
JOIN Products p ON c.CategoryID = p.CategoryID
JOIN Products od ON p.ProductID = od.ProductID
GROUP BY c.CategoryID, c.CategoryName;

--Triggers
CREATE TRIGGER OrderConfirmationTrigger
ON Orders
AFTER INSERT
AS
BEGIN
  DECLARE @CustomerID int, @OrderID int, @Email nvarchar(100), @CustomerName nvarchar(50);

  SELECT @CustomerID = i.CustomerID, @OrderID = i.OrderID
  FROM inserted i;

  SELECT @Email = Email, @CustomerName = CustomerName
  FROM Customers
  WHERE CustomerID = @CustomerID;

  PRINT 'Order Confirmation', 'Dear ' + @CustomerName + ', Your order with OrderID: ' + CAST(@OrderID AS nvarchar(10)) + ' has been successfully placed. Thank you for shopping with us!';
END;
GO

-- TrackEmployeeAccess trigger
CREATE TRIGGER TrackEmployeeAccess
ON Orders
AFTER INSERT
AS
BEGIN
  DECLARE @EmployeeID int, @AccessTime datetime;

  SELECT @EmployeeID = e.EmployeeID, @AccessTime = GETDATE()
  FROM Employees e
  JOIN inserted i ON e.EmployeeID = i.EmployeeID;

  -- Insert log entry into EmployeeAccessLogs table
  INSERT INTO EmployeeAccessLogs (EmployeeID, AccessTime)
  VALUES (@EmployeeID, @AccessTime);
END;
GO

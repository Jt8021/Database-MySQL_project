-- Create Database Script
USE master;
GO

CREATE DATABASE MyStore;
GO

USE MyStore;
GO

-- Script for Customers Table
CREATE TABLE Customers (
  CustomerID int IDENTITY(1,1) PRIMARY KEY,
  CustomerName nvarchar(50) NOT NULL,
  Phone bigint, -- Change Phone data type to bigint to avoid overflow
  Email nvarchar(100),
  Address nvarchar(200)
);

-- Script for Orders Table
CREATE TABLE Orders (
  OrderID int IDENTITY(1,1) PRIMARY KEY,
  CustomerID int FOREIGN KEY REFERENCES Customers(CustomerID),
  OrderDate date,
  TotalCost decimal(10,2)
);

-- Script for Products Table
CREATE TABLE Products (
  ProductID int IDENTITY(1,1) PRIMARY KEY,
  ProductName nvarchar(50) NOT NULL,
  Description nvarchar(MAX),
  Price decimal(10,2) NOT NULL,
  StockLevel int
);

-- Script for Employees Table
CREATE TABLE Employees (
  EmployeeID int IDENTITY(1,1) PRIMARY KEY,
  EmployeeName nvarchar(50) NOT NULL,
  JobTitle nvarchar(50),
  Phone bigint, -- Change Phone data type to bigint to avoid overflow
  Email nvarchar(100),
  Salary decimal(10,2)
);

-- Script for Categories Table
CREATE TABLE Categories (
  CategoryID int IDENTITY(1,1) PRIMARY KEY,
  CategoryName nvarchar(50) NOT NULL
);

-- Sample Data
-- Insert Customers
INSERT INTO Customers (CustomerName, Phone, Email, Address)
VALUES 
  ('PietPompies', 1234567890, 'PietPompies@gmail.com', '342432 Springbok Straat'),
  ('Sarie Mare', 9876543210, 'SarieMarie@email.com', '15 ASpen, Springbok');

-- Ensure CustomerIDs exist before inserting Orders (Fixes Foreign Key Constraint Violation)
SELECT CustomerID FROM Customers;

-- Insert Orders (assuming CustomerIDs exist)
INSERT INTO Orders (CustomerID, OrderDate, TotalCost)
VALUES 
  (1, '2024-06-25', 7.00),
  (2, '2022-01-22', 100.00);

-- Insert Products (Sample descriptions needed)
INSERT INTO Products (ProductName, Description, Price, StockLevel)
VALUES 
  ('Shoes', 'Nike Blood jordans', 19.99, 20),
  ('Mug', 'Yoda Mug', 9.99, 15);

-- Insert Employees (Sample Job Titles needed)
INSERT INTO Employees (EmployeeName, JobTitle, Phone, Email, Salary)
VALUES 
  ('Big manager', 'Manager', 5551234567, 'm.anager@gmail.com', 12312321.00),
  ('Robert Williams', 'Salesperson', 5559876543, 'will.rob@gmail.com', 213214.00);

-- Insert Categories
INSERT INTO Categories (CategoryName)
VALUES 
  ('Clothing'),
  ('Kitchenware');

CREATE ROLE Admin;
CREATE ROLE Salesperson;
CREATE ROLE Customer;

-- Grant full control to Admin role
GRANT CONTROL ON DATABASE::MyStore TO Admin;

-- Grant select, insert, update, delete permissions to Salesperson role on Orders and OrderDetails tables
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::Orders TO Salesperson;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::OrderDetails TO Salesperson;

-- Grant select permission to Customer role on Customers table
GRANT SELECT ON OBJECT::Customers TO Customer;

-- Create login for Admin
CREATE LOGIN AdminLogin WITH PASSWORD = 'StrongPassword123';

-- Create login for Salesperson
CREATE LOGIN SalespersonLogin WITH PASSWORD = 'SecurePassword456';

-- Create login for Customer
CREATE LOGIN CustomerLogin WITH PASSWORD = 'SafePassword789';

-- Map logins to users and assign roles
USE MyStore;

-- For Admin
CREATE USER AdminUser FOR LOGIN AdminLogin;
ALTER ROLE db_owner ADD MEMBER AdminUser;

-- For Salesperson
CREATE USER SalespersonUser FOR LOGIN SalespersonLogin;
ALTER ROLE Salesperson ADD MEMBER SalespersonUser;

-- For Customer
CREATE USER CustomerUser FOR LOGIN CustomerLogin;
ALTER ROLE Customer ADD MEMBER CustomerUser;

BACKUP DATABASE Question3
TO DISK = 'G:\2nd Year\DBD281\Assignments\Project\DBD281_Group 281-V1-G_Project\Question3.bak'
WITH INIT; 
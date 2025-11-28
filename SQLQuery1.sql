--1.List of all customers

SELECT 
    c.CustomerID,
    p.FirstName,
    p.LastName,
    c.AccountNumber
FROM 
    Sales.Customer AS c
JOIN 
    Person.Person AS p
    ON c.PersonID = p.BusinessEntityID
WHERE 
    c.PersonID IS NOT NULL;

--2.list of all customers where company name ending in N

SELECT c.CustomerID, s.Name AS CompanyName
FROM Sales.Customer AS c
JOIN Sales.Store AS s
    ON c.StoreID = s.BusinessEntityID
WHERE s.Name LIKE '%N';

--3.list of all customers who live in Berlin or London

SELECT c.CustomerID, p.FirstName, p.LastName, a.City
FROM Sales.Customer AS c
JOIN Person.Person AS p
    ON c.PersonID = p.BusinessEntityID
JOIN Person.BusinessEntityAddress AS bea
    ON c.PersonID = bea.BusinessEntityID
JOIN Person.Address AS a
    ON bea.AddressID = a.AddressID
WHERE a.City IN ('Berlin', 'London'); 

--4.list of all customers who live in UK or USA

SELECT c.CustomerID, p.FirstName, p.LastName, cr.Name AS Country, a.City
FROM Sales.Customer AS c
JOIN Person.Person AS p
    ON c.PersonID = p.BusinessEntityID
JOIN Person.BusinessEntityAddress AS bea
    ON c.PersonID = bea.BusinessEntityID
JOIN Person.Address AS a
    ON bea.AddressID = a.AddressID
JOIN Person.StateProvince AS sp
    ON a.StateProvinceID = sp.StateProvinceID
JOIN Person.CountryRegion AS cr
    ON sp.CountryRegionCode = cr.CountryRegionCode
WHERE cr.Name IN ('United Kingdom', 'United States');

--5.list of all products sorted by product name

SELECT 
    ProductID, 
    Name AS ProductName, 
    ProductNumber, 
    ListPrice 
FROM Production.Product
ORDER BY Name ASC;

--6.List of all products where product name starts with an A

SELECT 
    ProductID, 
    Name AS ProductName, 
    ProductNumber, 
    ListPrice
FROM Production.Product
WHERE Name LIKE 'A%';

--7.List of customers who ever placed an order

SELECT DISTINCT c.CustomerID, p.FirstName, p.LastName
FROM Sales.Customer AS c
JOIN Person.Person AS p 
    ON c.PersonID = p.BusinessEntityID
JOIN Sales.SalesOrderHeader AS soh 
    ON c.CustomerID = soh.CustomerID;

--8.List of Customers who live in London and have bought chai

SELECT DISTINCT 
    c.CustomerID,
    p.FirstName,
    p.LastName,
    a.City,
    pr.Name AS ProductName
FROM Sales.Customer AS c
JOIN Person.Person AS p 
    ON c.PersonID = p.BusinessEntityID
JOIN Person.BusinessEntityAddress AS bea 
    ON p.BusinessEntityID = bea.BusinessEntityID
JOIN Person.Address AS a 
    ON bea.AddressID = a.AddressID
JOIN Sales.SalesOrderHeader AS soh 
    ON c.CustomerID = soh.CustomerID
JOIN Sales.SalesOrderDetail AS sod 
    ON soh.SalesOrderID = sod.SalesOrderID
JOIN Production.Product AS pr 
    ON sod.ProductID = pr.ProductID
WHERE a.City = 'London'
  AND pr.Name LIKE '%Chai%';

--9.List of customers who never place an order

SELECT c.CustomerID, p.FirstName, p.LastName
FROM Sales.Customer AS c
JOIN Person.Person AS p
    ON c.PersonID = p.BusinessEntityID
LEFT JOIN Sales.SalesOrderHeader AS soh
    ON c.CustomerID = soh.CustomerID
WHERE soh.SalesOrderID IS NULL;

--10.List of customers who ordered Tofu

SELECT DISTINCT c.CustomerID, p.FirstName, p.LastName
FROM Sales.Customer AS c
JOIN Person.Person AS p
    ON c.PersonID = p.BusinessEntityID
JOIN Sales.SalesOrderHeader AS soh
    ON c.CustomerID = soh.CustomerID
JOIN Sales.SalesOrderDetail AS sod
    ON soh.SalesOrderID = sod.SalesOrderID
JOIN Production.Product AS pr
    ON sod.ProductID = pr.ProductID
WHERE pr.Name = 'Tofu';

--11.. Details of first order of the system

SELECT TOP 1 *
FROM Sales.SalesOrderHeader
ORDER BY OrderDate ASC;

--12.Find the details of most expensive order date

SELECT TOP 1 SalesOrderID, OrderDate, TotalDue
FROM Sales.SalesOrderHeader
ORDER BY TotalDue DESC;

--13.For each order get the OrderID and Average quantity of items in that order

SELECT 
    SalesOrderID, 
    AVG(OrderQty) AS AverageQuantity
FROM Sales.SalesOrderDetail
GROUP BY SalesOrderID;

--14.For each order get the OrderID, minimum quantity and maximum quantity for that order

SELECT 
    SalesOrderID,
    MIN(OrderQty) AS MinimumQuantity,
    MAX(OrderQty) AS MaximumQuantity
FROM Sales.SalesOrderDetail
GROUP BY SalesOrderID;

--15.Get a list of all managers and total number of employees who report to them

SELECT 
    mgr.BusinessEntityID AS ManagerID,
    p.FirstName AS ManagerFirstName,
    p.LastName AS ManagerLastName,
    COUNT(emp.BusinessEntityID) AS NumberOfReports
FROM HumanResources.Employee AS emp
JOIN HumanResources.Employee AS mgr
    ON emp.OrganizationNode.GetAncestor(1) = mgr.OrganizationNode
JOIN Person.Person AS p
    ON mgr.BusinessEntityID = p.BusinessEntityID
GROUP BY mgr.BusinessEntityID, p.FirstName, p.LastName;

--16.Get the OrderID and the total quantity for each order that has a total quantity of greater than 300

SELECT SalesOrderID, SUM(OrderQty) AS TotalQuantity
FROM Sales.SalesOrderDetail
GROUP BY SalesOrderID
HAVING SUM(OrderQty) > 300;

--17.List of all orders placed on or after 1996/12/31

SELECT SalesOrderID, OrderDate, CustomerID, TotalDue
FROM Sales.SalesOrderHeader
WHERE OrderDate >= '1996-12-31';

--18.List of all orders shipped to Canada

SELECT soh.SalesOrderID, soh.OrderDate, soh.ShipToAddressID, cr.Name AS Country
FROM Sales.SalesOrderHeader AS soh
JOIN Person.Address AS addr
    ON soh.ShipToAddressID = addr.AddressID
JOIN Person.StateProvince AS sp
    ON addr.StateProvinceID = sp.StateProvinceID
JOIN Person.CountryRegion AS cr
    ON sp.CountryRegionCode = cr.CountryRegionCode
WHERE cr.Name = 'Canada';

--19.List of all orders with order total > 200

SELECT sod.SalesOrderID, 
       SUM(sod.LineTotal) AS OrderTotal
FROM Sales.SalesOrderDetail AS sod
GROUP BY sod.SalesOrderID
HAVING SUM(sod.LineTotal) > 200;

--20.List of countries and sales made in each country

SELECT sp.Name AS Country, 
       SUM(sod.LineTotal) AS TotalSales
FROM Sales.SalesOrderHeader AS soh
JOIN Sales.SalesOrderDetail AS sod 
    ON soh.SalesOrderID = sod.SalesOrderID
JOIN Sales.Customer AS c 
    ON soh.CustomerID = c.CustomerID
JOIN Person.BusinessEntityAddress AS bea 
    ON c.PersonID = bea.BusinessEntityID
JOIN Person.Address AS a 
    ON bea.AddressID = a.AddressID
JOIN Person.StateProvince AS sp 
    ON a.StateProvinceID = sp.StateProvinceID
GROUP BY sp.Name; 

--21.List of Customer ContactName and number of orders they placed

SELECT 
    p.FirstName + ' ' + p.LastName AS ContactName,
    COUNT(soh.SalesOrderID) AS NumberOfOrders
FROM 
    Sales.Customer c
JOIN 
    Person.Person p ON c.PersonID = p.BusinessEntityID
JOIN 
    Sales.SalesOrderHeader soh ON c.CustomerID = soh.CustomerID
GROUP BY 
    p.FirstName, p.LastName
ORDER BY 
    NumberOfOrders DESC;

--22.List of customer contactnames who have placed more than 3 orders

SELECT 
    p.FirstName + ' ' + p.LastName AS ContactName,
    COUNT(soh.SalesOrderID) AS NumberOfOrders
FROM 
    Sales.Customer c
JOIN 
    Person.Person p ON c.PersonID = p.BusinessEntityID
JOIN 
    Sales.SalesOrderHeader soh ON c.CustomerID = soh.CustomerID
GROUP BY 
    p.FirstName, p.LastName
HAVING 
    COUNT(soh.SalesOrderID) > 3
ORDER BY 
    NumberOfOrders DESC;

--23.List of discontinued products which were ordered between 1/1/1997 and 1/1/1998

SELECT 
    p.Name AS ProductName,
    soh.OrderDate
FROM 
    Production.Product p
JOIN 
    Sales.SalesOrderDetail sod ON p.ProductID = sod.ProductID
JOIN 
    Sales.SalesOrderHeader soh ON sod.SalesOrderID = soh.SalesOrderID
WHERE 
    p.DiscontinuedDate IS NOT NULL
    AND soh.OrderDate >= '1997-01-01'
    AND soh.OrderDate < '1998-01-01'
ORDER BY 
    soh.OrderDate;

--24.List of employee firstname, lastname, superviser firstname, lastname

SELECT 
    empPerson.FirstName AS EmployeeFirstName,
    empPerson.LastName AS EmployeeLastName,
    mgrPerson.FirstName AS SupervisorFirstName,
    mgrPerson.LastName AS SupervisorLastName
FROM 
    HumanResources.Employee emp
JOIN 
    HumanResources.Employee mgr ON emp.OrganizationNode.GetAncestor(1) = mgr.OrganizationNode
JOIN 
    Person.Person empPerson ON emp.BusinessEntityID = empPerson.BusinessEntityID
JOIN 
    Person.Person mgrPerson ON mgr.BusinessEntityID = mgrPerson.BusinessEntityID;

--25.List of employees and total sale conducted by employee

SELECT 
    p.FirstName + ' ' + p.LastName AS EmployeeName,
    SUM(soh.TotalDue) AS TotalSales
FROM 
    Sales.SalesOrderHeader soh
JOIN 
    Sales.SalesPerson sp ON soh.SalesPersonID = sp.BusinessEntityID
JOIN 
    HumanResources.Employee e ON sp.BusinessEntityID = e.BusinessEntityID
JOIN 
    Person.Person p ON e.BusinessEntityID = p.BusinessEntityID
GROUP BY 
    p.FirstName, p.LastName
ORDER BY 
    TotalSales DESC;

--26.List of employees whose FirstName contains character a

SELECT 
    p.FirstName,
    p.LastName
FROM 
    HumanResources.Employee e
JOIN 
    Person.Person p ON e.BusinessEntityID = p.BusinessEntityID
WHERE 
    p.FirstName LIKE '%a%';

--27.List of managers who have more than four people reporting to them

SELECT 
    mgr.BusinessEntityID AS ManagerID,
    p.FirstName + ' ' + p.LastName AS ManagerName,
    COUNT(emp.BusinessEntityID) AS NumberOfReports
FROM 
    HumanResources.Employee emp
JOIN 
    HumanResources.Employee mgr 
    ON emp.OrganizationNode.GetAncestor(1) = mgr.OrganizationNode
JOIN 
    Person.Person p 
    ON mgr.BusinessEntityID = p.BusinessEntityID
GROUP BY 
    mgr.BusinessEntityID, p.FirstName, p.LastName
HAVING 
    COUNT(emp.BusinessEntityID) > 4
ORDER BY 
    NumberOfReports DESC;

--28.List of Orders and ProductNames

SELECT 
    soh.SalesOrderID,
    p.Name AS ProductName
FROM 
    Sales.SalesOrderHeader soh
JOIN 
    Sales.SalesOrderDetail sod ON soh.SalesOrderID = sod.SalesOrderID
JOIN 
    Production.Product p ON sod.ProductID = p.ProductID
ORDER BY 
    soh.SalesOrderID;

--29.List of orders placed by the best customer

-- Step 1 & 2 combined with proper CTE and final query
WITH CustomerOrderSummary AS (
    SELECT 
        CustomerID, 
        COUNT(SalesOrderID) AS TotalOrders
    FROM Sales.SalesOrderHeader
    GROUP BY CustomerID
), 
TopCustomer AS (
    SELECT TOP 1 CustomerID
    FROM CustomerOrderSummary
    ORDER BY TotalOrders DESC
)
SELECT 
    soh.SalesOrderID,
    soh.OrderDate,
    soh.TotalDue,
    soh.Status
FROM Sales.SalesOrderHeader soh
JOIN TopCustomer tc ON soh.CustomerID = tc.CustomerID;

--30.List of orders placed by customers who do not have a Fax number

SELECT 
    soh.SalesOrderID,
    soh.OrderDate,
    soh.TotalDue,
    soh.Status,
    soh.CustomerID
FROM Sales.SalesOrderHeader soh
JOIN Sales.Customer c ON soh.CustomerID = c.CustomerID
LEFT JOIN Person.Person p ON c.PersonID = p.BusinessEntityID
LEFT JOIN Person.EmailAddress e ON p.BusinessEntityID = e.BusinessEntityID
LEFT JOIN Person.PersonPhone ph ON p.BusinessEntityID = ph.BusinessEntityID
WHERE ph.PhoneNumber IS NULL;

--31.List of Postal codes where the product Tofu was shipped

SELECT DISTINCT a.PostalCode
FROM Sales.SalesOrderDetail sod
JOIN Sales.SalesOrderHeader soh ON sod.SalesOrderID = soh.SalesOrderID
JOIN Production.Product p ON sod.ProductID = p.ProductID
JOIN Person.Address a ON soh.ShipToAddressID = a.AddressID
WHERE p.Name = 'Tofu';

--32.List of product Names that were shipped to France

SELECT DISTINCT p.Name AS ProductName
FROM Sales.SalesOrderDetail sod
JOIN Sales.SalesOrderHeader soh ON sod.SalesOrderID = soh.SalesOrderID
JOIN Production.Product p ON sod.ProductID = p.ProductID
JOIN Person.Address a ON soh.ShipToAddressID = a.AddressID
JOIN Person.StateProvince sp ON a.StateProvinceID = sp.StateProvinceID
JOIN Person.CountryRegion cr ON sp.CountryRegionCode = cr.CountryRegionCode
WHERE cr.Name = 'France';

--33.List of ProductNames and Categories for the supplier 'Specialty Biscuits, Ltd.'

SELECT DISTINCT p.Name AS ProductName, pc.Name AS CategoryName
FROM Production.Product p
JOIN Production.ProductSubcategory psc ON p.ProductSubcategoryID = psc.ProductSubcategoryID
JOIN Production.ProductCategory pc ON psc.ProductCategoryID = pc.ProductCategoryID
JOIN Purchasing.ProductVendor pv ON p.ProductID = pv.ProductID
JOIN Purchasing.Vendor v ON pv.BusinessEntityID = v.BusinessEntityID
WHERE v.Name = 'Specialty Biscuits, Ltd.';

--34.List of products that were never ordered

SELECT p.Name AS ProductName
FROM Production.Product p
LEFT JOIN Sales.SalesOrderDetail sod ON p.ProductID = sod.ProductID
WHERE sod.ProductID IS NULL;

--35.List of products where units in stock is less than 10 and units on order are 0

SELECT Name AS ProductName, SafetyStockLevel, ReorderPoint
FROM Production.Product
WHERE SafetyStockLevel < 10 AND ReorderPoint = 0;

--36.List of top 10 countries by sales

SELECT TOP 10 
    cr.Name AS Country,
    SUM(soh.TotalDue) AS TotalSales
FROM Sales.SalesOrderHeader soh
JOIN Person.Address a ON soh.ShipToAddressID = a.AddressID
JOIN Person.StateProvince sp ON a.StateProvinceID = sp.StateProvinceID
JOIN Person.CountryRegion cr ON sp.CountryRegionCode = cr.CountryRegionCode
GROUP BY cr.Name
ORDER BY TotalSales DESC;

--37.Number of orders each employee has taken for customers with CustomerIDs between A and AO

SELECT 
    e.BusinessEntityID AS EmployeeID,
    p.FirstName + ' ' + p.LastName AS EmployeeName,
    COUNT(soh.SalesOrderID) AS OrderCount
FROM Sales.SalesOrderHeader soh
JOIN Sales.Customer c ON soh.CustomerID = c.CustomerID
JOIN HumanResources.Employee e ON soh.SalesPersonID = e.BusinessEntityID
JOIN Person.Person p ON e.BusinessEntityID = p.BusinessEntityID
WHERE c.AccountNumber BETWEEN 'A' AND 'AO'
GROUP BY e.BusinessEntityID, p.FirstName, p.LastName
ORDER BY OrderCount DESC;

--38.Order date of most expensive order

SELECT name 
FROM sys.tables 
WHERE name LIKE '%Order%';

SELECT TOP 1 soh.OrderDate
FROM Sales.SalesOrderHeader soh
JOIN Sales.SalesOrderDetail sod ON soh.SalesOrderID = sod.SalesOrderID
GROUP BY soh.SalesOrderID, soh.OrderDate
ORDER BY SUM(sod.UnitPrice * sod.OrderQty) DESC;

--39.Product name and total revenue from that product

SELECT p.Name AS ProductName,
       SUM(sod.UnitPrice * sod.OrderQty) AS TotalRevenue
FROM Sales.SalesOrderDetail sod
JOIN Production.Product p ON sod.ProductID = p.ProductID
GROUP BY p.Name
ORDER BY TotalRevenue DESC;

--40.SupplierID and number of products offered

SELECT v.BusinessEntityID AS SupplierID,
       COUNT(p.ProductID) AS NumberOfProducts
FROM Purchasing.ProductVendor pv
JOIN Purchasing.Vendor v ON pv.BusinessEntityID = v.BusinessEntityID
JOIN Production.Product p ON pv.ProductID = p.ProductID
GROUP BY v.BusinessEntityID
ORDER BY NumberOfProducts DESC;

--41.Top ten customers based on their business

SELECT TOP 10 c.CustomerID,
       SUM(sod.UnitPrice * sod.OrderQty) AS TotalBusiness
FROM Sales.SalesOrderHeader soh
JOIN Sales.Customer c ON soh.CustomerID = c.CustomerID
JOIN Sales.SalesOrderDetail sod ON soh.SalesOrderID = sod.SalesOrderID
GROUP BY c.CustomerID
ORDER BY TotalBusiness DESC;

--42.What is the total revenue of the company

SELECT SUM(UnitPrice * OrderQty) AS TotalRevenue
FROM Sales.SalesOrderDetail;






























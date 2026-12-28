-- Run in the original Northwind database using SSMS.
-- One row per order with detail rows. Freight is excluded.
-- CREATE OR ALTER requires SQL Server 2016 SP1 or later.
GO
create or alter view dbo.OrderSummary as
select  o.OrderID, CustomerID, OrderDate, EmployeeID,
 Count(distinct ProductID ) as ProductCount,
 SUM(Quantity) as TotalQuantity, 
 Sum(UnitPrice*Quantity)as GrossAmount,
 Sum((UnitPrice*Quantity)*(1-Discount)) as NetAmount,
 Sum((UnitPrice*Quantity)*(Discount)) as DiscountAmount
from orders o inner join [Order Details] od on o.OrderID=od.OrderID
group by o.OrderID, CustomerID, OrderDate, EmployeeID

GO
select * from dbo.OrderSummary;
GO

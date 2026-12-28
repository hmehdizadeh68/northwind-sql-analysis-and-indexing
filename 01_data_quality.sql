-- Run in the original Northwind database.
-- Dynamic pivot requires SQL Server 2017+ and compatibility level 110+.

-- Row counts for the five core tables.
select count(*) as employees from employees
select count(*) as Orders    from Orders
select count(*) as [Order Details] from [Order Details]
select count(*) as Products  from Products
select count(*) as Customers from  Customers
----------------------------------------------------------------------------
-- Earliest and latest order dates.


select max(OrderDate) as lastDate  , min(OrderDate) as firstDate from Orders
------------------------------------------------------------------------------
-- Order counts by employee and year (dynamic pivot).

declare @year nvarchar(max), @year1 nvarchar(max)

select @year=STRING_AGG (convert(nvarchar(max),quotename(oy)),',') within group (order by oy )
from (select distinct year(OrderDate) as oy from Orders where OrderDate is not null)as t


set @year1 = REPLACE(@year,',','+')
--select @year,  @year1
declare @sql nvarchar(max)

set @sql = 'with t as (
select e.EmployeeID, e.FirstName,e.LastName, year(OrderDate) as oy, OrderID
from Employees e inner join Orders o on e.EmployeeID=o.EmployeeID
)
select *,' + @year1+ ' as total
from t
pivot (count(orderid) for oy in ( ' + @year + ' )) as mypivot'

if @year is not null
    exec sys.sp_executesql @sql;
---------------------------------------------------------------------
-- Counts of missing order and shipping dates.

select count(*) OrderDate_null from Orders
where OrderDate is null 

select count(*) ShippedDate_null from Orders
where ShippedDate is null 
-------------------------------------------------------------------------------
-------------------------------------------------------------------------------
-- Orders without order detail rows.
select o.*
from Orders o left join [Order Details] od on o.OrderID=od.OrderID
where od.OrderID is null

------------------------------------------
-- Invalid detail rows: negative price, nonpositive quantity, or discount outside [0, 1].

select *
from [Order Details]
where UnitPrice < 0 or Quantity <= 0 or Discount < 0 or Discount > 1

-----------------------------------------------------------------
-- Orders shipped before their order date.
select * from Orders
where ShippedDate < OrderDate

-- Overall order counts by year, independent of employee assignments.
select year(OrderDate) as [year], count(*) as OrderCount
from dbo.Orders
group by year(OrderDate)
order by [year];

-- Run in the original Northwind database after 02_order_summary.sql.


-- Monthly net sales, month-over-month change, and year-to-date sales.
-- Months without orders are not generated; LAG refers to the previous available month.
-- The source period starts in July 1996 and ends on May 6, 1998.

;with t as (

			  select year(orderdate)[year],
			       month(orderdate) as [month],
			       count(orderid) count_orderid, 
			       Sum( NetAmount) sum_NetAmount, 
			       avg(NetAmount) avg_NetAmount
		      from  dbo.OrderSummary
		      group by month(orderdate),year(orderdate)
		      
), 
 h as (
			select *, 
			lag(sum_NetAmount)over ( order by [year], [month]) as previous_sales
			from t
)
select [year], [month], sum_NetAmount,previous_sales, count_orderid, avg_NetAmount,
       round(((sum_NetAmount - previous_sales )/(nullif(previous_sales,0))*100),2) as [ratio_of_sale],
	   sum(sum_NetAmount) over (partition by [year] order by [year],[month]) as [Q_sale]
from h
order by  [year], [month]
--------------------------------------------------------------------------------------------------------
-- Employee performance by year (employees with orders only).


;with t as (
select e.EmployeeID,e.FirstName,e.LastName, 
YEAR(OrderDate) as [year],count(OrderID) as OrderCount,
sum(NetAmount) as NetAmount, round(avg(NetAmount),2) as avg_NetAmount
from Employees e inner join dbo.OrderSummary o on e.EmployeeID=o.EmployeeID
group by e.EmployeeID,e.FirstName,e.LastName,YEAR(OrderDate))

select *,
round(NetAmount*100/nullif(sum(NetAmount) over (partition by [year]),0),2) as employee_share,
DENSE_RANK() over (partition by [year] order by NetAmount desc) as [rank]
from t
order by [year], [rank]
;
-- Category share of annual net sales across all available years.
;with t as (
select c.CategoryID,c.CategoryName,year(o.OrderDate) as [year],
       sum(od.UnitPrice*od.Quantity*(1-od.Discount)) as NetAmount
from Categories c inner join Products p on c.CategoryID=p.CategoryID
                  inner join [Order Details] od on p.ProductID=od.ProductID
                  inner join Orders o on od.OrderID=o.OrderID
group by c.CategoryID,c.CategoryName,year(o.OrderDate)
)
select CategoryID,CategoryName,[year],NetAmount,
       round(NetAmount*100.0/nullif(sum(NetAmount) over (partition by [year]),0),2) as percent_of_sale
from t
order by [year],NetAmount desc;

-- Top three distinct sales ranks within each category and year; include ties.
;with t as (
select c.CategoryID,c.CategoryName,p.ProductID,p.ProductName,
       year(o.OrderDate) as [year],
       sum(od.UnitPrice*od.Quantity*(1-od.Discount)) as NetAmount
from Categories c inner join Products p on c.CategoryID=p.CategoryID
                  inner join [Order Details] od on p.ProductID=od.ProductID
                  inner join Orders o on od.OrderID=o.OrderID
group by c.CategoryID,c.CategoryName,p.ProductID,p.ProductName,year(o.OrderDate)
),h as (
select *,dense_rank() over (partition by [year],CategoryID order by NetAmount desc) as [rank]
from t
)
select *
from h
where [rank]<=3
order by [year],CategoryID,[rank],ProductID;

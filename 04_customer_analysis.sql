-- Run in the original Northwind database after 02_order_summary.sql.
-- Customer activity as of the latest order date in the dataset.
-- Inactive means more than 90 calendar days since the last order.

;with t as (
		select c.CustomerID,c.CompanyName,
				count(OrderID) as OrderCount,
				isnull(sum(NetAmount),0) as NetAmount,
				round(avg(NetAmount),2) as avg_NetAmount,
				min(orderdate) as first_date,
				max(orderdate) as last_order,
				max(max(OrderDate)) over () as final_order
		from dbo.OrderSummary o right join Customers c on c.CustomerID=o.CustomerID
		group by  c.CustomerID,c.CompanyName
),
h as (
         select CustomerID,CompanyName,
		        OrderCount, NetAmount,avg_NetAmount,first_date,last_order,
	            DATEDIFF(DAY, last_order,final_order ) as diff_day
         from t
)

select * , case          when  diff_day <= 90  then 'active'
						 when diff_day>90   then  'inactive'
						 else 'without_order'
           end as CustomerStatus
from h
order by NetAmount desc;

-- Customer counts by activity status.
-- Customer activity as of the latest order date in the dataset.
-- Inactive means more than 90 calendar days since the last order.

;with t as (
		select c.CustomerID,c.CompanyName,
				count(OrderID) as OrderCount,
				isnull(sum(NetAmount),0) as NetAmount,
				round(avg(NetAmount),2) as avg_NetAmount,
				min(orderdate) as first_date,
				max(orderdate) as last_order,
				max(max(OrderDate)) over () as final_order
		from dbo.OrderSummary o right join Customers c on c.CustomerID=o.CustomerID
		group by  c.CustomerID,c.CompanyName
),
h as (
         select CustomerID,CompanyName,
		        OrderCount, NetAmount,avg_NetAmount,first_date,last_order,
	            DATEDIFF(DAY, last_order,final_order ) as diff_day
         from t
)

select count(case when diff_day <= 90 then 1 end) as active,
       count(case when diff_day > 90 then 1 end) as inactive,
       count(case when OrderCount = 0 then 1 end) as without_order
from h;

/*
INDEX EXPERIMENT -- LARGE NORTHWIND ONLY
Select the Large Northwind database in SSMS before running this file.
The original Northwind database is used for reports 01-05, not this experiment.
Enable Include Actual Execution Plan (Ctrl+M) and inspect the Messages tab.

Recorded user-run experiment on 2026-12-27:
Orders: 10,000,000 rows; dates: 2001-01-01 through 2010-12-30.
Filter: one customer, OrderDate >= 2005-01-01 and < 2006-01-01.
The original customer value was not recorded in the supplied materials.
Therefore the sample selected below may not reproduce the original 89 rows.

Stage             Rows   Logical reads   CPU ms   Elapsed ms   Plan
Before index        89          444334      3968         5355   Clustered Index Scan
After index         89               4         0           45   Index Seek
Repeat 1            89               4         0           48   Index Seek (initial plan observed)
Repeat 2            89               4         0           45
Repeat 3            89               4        15           62

These are historical observations, not results from running this file here.
Only one baseline was recorded. It had 3,381 physical reads and 429,766
read-ahead reads; after-index runs had zero physical reads. Timing comparisons
are not cache-controlled. The strongest evidence is the reduction in logical
reads and the observed plan change. Equal row counts alone are not a full
row-by-row result comparison. Estimated plan costs are not measured timings.

Index design: equality on CustomerID, then a range on OrderDate.
OrderID is the clustered key and is implicitly available in the nonclustered
index. No INCLUDE is required for this query in the verified database schema.
The index uses storage and adds maintenance work to inserts/updates/deletes.
Existing indexes are never dropped or disabled by this script.
*/




--0.
select top (1) CustomerID
from dbo.Orders
where CustomerID is not null
order by OrderID



-- 1. Before creating the index
set statistics io on
set statistics time on

select OrderID, OrderDate, CustomerID
from Orders
where CustomerID = 07478
and OrderDate >= '20050101' and OrderDate < '20060101'

-- 2. Create the index
create nonclustered index IX_Orders_CustomerID_OrderDate
on dbo.Orders(CustomerID, OrderDate)


-- 3. Run the same query again and compare the results
select OrderID, OrderDate, CustomerID
from Orders
where CustomerID = N'YOUR_CUSTOMER_ID'
and OrderDate >= '20050101' and OrderDate < '20060101'

set statistics io off
set statistics time off
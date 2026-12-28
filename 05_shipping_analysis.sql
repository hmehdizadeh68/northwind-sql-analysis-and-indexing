-- Run in the original Northwind database.
-- Late shipment: ShippedDate > RequiredDate; missing shipment dates are not late.
-- The denominator is all shipped orders. RequiredDate is assumed present for them.
-- Shipping dates do not measure delivery time or prove carrier responsibility.
-- NULL-elimination warnings from aggregates are expected; do not disable warnings.
;with t as (
select s.ShipperID,s.CompanyName,
        count(OrderID) Orderid_count,
		count(ShippedDate) Orderid_count_not_null,
		count(OrderID) - count(ShippedDate) as Orderid_count_null,
		round(avg( DATEDIFF(DAY,OrderDate,ShippedDate)*1.0),2) as avg_diff_day,
		count(case when ShippedDate > RequiredDate  then 1 end) as count_Delay
from Orders o inner join Shippers s on o.ShipVia=s.ShipperID
group by s.ShipperID,s.CompanyName )

select *, cast(round(count_Delay*100.0/nullif(Orderid_count_not_null,0),2) as decimal(5,2)) as delay_percent
from t
order by delay_percent desc;

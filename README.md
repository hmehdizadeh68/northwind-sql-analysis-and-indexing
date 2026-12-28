# northwind-sql-analysis-and-indexing
Northwind data quality checks, sales and customer analysis, and an indexing experiment on 10 million orders.
This project builds on my earlier Northwind SQL reports. It adds data quality checks, a reusable order summary view, and reports on sales, customer activity, and shipping.

It also includes a separate indexing experiment on a larger Northwind database with 10 million orders. For the tested query, a composite index reduced logical reads from 444,334 to 4 and changed the execution plan from a Clustered Index Scan to an Index Seek.

The project documents metric definitions, findings, and limitations, including incomplete years and differences in cache conditions during performance testing.

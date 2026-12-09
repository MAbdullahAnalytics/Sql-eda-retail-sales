/*
=============================================================
Create Database and Schemas
=============================================================
Script Purpose:
    This script creates a new database named 'DataWarehouseAnalytics' after checking if it already exists.
    If the database exists, it is dropped and recreated. Additionally, this script creates a schema called gold

WARNING:
    Running this script will drop the entire 'DataWarehouseAnalytics' database if it exists.
    All data in the database will be permanently deleted. Proceed with caution
    and ensure you have proper backups before running this script.

Note:
    The BULK INSERT paths point to 'C:\sql\sql-data-analytics-project\01_datasets\csv-files\'.
    Change them to the folder where you saved the CSV files.
*/

USE master;
GO

-- Drop and recreate the 'DataWarehouseAnalytics' database
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'DataWarehouseAnalytics')
BEGIN
    ALTER DATABASE DataWarehouseAnalytics SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DataWarehouseAnalytics;
END;
GO

-- Create the 'DataWarehouseAnalytics' database
CREATE DATABASE DataWarehouseAnalytics;
GO

USE DataWarehouseAnalytics;
GO

-- Create Schemas

CREATE SCHEMA gold;
GO

CREATE TABLE gold.dim_customers(
    customer_key int,
    customer_id int,
    customer_number nvarchar(50),
    first_name nvarchar(50),
    last_name nvarchar(50),
    country nvarchar(50),
    marital_status nvarchar(50),
    gender nvarchar(50),
    birthdate date,
    create_date date
);
GO

CREATE TABLE gold.dim_products(
    product_key int ,
    product_id int ,
    product_number nvarchar(50) ,
    product_name nvarchar(50) ,
    category_id nvarchar(50) ,
    category nvarchar(50) ,
    subcategory nvarchar(50) ,
    maintenance nvarchar(50) ,
    cost int,
    product_line nvarchar(50),
    start_date date
);
GO

CREATE TABLE gold.fact_sales(
    order_number nvarchar(50),
    product_key int,
    customer_key int,
    order_date date,
    shipping_date date,
    due_date date,
    sales_amount int,
    quantity tinyint,
    price int
);
GO

TRUNCATE TABLE gold.dim_customers;
GO

BULK INSERT gold.dim_customers
FROM 'C:\Users\hhuzz\OneDrive - Lone Star College\2025 - SCM\data warehouse project data with baraa\EDA PROJECT\gold.dim_customers.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    TABLOCK
);
GO

TRUNCATE TABLE gold.dim_products;
GO

BULK INSERT gold.dim_products
FROM 'C:\Users\hhuzz\OneDrive - Lone Star College\2025 - SCM\data warehouse project data with baraa\EDA PROJECT\gold.dim_products.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    TABLOCK
);
GO

TRUNCATE TABLE gold.fact_sales;
GO

BULK INSERT gold.fact_sales
FROM 'C:\Users\hhuzz\OneDrive - Lone Star College\2025 - SCM\data warehouse project data with baraa\EDA PROJECT\gold.fact_sales.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    TABLOCK
);
GO

-----------
select distinct 
category 
from gold.dim_products

-------
-- explore all objects in the database 
select *
from INFORMATION_SCHEMA.tables 

-- Explore All columns in the database 
select * 
from INFORMATION_SCHEMA.columns 
where table_name = 'dim_customers'

-- Explore all countries where our customers come from 
select distinct country 
from  gold.dim_customers

-- Explore all categories 'The Major Divisions'
select distinct category, subcategory, product_name 
from  gold.dim_products 

-- Find the first and last order date 
-- How many years of saless are available 
select 
    MIN(order_date) as first_order,
    max (order_date) as last_order,
    datediff (year,   MIN(order_date), max (order_date)) as order_renge_years
from gold.fact_sales

-- Find the youngest and the oldest customer 
select 
    MIN(birthdate) as oldest_birthdate,
    datediff (year, min (birthdate), getdate()) as oldest_age,
    max (birthdate) as youngest_birthdate,
    datediff (year, max (birthdate), getdate()) as youngest_age
from gold.dim_customers

-- Find the Total Sales
Select 
    Sum (Sales_amount) as Total_Sales 
    from gold.fact_sales

-- Find how many items are sold
Select 
    Sum (quantity) as Total_quantity 
    from gold.fact_sales
  
-- Find the average selling price
select 
    avg (sales_amount) as Average_Selling_Price
    from gold.fact_sales

-- Find the Total number of Orders
select 
    count (distinct order_number) as Total_Orders
    from gold.fact_sales

-- Find the total number of products
select 
count (product_key) as total_products
    from gold.dim_products 

-- Find the total number of customers
select 
    count (customer_key) as total_customers 
from gold.dim_customers


-- Find the total number of customers that has placed an order
select 
    count (distinct customer_key) as Customers_with_orders 
from gold.fact_sales
where order_date is not null

-- Generate a Report that shows all key metrics of the business 

select  
'Total Sales' AS measure_name, SUM(sales_amount) AS measure_value FROM gold. fact_sales
UNION ALL
select 
'Total Quantity', SUM(quantity) FROM gold. fact_sales
UNION ALL
select 
'Average Price', AVG(price) FROM gold. fact_sales
UNION ALL
select 
'Total Nr. Orders', COUNT(DISTINCT order_number) FROM gold. fact_sales
UNION ALL
select 
'Total Nr. Products', COUNT(product_name) FROM gold. dim_products
UNION ALL
select 
'Total Nr. Customers', COUNT(customer_key) FROM gold.dim_customers

-- MAGNITUDE ANALYSIS
-- Compare the measure values by categories 
-- It helps us underderstand the importance of different categories 

-- Find total customers by countries
select 
    country,
    count (customer_key) as total_customers 
from gold.dim_customers
group by country 
order by country desc

-- Find total customers by gender
select 
    gender,
    count (customer_key) as total_customers 
from gold.dim_customers
group by gender 


-- Find total products by category
select 
    category,
    count (product_key) as Total_products
  from gold.dim_products
  group by category 


-- What is the average costs in each category?
select
category,
avg (cost) as Average_cost 
from gold.dim_products
group by Category 

-- What is the total revenue generated for each category?
select * 
from gold.fact_sales

select * 
from gold.dim_products

with revenue as 
(
select 
product_key,
price * quantity as RevenueT
from gold.fact_sales
)
select 
p.category,
sum (r.RevenueT) as total_revenue
from gold.dim_products p 
join revenue r
on p.product_key = r.product_key
group by p.category

-- Another simpler way for the same query since sales amount is given 
select 
p.category, 
sum (f.sales_amount) as Total_revenue 
from gold.dim_products p
join gold.fact_sales f 
on p.product_key = f.product_key
group by p.category 

-- Find total revenue is generated by each customer
select * 
from gold.dim_customers

select * 
from gold.fact_sales

select 
c.customer_key,
c.first_name, 
c.last_name,
sum(f.sales_amount) as Total_revenue 
from gold.dim_customers c
join gold.fact_sales f 
on c.customer_key = f.customer_key 
group by c.customer_key,
c.first_name, 
c.last_name
order by sum(f.sales_amount)  desc


-- RANKING ANALYSIS 
-- Top N performers and Bottom N performers 

-- which 5 products generate the highest revenue

select top 5 
product_key,
sum (sales_amount) as Total_sales 
from gold.fact_sales 
group by product_key
order by sum (sales_amount) desc

-- another way with product names 
select TOP 5
p.product_name,
SUM(f.sales_amount) total_revenue
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON p.product_key = f.product_key
GROUP BY p.product_name
ORDER BY total_revenue DESC

-- What are the 5 worst-performing products in terms of sales?
select TOP 5
p.product_name,
SUM(f.sales_amount) total_revenue
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON p.product_key = f.product_key
GROUP BY p.product_name
ORDER BY total_revenue 

-- Find the Top-10 customers who have generated the highest revenue

with ranked as 
(
select 
sum (sales_amount) as Total_Revenue, 
customer_key,
dense_rank () over (order by sum (sales_amount) desc) as rank 
from gold.fact_sales
group by customer_key
) 
select 
r.customer_key,
c.first_name,
c.last_name,
r.total_revenue,
r.rank 
from gold.dim_customers c 
join ranked r 
on c.customer_key = r.customer_key 
where rank <= 10
order by rank  

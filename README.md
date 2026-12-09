# SQL Exploratory Data Analysis: Retail Sales

Exploratory data analysis (EDA) of a retail sales data warehouse using **SQL Server**. The project explores the database structure, profiles customers and products, calculates the business's key metrics, and ranks the top- and bottom-performing products and customers.

## Tools

- **Microsoft SQL Server** and **SQL Server Management Studio (SSMS)**
- T-SQL: aggregations, joins, CTEs, window functions, `UNION ALL`, `INFORMATION_SCHEMA`

## Dataset

The data is a star schema in the `gold` layer of a sales data warehouse:

| Table | Type | Contents |
| --- | --- | --- |
| `gold.fact_sales` | Fact | One row per order line: order number, dates, product, customer, sales amount, quantity, price |
| `gold.dim_customers` | Dimension | Customer details: name, country, gender, birthdate |
| `gold.dim_products` | Dimension | Product details: name, category, subcategory, cost |

`fact_sales` links to the dimensions through `customer_key` and `product_key`.

## Repository Structure

```
sql-eda-project/
├── datasets/
│   ├── gold.dim_customers.csv
│   ├── gold.dim_products.csv
│   └── gold.fact_sales.csv
├── scripts/
│   └── exploratory_data_analysis.sql
└── README.md
```

## Analysis Steps

### 1. Database Exploration
Listed all tables and columns using `INFORMATION_SCHEMA.TABLES` and `INFORMATION_SCHEMA.COLUMNS` to understand the structure before analyzing.

### 2. Dimensions Exploration
Explored the countries customers come from, and the product hierarchy: category → subcategory → product.

### 3. Date Exploration
Found the first and last order dates, how many years of sales data are available, and the youngest and oldest customers' ages, using `MIN`, `MAX`, and `DATEDIFF`.

### 4. Measures Exploration (Key Metrics)
Calculated total sales, total quantity sold, average selling price, number of orders, products and customers, and customers who placed an order. Combined them into a single KPI report with `UNION ALL`:

```sql
SELECT 'Total Sales' AS measure_name, SUM(sales_amount) AS measure_value FROM gold.fact_sales
UNION ALL
SELECT 'Total Quantity', SUM(quantity) FROM gold.fact_sales
UNION ALL
SELECT 'Average Price', AVG(price) FROM gold.fact_sales
UNION ALL
SELECT 'Total Nr. Orders', COUNT(DISTINCT order_number) FROM gold.fact_sales
UNION ALL
SELECT 'Total Nr. Products', COUNT(product_name) FROM gold.dim_products
UNION ALL
SELECT 'Total Nr. Customers', COUNT(customer_key) FROM gold.dim_customers;
```

### 5. Magnitude Analysis
Compared measures across dimensions to see where the business is concentrated:
- Customers by country and by gender
- Products and average cost by category
- Total revenue by category and by customer (joining the fact table to the dimensions)

### 6. Ranking Analysis
Identified the top and bottom performers:
- Top 5 and bottom 5 products by revenue (`TOP` with `ORDER BY`)
- Top 10 customers by revenue, using a CTE with `DENSE_RANK()`:

```sql
WITH ranked AS (
    SELECT
        customer_key,
        SUM(sales_amount) AS total_revenue,
        DENSE_RANK() OVER (ORDER BY SUM(sales_amount) DESC) AS rank
    FROM gold.fact_sales
    GROUP BY customer_key
)
SELECT r.customer_key, c.first_name, c.last_name, r.total_revenue, r.rank
FROM gold.dim_customers c
JOIN ranked r ON c.customer_key = r.customer_key
WHERE r.rank <= 10
ORDER BY r.rank;
```

## Key Findings

<!-- Replace each line below with a real result from your queries, then delete this comment. -->
- Sales data covers **[X] years**, from [first order date] to [last order date].
- Total sales: **[amount]** from **[number] orders** placed by **[number] customers**.
- **[Category]** generates the most revenue: about [X]% of total sales.
- Most customers are based in **[country]**.
- The top product by revenue is **[product name]**.

## SQL Skills Demonstrated

- Filtering, sorting, and `DISTINCT`
- Aggregate functions: `SUM`, `AVG`, `COUNT`, `MIN`, `MAX`
- `GROUP BY` for category- and customer-level analysis
- `INNER` and `LEFT` joins between fact and dimension tables
- Common Table Expressions (CTEs)
- Window functions: `DENSE_RANK() OVER()`
- Date functions: `DATEDIFF`, `GETDATE`
- Combining results with `UNION ALL`

## How to Run

1. Create a database in SQL Server and a schema called `gold`.
2. Import the three CSV files from `datasets/` into `gold.dim_customers`, `gold.dim_products` and `gold.fact_sales`. You can use SSMS's **Import Flat File** wizard.
3. Open `scripts/exploratory_data_analysis.sql` in SSMS and run the queries section by section.

## Credits

Built by following the [SQL Exploratory Data Analysis tutorial](https://www.youtube.com/watch?v=6cJ5Ji8zSDg) by **Data With Baraa** on YouTube. The dataset and project structure come from that tutorial.

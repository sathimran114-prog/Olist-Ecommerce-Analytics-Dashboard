# Olist E-Commerce Analytics Dashboard

## Project Overview

This end-to-end Data Analytics portfolio project analyzes e-commerce sales, customer behavior, and delivery performance using PostgreSQL and Power BI.

The project transforms raw e-commerce data into an interactive, multi-page dashboard designed to explore business performance and identify operational improvement opportunities.

## Tools & Technologies

- **PostgreSQL** — Database design, SQL queries, joins, analytical views, and data preparation
- **pgAdmin** — Database management and query execution
- **Power BI Desktop** — Data modeling, DAX measures, interactive dashboards, and data visualization
- **DAX** — KPI calculations and analytical measures
- **GitHub** — Project documentation and portfolio presentation

## Dataset

The project uses the Brazilian Olist E-Commerce dataset.

The database tables used in this project include:

- `olist.customers`
- `olist.orders`
- `olist.order_items`

## Data Preparation & SQL Analysis

The raw data was structured and prepared in PostgreSQL.

Key SQL techniques used:

- CREATE TABLE and data type definitions
- Primary and foreign keys
- INNER JOIN and LEFT JOIN
- GROUP BY and aggregate functions
- Common Table Expressions (CTEs)
- CASE WHEN statements
- Date and timestamp calculations
- Analytical views
- DISTINCT counts
- Missing value analysis

An analytical view named `olist.vw_sales_orders` was created to combine customer, order, product-item, sales, freight, and delivery information for Power BI analysis.

## Data Quality & Delivery Status

Delivery status was classified into:

- **On-Time:** Actual delivery date was not later than the estimated delivery date.
- **Late:** Actual delivery date exceeded the estimated delivery date.
- **NULL:** Actual or estimated delivery date was unavailable.

The analytical view retained records with unavailable delivery status, while delivery performance rates were calculated using orders with known delivery status.

## Dashboard Structure

### Page 1 — E-Commerce Sales Overview

An overview of e-commerce sales and order performance through interactive KPIs and visualizations.

![Sales Overview](images/page1-sales-overview.png)

### Page 2 — Customer Analysis

Explores customer distribution, geographical performance, and one-time versus repeat customer behavior.

![Customer Analysis](images/page2-customer-analysis.png)

### Page 3 — Delivery & Fulfillment Performance

Analyzes delivery speed, late orders, geographical delivery differences, and potential logistics risks.

Key features:

- Average Delivery Days
- Late Orders
- Late Order Rate %
- On-Time Rate %
- Monthly Average Delivery Days trend
- Top 10 States by Average Delivery Days
- State-wise Delivery Performance table
- Conditional formatting for delivery risk
- Dynamic Delivery Insight section
- Interactive Customer State, Delivery Status, and Order Month slicers

![Delivery & Fulfillment Performance](images/page3-delivery-fulfillment.png)

## Key Delivery Insights

Based on the overall analytical results:

| Metric | Value |
|---|---:|
| Total Orders | 99,441 |
| On-Time Orders | 88,649 |
| Late Orders | 7,827 |
| Orders with Known Delivery Status | 96,476 |
| Orders with Unavailable Delivery Status | 2,965 |
| Late Order Rate | 8.11% |
| On-Time Rate | 91.89% |
| Average Delivery Days | 12.43 |

AP and RR recorded the highest average delivery times in the dashboard view. Reviewing high-delay regions and evaluating estimated delivery-date buffers may help identify opportunities for logistics improvement.

## Repository Contents

- `olist_postgresql.sql` — PostgreSQL database schema, analytical queries, and view.
- `Olist-Ecommerce-Dashboard.pbix` — Interactive Power BI report.
- `images/` — Dashboard screenshots.

## How to Use

1. Open the PostgreSQL script in pgAdmin and configure the required database and source data.
2. Execute the database creation and analytical queries as appropriate.
3. Open the Power BI report in Power BI Desktop.
4. Configure data source credentials if required.
5. Explore the report using interactive slicers and visualizations.

## Project Objective

The objective of this project is to demonstrate practical Data Analytics skills by combining SQL-based data preparation, data modeling, DAX calculations, and interactive business intelligence reporting in an end-to-end portfolio project.

### Dashboard Preview

#### 1. Sales Overview
![Sales Overview](images/page1-sales-overview.png)

#### 2. Customer Analysis
![Customer Analysis](images/page2-customer-analysis.png)

#### 3. Delivery & Fulfillment
![Delivery & Fulfillment](images/page3-delivery-fulfillment.png)

## Author

**Fatima Imran**  
Aspiring Data Analyst | Excel • SQL • Power BI

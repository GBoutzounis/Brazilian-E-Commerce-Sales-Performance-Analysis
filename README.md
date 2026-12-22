# Brazilian E-Commerce: Sales Performance Analysis

An end-to-end analytics project on the [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce): relational modelling and SQL analysis in **MySQL**, and an interactive dashboard in **Power BI**.

![Dashboard](images/Brazilian_Dashboard.png)

## Table of contents

- [Overview](#overview)
- [Business questions](#business-questions)
- [Key takeaways](#key-takeaways)
- [Recommendations](#recommendations)
- [Dataset](#dataset)
- [Database design](#database-design)
- [Data preparation](#data-preparation)
- [SQL analysis](#sql-analysis)
- [Dashboard](#dashboard)
- [Notes and limitations](#notes-and-limitations)
- [Repository structure](#repository-structure)
- [Tools](#tools)
- [Author](#author)

## Overview

Olist is a Brazilian marketplace that connects small businesses to customers. This project loads the public Olist data into a MySQL database, defines primary and foreign keys, answers five sales-performance questions with SQL, and presents the results in a one-page Power BI dashboard. It ends with business recommendations on where the company should focus to grow its sales.

## Business questions

1. How do sales evolve month by month?
2. Which months have the highest sales?
3. What are the 10 most popular product categories?
4. Which categories generate the highest revenue?
5. Which Brazilian states place the most orders?

## Key takeaways

- **Sales grew strongly, then plateaued.** Monthly sales rose from about 112K BRL in January 2017 to a peak of about 988K BRL in November 2017. Throughout 2018 they stayed between roughly 0.83M and 0.98M BRL.
- **Highest months.** November 2017 is the top month, followed by May 2018 and April 2018.
- **Popular is not the same as profitable.** `bed_bath_table` leads by number of orders (about 9.3K), but `health_beauty` (about 1.23M BRL) and `watches_gifts` (about 1.17M BRL) lead by revenue. `watches_gifts` is only 7th by orders but 2nd by revenue, so it earns roughly twice as much revenue per order as `bed_bath_table`.
- **Different top 10 lists.** `telephony` is in the top 10 by orders but not by revenue (lower-value items), while `cool_stuff` is in the top 10 by revenue but not by orders.
- **Orders are highly concentrated.** São Paulo (SP) alone accounts for 40,501 of 96,478 delivered orders (about 42%). SP, RJ and MG together make up about two-thirds of all orders.

## Recommendations

1. **Protect the Southeast core and grow the next tier.** SP, RJ and MG generate most of the orders, so delivery speed and service quality there matter most. The next largest states (RS, PR, SC, BA) are the most realistic growth targets.
2. **Promote high-value categories, cross-sell with high-volume ones.** Use campaigns and bundles for `watches_gifts`, `health_beauty` and `cool_stuff`, which earn more per order. Use high-volume categories such as `bed_bath_table` and `telephony` to bring customers in and cross-sell.
3. **Plan around the November peak and look for new growth levers.** Prepare campaigns and stock ahead of November, and develop new levers (new regions, categories or retention), since 2018 sales flattened.

## Dataset

- **Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle (about 100,000 orders placed between 2016 and 2018). Please check the Kaggle page for the dataset's license and terms of use.
- **Tables used (7):** customers, orders, order items, order payments, products, sellers, and the product category name translation.
- **Not loaded:** the geolocation table (about 1 million rows) and the reviews table. Neither is needed for the sales questions.

The raw CSV files are not included in this repository. Download them from Kaggle.

## Database design

The data is stored in a MySQL schema called `olist`. Every table has a primary key, and relationships are enforced with foreign keys defined as `ON DELETE NO ACTION ON UPDATE CASCADE`.

![EER diagram](images/EER_Diagram.png)

| Table | Primary key | Foreign keys |
|---|---|---|
| `customers` | `customer_id` | |
| `sellers` | `seller_id` | |
| `product_category_name_translation` | `brazilian_name` | |
| `products` | `product_id` | `product_category_name` references `product_category_name_translation` |
| `orders` | `order_id` | `customer_id` references `customers` |
| `order_items` | `order_id`, `order_item_id` | `order_id` references `orders`; `product_id` references `products`; `seller_id` references `sellers` |
| `order_payments` | `order_id`, `payment_sequential` | `order_id` references `orders` |

## Data preparation

1. **Import.** The CSV files were imported with the MySQL Workbench Table Data Import Wizard.
2. **Empty values.** Empty strings were converted to `NULL` with `NULLIF` (delivery dates for undelivered orders, product categories, and so on).
3. **Products import.** The wizard skipped products with blank numeric fields. The table was re-imported with those columns as text, blanks were converted to `NULL`, and the columns were then converted to `INT`.
4. **Data types.** Key columns were changed from `TEXT` to `VARCHAR` so they can be used as keys, and date columns were converted to `DATETIME`.
5. **Keys.** Primary and foreign keys were added after the data was loaded.
6. **Missing translations.** Two product categories had no entry in the translation table (`pc_gamer` and `portateis_cozinha_e_preparadores_de_alimentos`). They were added manually so the foreign key could be created.

## SQL analysis

All queries use the same definitions so the results are comparable:

- **Orders:** only orders with `order_status = 'delivered'` (96,478 orders).
- **Sales / revenue:** `SUM(order_items.price)`, which excludes freight. Currency is BRL.
- **Order counts:** `COUNT(DISTINCT order_id)`, so an order counts once per category or state.
- **Category names:** English names from the translation table.
- **State:** the customer's state (`customers.customer_state`).

| Query | Answers |
|---|---|
| `sql/monthly_sales.sql` | Questions 1 and 2 |
| `sql/categories_orders.sql` | Question 3 |
| `sql/categories_sales.sql` | Question 4 |
| `sql/orders_by_state.sql` | Question 5 |
| `sql/checks.sql` | Validation checks (date range, totals) |

Example: monthly sales.

```sql
SELECT
    DATE_FORMAT(orders.order_purchase_timestamp, '%Y-%m') AS month,
    ROUND(SUM(order_items.price), 2) AS monthly_sales
FROM olist.orders
JOIN olist.order_items
    ON orders.order_id = order_items.order_id
WHERE orders.order_status = 'delivered'
GROUP BY month
ORDER BY month;
```

### Validation

- The delivered-orders count (96,478) matches the sum of orders across all states.
- The sum of the monthly sales matches the total `SUM(price)` for delivered orders.
- The date range of delivered purchases was checked (15 Sept 2016 to 29 Aug 2018) to find incomplete months.

## Dashboard

The Power BI dashboard loads the query results with the MySQL connector (Advanced options, SQL statement) and contains:

- a line chart of monthly sales,
- top 10 categories by orders and by revenue (the top bar is highlighted),
- a filled map of orders by state,
- a top 10 ranking of states,
- a state slicer for the state-level visuals.

Each chart has a subtitle with its main takeaway. The file is in [`powerbi/`](powerbi/). To refresh the data from MySQL, Power BI Desktop needs **MySQL Connector/NET 8.0.x (64-bit)** installed.

## Notes and limitations

- **Delivered orders only.** Cancelled and not-yet-delivered orders are excluded. Recent orders may not have been delivered yet, which can understate the latest months.
- **Sparse 2016 data.** September 2016 starts on the 15th, there are no delivered orders in November 2016, and December 2016 has only one. The monthly chart therefore starts in January 2017.
- **Freight excluded.** Sales are item prices only.
- **Products without a category** (about 610) are excluded from the category rankings.
- **State = customer's state,** not the seller's.
- **Not causal.** The dataset shows what sold and where, not why. The recommendations are suggestions based on the observed patterns.

## Repository structure

```
.
├── README.md
├── images/
│   ├── Brazilian_Dashboard.png
│   └── EER_Diagram.png
├── sql/
│   ├── monthly_sales.sql
│   ├── categories_orders.sql
│   ├── categories_sales.sql
│   ├── orders_by_state.sql
│   └── checks.sql
└── powerbi/
    └── Brazilian.pbix
```

## Tools

- MySQL 8 and MySQL Workbench (data import, SQL, EER diagram)
- Power BI Desktop (dashboard)

## Author

Ioannis Boutzounis

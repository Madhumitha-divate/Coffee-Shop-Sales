# ☕ Coffee Shop Sales Analysis | Power BI + SQL

An interactive Power BI dashboard, backed by SQL queries, that analyzes **149,116 transactions** from a 3-store coffee shop chain (January to June 2023). It answers: **What sells, where, and when, and where can the business improve?**

## 📸 Dashboard Preview

![Coffee Summary](Dashboard/Coffee%20Summary%20Jan%20month.png)
![Coffee Summary](Dashboard/Coffee%20Summary%20Feb%20Month.png)
[📸 View all screenshots](Dashboard)

## 🎯 Business Questions
1. How are total sales, orders and quantity sold changing month over month?
2. Which products and categories drive revenue?
3. How do the three stores compare?
4. Which days and hours are busiest?
5. What should the business look into next?

## 📦 Dataset
| | |
|---|---|
| Rows | 149,116 transactions |
| Period | 1 Jan 2023 to 30 Jun 2023 |
| Stores | 3 (Astoria, Hell's Kitchen, Lower Manhattan) |
| Products | 80 products in 9 categories |
| Columns | transaction_id, transaction_date, transaction_time, transaction_qty, store_id, store_location, product_id, unit_price, product_category, product_type, product_detail |

**Sales** = `unit_price × transaction_qty`

## 🛠 Tools
Power BI (DAX, Power Query) · SQL (MySQL) · Excel

## 📁 Repository Structure
```
├── README.md
├── coffee_shop_kpi_queries.sql
├── coffee shop sales.pbix
├── Coffee Shop Sales.xlsx
└── Dashboard/
```

## 📊 Dashboard Features
- **KPI cards**: total sales, total orders, total quantity sold, each with month-over-month change
- **Calendar filter** to pick any month, plus a hover tooltip showing sales, orders and quantity for a single day
- **Daily sales trend** with an average line
- **Weekday vs weekend** sales split
- **Sales by store location**
- **Sales by product category** and **Top 10 product types**
- **Day × hour heat map** to find peak trading times

## 🧮 SQL
All queries are in [`coffee_shop_kpi_queries.sql`](coffee_shop_kpi_queries.sql). They use aggregations, `CASE` statements, subqueries and window functions: `LAG()` for month-over-month change and `AVG() OVER ()` to flag days above or below the average.

Example: total sales for June 2023
```sql
SELECT ROUND(SUM(unit_price * transaction_qty)) AS total_sales
FROM coffeeshop
WHERE transaction_date >= '2023-06-01'
  AND transaction_date <  '2023-07-01';
```

## 🔍 Key Findings
**Headline numbers:** $698,812 total sales · 149,116 orders · 214,470 units sold

**1. Sales doubled in six months**
- *What happened:* Monthly sales grew from $81.7K in January to $166.5K in June 2023. Growth slowed in June (+6.2% vs May, after +31.8% in May).
- *Why it matters:* Demand is growing, but the slowing growth rate is worth watching.
- *What to do:* Compare with more months of data to check whether June's slowdown is a trend or a one-off.

**2. The morning rush drives nearly half of sales**
- *What happened: 7 to 10 AM brings in about 46% of all sales, and 10 AM is the busiest hour in 5 of    6 months (9 AM in January).
- *Why it matters:* Staffing and stock matter most before 11 AM.
- *What to do:* Make sure the morning shift is fully staffed and the best-selling items (coffee is 38.6% of sales, tea 28.1%) are always in stock.

**3. Lower Manhattan is almost silent in the last hour**
- *What happened:* From 7 to 8 PM, Lower Manhattan made only **$737** in six months, compared with **$16.9K** at Astoria and **$10.8K** at Hell's Kitchen.
- *Why it matters:* The store may be paying staff and running costs for very little revenue in that hour.
- *What to do:* The manager could review Lower Manhattan's closing time. (This needs cost data to confirm.)

**4. Compare averages, not totals**
- *What happened:* June 2023 had five Thursdays and five Fridays but only four of every other weekday. Totals made Thursday and Friday look best ($27.3K and $28.2K), but per-day averages are almost identical: Saturday $5.7K, Friday $5.6K, Monday $5.6K, Thursday $5.5K.
- *Why it matters:* Using totals would lead to wrong conclusions about the best days.
- *What to do:* Judge days of the week by average sales per day. The query is in section 3 of the SQL file.

**5. The three stores are evenly matched**
- Hell's Kitchen 33.8%, Astoria 33.2%, Lower Manhattan 32.9% of total sales. The difference between stores is in *when* they sell (see finding 3), not how much.

**Stores peak at different hours**
- *What happened:* Hell's Kitchen and Lower Manhattan peak at 9 AM, while Astoria peaks at 10 AM. The overall 10 AM peak is a blend of the three stores.
- *Why it matters:* One staffing rota for all three stores may not fit each store's demand.
- *What to do:* Plan morning shifts per store, and confirm with cost and staffing data.
- 
## ⚠️ Limitations
- Only six months of data (Jan to Jun 2023), so yearly seasonality can't be judged.
- There is no cost or profit data, so recommendations are based on sales only and should be confirmed with the business.

## ▶️ How to Use
1. Open `dashboard/coffee shop sales.pbix` in Power BI Desktop.
2. Use the month filter and hover over the charts for details.
3. Run `coffee_shop_kpi_queries.sql` in MySQL after loading `Coffee Shop Sales.xlsx` into a table named `coffeeshop`.

## 👤 Author
**Madhumitha Divate**
[LinkedIn](https://www.linkedin.com/in/madhumitha-divate) · [GitHub](https://github.com/Madhumitha-divate)

# Pizza Sales Analysis using SQL

> A Data Analyst portfolio project — turning a year of pizza restaurant transaction data into concrete revenue, product, and timing insights using pure MySQL: joins, aggregates, subqueries, and window functions.

---

## Business Problem

This project is built around a pizza restaurant that has a full year of order data sitting in four relational tables — but before this project, nobody had actually queried it to answer basic operating questions:

- How much revenue did the business generate, and which pizzas actually drove it?
- Is "most ordered" the same as "most profitable" — or are there pizzas that sell a lot but earn little?
- When are orders actually happening during the day, and does staffing match that pattern?
- Which pizza sizes and categories deserve more menu focus, and which are dead weight?

The goal was to answer these directly from the relational data — with SQL doing the joining, aggregating, and ranking — rather than guessing from gut feel.

### Objectives

- Calculate total orders, total revenue, and average order value as baseline numbers
- Identify which pizzas and categories actually drive revenue, not just order volume
- Break down demand by size and by hour of day
- Use window functions to rank the top pizzas within each category, not just overall
- Track cumulative revenue over the year to see how growth actually behaved

### Who This Would Matter To (Stakeholders)

- **Restaurant Manager** — wants to know peak hours to plan staffing
- **Menu/Category Manager** — wants to know which pizzas and categories to keep, promote, or retire
- **Owner/Finance** — wants a trustworthy revenue and order-value baseline before making pricing decisions

---

## Table of Contents

- [Dataset Overview](#dataset-overview)
- [Database Structure](#database-structure)
- [SQL Analysis Performed](#sql-analysis-performed)
- [Key Findings](#key-findings)
- [Key Insights & Recommendations](#key-insights--recommendations)
- [Repository Structure](#repository-structure)
- [Tools Used](#tools-used)
- [Limitations](#limitations)

---

## Dataset Overview

| Table | Rows | What one row means |
|---|---|---|
| `orders` | 21,350 | One customer order |
| `orders_details` | 48,620 | One pizza line item within an order |
| `pizzas` | 96 | One specific pizza (a type + size + price combination) |
| `pizza_types` | 32 | One pizza type (name, category, ingredients) |

**Period covered:** January 1, 2015 – December 31, 2015 (a full year)

---

## Database Structure

Database name: **`pizzahut`**, in MySQL.

```
pizza_types  → pizzas          (pizza_type_id)
pizzas       → orders_details  (pizza_id)
orders       → orders_details  (order_id)
```

`pizza_types` and `pizzas` split "what a pizza is" from "what size/price variant of it exists" — every query that touches revenue has to join across all three tables (`pizza_types` → `pizzas` → `orders_details`) since name, category, and price all live in different tables.

---

## SQL Analysis Performed

**Flow:** Create schema → preview all four tables → basic KPIs → product-level analysis → time-based analysis → revenue ranking with window functions

### Basic Analysis
- Total orders placed
- Total revenue generated
- Highest-priced pizza
- Most ordered pizza names and sizes

### Intermediate Analysis
- Quantity sold by category
- Order distribution by hour
- Average pizzas ordered per day
- Category-wise menu variety (how many pizza types exist per category)

### Advanced Analysis
- Top 3 pizzas by revenue, overall and **within each category** using `RANK() OVER (PARTITION BY category ORDER BY revenue DESC)`
- Percentage revenue contribution of each category, using a correlated subquery against the grand total
- Cumulative revenue over time using `SUM() OVER (ORDER BY order_date)`
- Average order value (`total revenue / distinct orders`)
- Revenue broken down by pizza size

##### Full SQL: [`pizza_sales_analysis.sql`](https://github.com/Saurabh140504/Pizza_Sales_Analysis_MySql/tree/main/Pizza%20Sales%20Analysis/SQL%20Queries)

---

## Key Findings

*(All figures below were verified by re-running the actual queries in this file against the dataset.)*

| KPI | Result |
|---|---|
| Total Orders | 21,350 |
| Total Pizzas Sold | 49,574 |
| Total Revenue | $817,860.05 |
| Average Order Value | $38.31 |
| Highest-Priced Pizza | The Greek Pizza (XXL) — $35.95 |
| Busiest Hour | 12 PM (2,520 orders) — followed by 1 PM (2,455) and 6 PM (2,399) |
| Most Ordered Size (by quantity) | Large — 18,956 pizzas |

**Top 5 pizzas by quantity sold:**

| Pizza | Quantity |
|---|---|
| The Classic Deluxe Pizza | 2,453 |
| The Barbecue Chicken Pizza | 2,432 |
| The Hawaiian Pizza | 2,422 |
| The Pepperoni Pizza | 2,418 |
| The Thai Chicken Pizza | 2,371 |

**Top 3 pizzas by revenue overall:**

| Pizza | Revenue |
|---|---|
| The Thai Chicken Pizza | $43,434.25 |
| The Barbecue Chicken Pizza | $42,768.00 |
| The California Chicken Pizza | $41,409.50 |

**Revenue share by category:**

| Category | Revenue % |
|---|---|
| Classic | 26.91% |
| Supreme | 25.46% |
| Chicken | 23.96% |
| Veggie | 23.68% |

**A gap worth noting:** the *quantity* leaderboard (Classic Deluxe, Barbecue Chicken, Hawaiian, Pepperoni, Thai Chicken) is not the same list as the *revenue* leaderboard (Thai Chicken, Barbecue Chicken, California Chicken). Chicken-category pizzas are priced higher per size, so they punch above their order-count weight in revenue — a pizza doesn't have to be the most-ordered to be the most valuable.

**Revenue by size:**

| Size | Revenue |
|---|---|
| Large | $375,318.70 |
| Medium | $249,382.25 |
| Small | $178,076.50 |
| X-Large | $14,076.00 |
| XX-Large | $1,006.60 |

---

## Key Insights & Recommendations

**1. Large is the size that matters most, by a wide margin.** It drives 46% of total revenue ($375K of $818K) and the highest order count. → Worth prioritizing Large-size promotions and making sure Large is never out of stock during peak hours, since it's the size doing the most financial work.

**2. Popularity and profitability aren't the same thing.** The Classic Deluxe sells the most units, but the Thai Chicken, Barbecue Chicken, and California Chicken pizzas generate the most revenue. → Menu design and upsell prompts should lean on the revenue leaders, not just the order-count leaders — a "most popular" badge on Classic Deluxe alone is leaving the higher-margin Chicken pizzas under-promoted.

**3. Category revenue is more balanced than category variety suggests.** Veggie has the most menu variants (9 types) but the lowest revenue share (23.68%), while Classic has fewer variants (8) but the highest share (26.91%). → A leaner, better-curated Veggie lineup focused on its actual top performers (Four Cheese, Mexicana, Five Cheese) may perform as well as the current full lineup, freeing up menu space.

**4. Lunch and dinner are two distinct peaks, not one long rush.** Orders cluster sharply around 12–1 PM (lunch) and 5–7 PM (dinner), with a clear mid-afternoon lull (2–3 PM). → Staffing should flex around these two windows specifically rather than being spread evenly across open hours.

**5. XL and XXL sizes are effectively a niche, not a core offering.** Combined, they account for just under 2% of revenue. → Worth checking whether these sizes are worth the ingredient/prep overhead, or whether they exist mainly for a small set of loyal high-volume customers.

---

## Repository Structure

```
Pizza-Sales-Analysis/
│
├── Dataset/
│   ├── orders.csv
│   ├── order_details.csv
│   ├── pizzas.csv
│   └── pizza_types.csv
│
├── SQL Queries/
│   └── pizza_sales_analysis.sql
│
├── Screenshots/
│
└── README.md
```

---

## Tools Used

| Stage | Tools & Techniques |
|---|---|
| Database | MySQL / MySQL Workbench |
| Query Techniques | `JOIN`, `GROUP BY`, aggregate functions (`SUM`, `COUNT`, `AVG`, `ROUND`), correlated subqueries, `RANK() OVER (PARTITION BY ... ORDER BY ...)`, `SUM() OVER (ORDER BY ...)` for running totals |
| Data | 4-table relational schema: `orders`, `orders_details`, `pizzas`, `pizza_types` |

---

## Limitations

- This is one calendar year (2015) from one restaurant — findings describe this business in this period, not a universal pizza-industry benchmark.
- The dataset has no cost or ingredient-price data, so "revenue" here is top-line sales, not profit margin — a pizza that sells well isn't necessarily the most profitable one once ingredient cost is factored in.
- No customer-level identifier exists in this schema, so repeat-customer behavior, loyalty patterns, and customer segmentation aren't answerable from this data.
- Day-of-week analysis shows Friday as the single busiest day (3,538 orders) and Sunday the quietest (2,624) — this project doesn't go further into *why* (e.g., promotions, local events), since that context isn't in the data.
- No cost was found to be missing or duplicated on inspection, but a formal completeness/uniqueness audit (row counts vs. expected, orphan-key checks) wasn't run before analysis, unlike a full production-grade validation pass.

---

Thanks for reading this far. Happy to walk through any part of this in more detail.

**Connect with me:** [LinkedIn](https://www.linkedin.com/in/saurabh-chaudhari-ds/)

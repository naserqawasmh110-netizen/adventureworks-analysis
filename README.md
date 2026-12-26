# Sales & Financial Performance Analysis (AdventureWorks)

End-to-end data analytics project using **Python, SQL, Excel and Power BI**.
The goal is to act as a data analyst for a company running an ERP system and answer
management questions about revenue, profitability, customers and sales performance.

## Business Questions

1. What are total revenue, profit and margin, and how did they trend monthly and yearly?
2. Which products and categories are the most profitable? Which sell a lot but have weak margins?
3. Which regions perform best?
4. Who are the top 10% of customers and what share of revenue do they represent (80/20 rule)?
5. What is the repeat purchase rate and how many customers did not return (retention)?
6. How would a change in price, volume or cost affect profit (what-if scenario)?
7. What recommendations would increase profitability?

## Tools and Workflow

| Stage | Tool | Output |
|---|---|---|
| 1. Planning | GitHub / Markdown | Questions, repo structure |
| 2. Cleaning and EDA | Python (pandas, matplotlib, seaborn) | Clean dataset, exploratory charts |
| 3. Deep analysis | SQL (JOINs, CTEs, Window Functions) | Query scripts answering each question |
| 4. Executive summary | Excel | Pivot tables, charts, scenario analysis |
| 5. Dashboard | Power BI (Star Schema, DAX) | Interactive multi-page dashboard |
| 6. Documentation | README, LinkedIn | Findings and recommendations |

## Repository Structure

```
adventureworks-analysis/
├── data/
│   ├── raw/          # original files (never edit)
│   └── clean/        # cleaned data
├── notebooks/        # Python notebooks
├── sql/              # SQL queries
├── excel/            # Excel workbooks
├── powerbi/          # Power BI file
├── images/           # screenshots
└── README.md
```

Note: add `data/` to `.gitignore` so large files are not pushed to GitHub.

## Progress

- [x] Stage 1: Planning and setup
- [x] Stage 2: Python cleaning and EDA
- [x] Stage 3: SQL analysis
- [x] Stage 4: Excel summary
- [x] Stage 5: Power BI dashboard
- [ ] Stage 6: Documentation and publishing

## Data Notes

- 56,046 order lines (Jan 2020 to Jun 2022) across 10 CSV files; 2022 covers only 6 months, so year comparisons use Jan-Jun (H1) of each year.
- The customer file contained 6 junk rows (export metadata and corrupted keys) that broke joins until removed; 18,148 valid customers remain.
- Revenue and profit are estimates: order quantity x current list price / cost. No discounts or historical price changes are available.

## Key Findings (Python EDA)

**Overall:** estimated revenue about 24.9M, profit about 10.5M, margin 42.0%.

1. **Growth is mostly catalog expansion.** Until June 2021 only bikes were sold. Accessories and Clothing launched in July 2021, and Touring Bikes first appear in 2022 (1,313 units in H1 2022).
2. **Bikes drive the money.** Bikes are about 95% of revenue (23.6M); Accessories have the highest margin (63%) but only 0.9M revenue.
3. **Bike volume vs revenue (H1):** units 1,169 (2020), 1,706 (2021), 5,689 (2022). Revenue 3.74M, 2.95M, 8.47M. Average price per bike sold fell from about 3,200 to about 1,490 while the number of bike products sold rose from 25 to 60, which is consistent with cheaper models entering the mix (not verified at product level).
4. **Profit is concentrated.** Six Mountain-200 variants generate about 32% of total profit; the top 10 products about 41%.
5. **Markets:** United States and Australia together account for about 62% of revenue. Margins are nearly identical across countries (41.5% to 42.8%), because price and cost are fixed per product in this dataset.
6. **Customers:** 17,416 active customers. The top 10% generate 40.3% of revenue. Overall, 33.6% placed more than one order over the whole period (not time-adjusted, see SQL Findings).
7. **Returns:** 1,828 units returned (2.2% of units sold), estimated value about 765K (about 3% of revenue). Return rate by category: Bikes 3.1%, Clothing 2.2%, Accessories 2.0%. Bikes account for about 96% of returned value. Highest subcategory rate: Shorts 4.2%.

## SQL Findings (SQLite, queries in `sql/`)

Results were cross-checked against the Python figures (same totals, same top products, same return rates).

1. **Monthly growth (`01`)**: the biggest month-over-month jump outside December is July 2021 (+52.7%), when Accessories and Clothing launched. December rises in both years (+72.6% in 2020, +44.2% in 2021), followed by a January drop (about -23% and -22%); with only two years this suggests seasonality but does not prove it.
2. **Top products per category (`02`)**: Mountain-200 variants lead Bikes; Fender Set - Mountain leads Accessories (about 54K profit); Women's Mountain Shorts lead Clothing (about 15K).
3. **Customer concentration (`03`)**: top 10% of customers = 40.4% of revenue, top 20% = 65.3%, top 30% = 81.5%; the bottom 50% contribute about 3%. The 80/20 pattern is reached at roughly 30% of customers.
4. **Return rate (`04`)**: Accessories 2.0%, Bikes 3.1%, Clothing 2.2% (returned units / sold units).
5. **Repeat purchase (`05`, `06`)**:
   - Customers who bought again, by year of first purchase (full period): 2020 = 93.2%, 2021 = 37.0%, 2022 = 6.9%. These are not comparable because earlier cohorts had more time to return.
   - Fair comparison, repeat within 180 days of the first purchase: 2021 cohort = 15.9% (1,259 of 7,929 customers). 2020 cohort = 0.0%.
   - **Data caveat:** in 2020 every order line belongs to a different customer (2,630 lines, 2,630 customers) and none returned within 180 days, yet 93% bought again later. This is unusual for real retail data and may indicate generated sample data; retention conclusions are therefore based on the 2021 cohort only.

## Excel Summary (`excel/sales_data.xlsx`)

The workbook holds the cleaned data as a table (`SalesData`) plus pivot tables and charts: revenue by category and year, top 10 products by profit, and revenue / profit / margin by country. The `Executive_Summary` sheet shows the KPIs (formulas on the table) and a what-if scenario with three inputs (price, volume, cost).

**Scenario (price +5%, volume -2%, cost 0%):** revenue 25.64M, profit 11.47M (+1.01M), margin 44.74% (+2.76 percentage points). These are hypothetical assumptions, not a forecast.

## Power BI Dashboard (`powerbi/adventureworks_dashboard.pbix`)

**Model:** star schema with `Sales` as the fact table (the three yearly sales files appended in Power Query) and `Product`, `Subcategories`, `Categories`, `customers`, `Territory`, `Calendar` and `Returns` as dimensions (8 many-to-one relationships, single direction).

**DAX measures**

```
Revenue = SUMX(Sales, Sales[OrderQuantity] * RELATED(Product[ProductPrice]))
Cost    = SUMX(Sales, Sales[OrderQuantity] * RELATED(Product[ProductCost]))
Profit  = [Revenue] - [Cost]
Margin % = DIVIDE([Profit], [Revenue])

Revenue H1 = CALCULATE([Revenue], FILTER(Calendar, Calendar[MonthNum] <= 6))
Revenue H1 PY =
    VAR y = MAX(Calendar[Year])
    RETURN CALCULATE([Revenue H1], ALL(Calendar), Calendar[Year] = y - 1)
H1 YoY % = DIVIDE([Revenue H1] - [Revenue H1 PY], [Revenue H1 PY])
```

Calendar columns: `Year`, `MonthNum` and `Month Start`. Because 2022 only covers Jan-Jun, growth is measured H1 versus H1.

**Overview** (KPI cards, monthly revenue, revenue by category, year and country slicers)

![Overview](images/dashboard_overview.png)

**Products** (top 10 products by profit, margin by category)

![Products](images/dashboard_products.png)

**Regions** (revenue, profit and margin by country)

![Regions](images/dashboard_regions.png)

**Growth** (H1 revenue versus the previous year)

![Growth](images/dashboard_growth.png)

**Dashboard findings**

- Totals match Python, SQL and Excel: revenue 24,914,587, profit 10,457,715, margin 41.97%, 56,046 order lines.
- Revenue H1: 3.74M (2020), 2.95M (2021), 9.19M (2022). H1 YoY: -21.1% in 2021 and +211.1% in 2022. The 2022 jump mixes real growth with catalog expansion, because Accessories and Clothing did not exist in H1 2021 (bikes alone grew about 187%).
- United States (7.94M) and Australia (7.42M) lead; margins are within 41.5% to 42.8% in every country.
- Accessories have the highest margin (63%), Clothing 44%, Bikes 41%.

![Monthly revenue and profit (Python)](images/monthly_revenue_profit.png)

## Recommendations (to validate in later stages)

- Growth depends on adding products. Track same-product (like-for-like) growth separately before projecting future revenue.
- Reduce dependence on the Mountain-200 family: monitor supply and demand risk for these products.
- About 16% of newly acquired customers (2021 cohort) buy again within 180 days: test follow-up offers and accessory bundles with bikes (accessories carry a 63% margin) to raise this.
- Investigate bike returns first (largest financial impact), then Shorts (highest rate).

_These are hypotheses based on sample data (estimated revenue and cost, a single price per product); validate them with real transaction data before acting._

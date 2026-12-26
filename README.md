# E-commerce Funnel & Conversion Drop-off Analysis

An end-to-end analysis of customer behaviour in an online cosmetics shop (Oct 2019 – Feb 2020): 20.7 million raw events cleaned and analysed in PostgreSQL, then presented in a three-page Power BI dashboard.

**Understand** where customers drop off. **Analyze** when and what they buy. **Grow** by focusing on the right products and customers.

![Executive Overview](dashboard/dashboard_1_executive_overview.png)

## Key findings

| Area | Finding |
|---|---|
| Funnel | Only **2.49%** of viewing sessions go on to cart and purchase (strict funnel). |
| Cart abandonment | **87.17%** of sessions that added to cart did not buy. |
| Price | Conversion falls steadily as price rises: **4.23%** (under 2) to **0.55%** (100 and above). |
| Timing | Conversion is highest at **7–9 UTC (about 2.76%)** and lowest at night (**1.84%** at 23 UTC). Day of week matters less (2.33% to 2.62%). |
| Customers | **21.1%** of buyers are repeat buyers, but they bring **48.1%** of revenue. |
| Brands | Among known brands, conversion ranges from **6.79%** (smart) to **0.34%** (kosmekka). |

## Business questions

1. What is the View → Cart → Purchase funnel, and where is the biggest drop-off?
2. How does conversion change month by month, and around Black Friday?
3. Which brands convert best and worst?
4. Does price affect conversion?
5. How large is cart abandonment, and how much value is left in abandoned carts?
6. At what hour and on which weekday do people buy?
7. Do repeat customers behave differently from one-time buyers?

## Data

- **Source:** "eCommerce Events History in Cosmetics Shop" (https://www.kaggle.com/datasets/mkechinov/ecommerce-events-history-in-cosmetics-shop). Five monthly CSV files, Oct 2019 – Feb 2020. The files are about 2.3 GB, so they are **not** included in this repository. Download them and place them in a `data/` folder.
- **Grain:** one row per user action.

| Column | Meaning |
|---|---|
| `event_time` | When the event happened (UTC) |
| `event_type` | `view`, `cart`, `remove_from_cart`, `purchase` |
| `product_id`, `category_id`, `category_code`, `brand`, `price` | Product details |
| `user_id` | The customer |
| `user_session` | One visit |

## Tools

PostgreSQL and pgAdmin (storage and analysis), Python with psycopg2 (loading), Power BI (dashboard), GitHub (portfolio).

## Method

### 1. Load
The five CSV files were loaded as received into `raw_events` (20,692,840 rows) with PostgreSQL `COPY`. The raw table is never modified. Database credentials are kept in a `.env` file that is not committed.

### 2. Clean
`clean_events` is built from `raw_events` (19,579,657 rows):

| Problem | Action |
|---|---|
| Exact duplicate rows | Keep one copy |
| Missing `user_session` (4,598 rows) | Remove the rows |
| Missing `brand` (42% of rows) | Fill with `'unknown'` |
| Missing `category_code` (98% of rows) | Fill with `'unknown'`; not used for analysis |
| Price of zero or below (86,449 rows after cleaning) | Keep the rows for funnel counts, flag them with `valid_price = FALSE`, and exclude them from price and revenue analysis |

In total, 1,113,183 rows (5.4%) were removed: duplicates plus rows without a session.

### 3. Analyse
- **Unit of analysis is the session**, not the row. One checkout creates one purchase row per item, so counting rows would overstate purchases.
- **Strict funnel:** a session counts at a stage only if it also reached every earlier stage. About 31% of purchasing sessions had no logged view or cart, so the loose funnel overstates conversion.

| | Loose funnel | Strict funnel |
|---|---|---|
| View → Cart | 23.03% | 18.42% |
| Cart → Purchase | 15.79% | 13.51% |
| View → Purchase | 3.64% | 2.49% |

- **Revenue** is the sum of item prices on purchase rows with a valid price. The data has no quantity or currency column.

### 4. Visualise
A three-page Power BI dashboard (below), built from small summary tables exported from the SQL queries.

## Results

### Funnel and monthly trend

| Stage | Sessions |
|---|---|
| View | 4,280,701 |
| View + Cart | 788,430 |
| View + Cart + Purchase | 106,526 |

| Month | View → Cart | Cart → Purchase |
|---|---|---|
| 2019-10 | 23.14% | 10.93% |
| 2019-11 | 18.99% | 14.79% |
| 2019-12 | 16.34% | 15.13% |
| 2020-01 | 17.05% | 14.06% |
| 2020-02 | 16.68% | 13.41% |

### Cart abandonment and revenue

| Metric | Value |
|---|---|
| Sessions with a cart event | 983,953 |
| Abandoned sessions | 857,691 (87.17%) |
| Actual revenue | about 6.29M |
| Value left in abandoned carts | about 20.8M (upper bound, about 3.3x actual revenue) |

### Price and brand

| Price band | View → Purchase |
|---|---|
| under 2 | 4.23% |
| 2 to 5 | 3.23% |
| 5 to 10 | 2.77% |
| 10 to 25 | 2.22% |
| 25 to 100 | 1.22% |
| 100 and above | 0.55% |

Brand results use known brands with at least 5,000 viewing sessions. Large brands such as bpw.style (5.38%) and freedecor (4.95%) convert well. jessnail has the most traffic among the weak brands (121,577 viewing sessions at 1.73%).

### Timing

- **November:** conversion is normally about 2.4% to 2.7% per day, with higher days on 7–8 Nov (about 3.4%), 22 Nov (3.66%), 24 Nov (3.77%) and 29 Nov (3.47%), and a dip on 25–27 Nov (1.90%, 2.15%, 2.07%).
- **Hour of day (UTC):** two peaks, 7–12 and about 18, and the lowest conversion from 23 to 03.
- **Day of week (UTC):** Thursday is best (2.62%) and Saturday is lowest (2.33%).

### Repeat customers

| Buyer type | Buyers | Revenue | Avg. revenue per buyer |
|---|---|---|---|
| One-time | 87,215 | 3,267,427 | 37.46 |
| Two purchases | 13,993 | 1,159,524 | 82.86 |
| 3 to 5 purchases | 7,775 | 1,277,028 | 164.25 |
| 6 or more | 1,535 | 592,309 | 385.87 |

## Recommendations

- **Understand:** Start with cart recovery (reminders, simpler checkout). Even a small recovery rate is large against about 6.29M of actual revenue.
- **Analyze:** Lead promotions with lower-priced products, test campaign timing in the 7–9 UTC window, and review jessnail first because small gains affect many sessions.
- **Grow:** Build a retention programme. About one in five buyers brings nearly half of the revenue.

## Dashboard

| Page | Question |
|---|---|
| Executive Overview | Where do we lose customers, and who brings the revenue? |
| Customer Activity | When do customers buy? |
| Product & Brand | Which prices and brands convert? |

![Customer Activity](dashboard/dashboard_2_customer_activity.png)

![Product & Brand](dashboard/dashboard_3_product_brand.png)

The Power BI file is `dashboard/ecommerce_funnel_dashboard.pbix`. The colour theme is `dashboard/Ecommerce_Deep_Teal_Theme.json`.

## Limitations

- The funnel checks that each event happened in the session, not the order of events. Some purchasing sessions have no logged view or cart, probably because the person viewed or carted in an earlier session. This is an explanation, not something the data proves.
- Value in abandoned carts is an upper bound, not a realised loss. It assumes every carted item would have been bought.
- Revenue has no currency or quantity in the data. Totals differ by about 0.03% between two queries because of how price variations within a session are counted.
- "Repeat buyer" means purchases in more than one session within these five months only.
- Brand results cover known brands only (about 58% of events).
- All times are UTC. The shop's time zone is not in the data.
- Everything shown is correlation. For example, there is no promotion column, so the November pattern cannot be tied to Black Friday.

## Project structure

```
funnel-project/
├── sql/                  17 SQL files, numbered in run order
├── dashboard/            Power BI file, theme and screenshots
├── dashboard_data/       8 summary CSV files used by the dashboard
├── 01_load_data.ipynb    Loads the raw CSV files into PostgreSQL
├── .env.example          Template for database credentials
└── .gitignore
```

| SQL files | Purpose |
|---|---|
| 01–05 | Create tables, check the load, profile data quality, build and validate `clean_events` |
| 06–08 | Loose funnel, strict funnel, funnel quality checks |
| 09–10 | Monthly funnel, daily funnel for November |
| 11–14 | Brand conversion, price bands, cart abandonment, actual revenue |
| 15–17 | Hourly, weekday, and repeat customers |

## How to reproduce

1. Install PostgreSQL, Python 3.10 or later, and `pip install psycopg2-binary python-dotenv jupyter`.
2. Create a database named `ecommerce`.
3. Copy `.env.example` to `.env` and fill in your credentials.
4. Download the five CSV files into a `data/` folder.
5. Run `sql/01_create_raw_table.sql`.
6. Run `01_load_data.ipynb` from the project root.
7. Run `sql/04_create_clean_events.sql`, then the analysis files `06` to `17` one at a time.
8. Open the Power BI file in `dashboard/`.

## Next steps

- A/B test cart-recovery messages to learn what drives abandonment.
- Add product category and promotion data to explain the November pattern.
- Track returning visitors across sessions, so the funnel does not undercount people who view in one session and buy in another.
## Author

**NITU KUMARI**
Data Analyst Portfolio Project
[LinkedIn](www.linkedin.com/in/nitu-kumari-303046395) | [GitHub](https://github.com/dnitucodes)
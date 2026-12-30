# Revenue Growth Analysis

**The 2024 growth is real but half as big as it looks: 11.7% without bulk orders, not 23.4%.**

## Problem

Revenue rose 23% in 2024. Before planning around it, the board needed to know how much came from regular orders and how much from a few very large ones.

## Data & Tools

- **Data:** simulated data for an online store called Tokopaedi, 2020 to 2024. It has 22,812 order lines, 4,657 customers and 6 linked tables.
- **Tools:** PostgreSQL on Supabase (CTEs, window functions, views), Python (pandas) for charts and checks, Microsoft Excel for the dashboard
- **Preparation:** checked keys and table links, labelled orders of 200 units or more as bulk instead of deleting them, and corrected the 2024 total paid from Rp23.30B to Rp21.71B

## Key Insights

- **61 bulk orders made up 41% of 2024 revenue.** Only 32% of the added revenue came from regular orders.
- **Offline is the channel that really grew:** 77.0%, or 39.8% without bulk orders. The app is the largest channel but grew only 0.9%.
- **Food & Beverage leads regular demand** with 1,130 units. Fashion & Footwear ranks first only when bulk orders are counted.
- **34 of 181 new customers (19%) bought within 30 days** of signing up.

## Recommendation

1. Set separate targets and reports for bulk and regular orders.
2. Plan routine stock from regular orders, and handle bulk orders as pre-orders.
3. Test an app promo with a small group of customers first, and compare them with customers who did not get it.

The event log only covers visits that ended in a purchase, so it can't show where other visitors dropped out.

## Dashboard

[Download the Excel workbook](revenue_growth_dashboard.xlsx) and open it in Microsoft Excel on a computer to use the filter buttons. It has three pages of charts and a page of insights.

The images here are previews rendered from the workbook.

![Overview page](images/dashboard_1.png)

More pages: [products and channels](images/dashboard_2.png), [customers and funnel](images/dashboard_3.png)

## Files

- [`revenue_growth_dashboard.xlsx`](revenue_growth_dashboard.xlsx): the Excel dashboard, with the data and formulas behind it
- [`analysis_queries.sql`](analysis_queries.sql): data checks, 3 views and the business queries
- [`create_tables.sql`](create_tables.sql): table definitions. The raw tables are not included.
- [`eda_revenue_growth.ipynb`](eda_revenue_growth.ipynb): charts and insights in Python
- [`data/`](data): cleaned query results used by the notebook, with customer IDs replaced

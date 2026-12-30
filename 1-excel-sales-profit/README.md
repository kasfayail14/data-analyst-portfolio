# Sales and Profit Analysis

**Sales discounted above 20% lost $135.4K in four years, wiping out about a third of the profit made on all other sales.**

## Problem

In 2017 sales grew 20%, but profit grew only 14%. Management needed to know what was eating into the margin.

## Data & Tools

- **Data:** 9,993 order lines from a US retail case study, 2014 to 2017 ($2.30M sales, $286K profit)
- **Tools:** Microsoft Excel for the analysis and dashboard, Python (pandas) for exploration
- **Preparation:** removed 1 duplicate row, fixed 449 postal codes, and added discount band, normal price and cost columns

## Key Insights

- **Every discount band above 20% loses money.** Sales at 20% or less earned $421.8K. Sales above 20% lost $135.4K.
- **Four states made 66% of these losses:** Texas, Ohio, Pennsylvania and Illinois. All four are profitable at 20% or less.
- **Tables lost the most of any product group,** $17.7K in total.
- **Bigger discounts did not come with bigger orders.** Both groups average 3.86 items per line when product mix is the same.

## Recommendation

1. Cap discounts at 20%, with a manager's approval for anything higher. Start in the four states above.
2. Give no discount on Supplies, and keep Storage and Tables at 10% or less.
3. Track the share of sales discounted above 20%, now 16%.

This shows a link, not proof of cause. Test the cap in a few states before applying it everywhere.

## Dashboard → [Download the Excel workbook](sales_profit_dashboard.xlsx)

Open it in desktop Excel to use the slicers. The dashboard is in Indonesian (*diskon* = discount, *rugi* = loss).

![Excel sales dashboard](images/dashboard.png)

## Files

- [`sales_profit_dashboard.xlsx`](sales_profit_dashboard.xlsx): problem, preparation, analysis, dashboard and recommendations
- [`eda_sales.ipynb`](eda_sales.ipynb): exploration in Python, with results. The original source file it reads is not included.

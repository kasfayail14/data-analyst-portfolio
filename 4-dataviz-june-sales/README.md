# June 2022 Sales Analysis

**The June jump came from two orders, not more demand. Without them, April was the best month.**

## Problem

June sales were about twice any other month. Before crediting a campaign, marketing needed to see what was behind the jump.

## Data & Tools

- **Data:** simulated online store data, 1 January to 13 August 2022. It has 3,202 orders, 2,359 customers and Rp5.14B in sales value.
- **Tools:** Python (pandas, Matplotlib) for the analysis, Data Studio for a two-page report
- **Preparation:** fixed swapped dates, trimmed extra spaces in product names, and agreed on how to define sales value, net profit and average order value

## Key Insights

- **Two 1,000-unit orders made up 68% of June sales.** Without them, June falls from Rp1.52B to Rp486M, below April's Rp776M.
- **54% of the sales value hasn't been paid.**
- **The top phone sold 2,000 units to only 2 customers,** so always read units next to the number of customers.
- **No order shows which campaign it came from,** so the data can't credit a campaign for the jump.

## Recommendation

1. Leave orders this large out of campaign results, and confirm both with the sales team.
2. Send a payment reminder within 24 hours, starting with the largest orders.
3. Add a campaign code to every order.

## Dashboard

[Open the live Data Studio report](https://datastudio.google.com/reporting/de52abf1-e628-41ec-b194-80ec4dadb77a). No sign-in is needed, and the filters work. The report is in Indonesian.

![Sales trend page](images/dashboard_1.png)

More pages: [product detail](images/dashboard_2.png)

## Files

- [`sales_visualization.ipynb`](sales_visualization.ipynb): full analysis with results
- [`df.csv`](df.csv): the order data it reads, with order and customer IDs replaced

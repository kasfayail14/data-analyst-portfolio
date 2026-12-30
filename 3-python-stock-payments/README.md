# Stock and Payment Analysis

**82 of 820 customers owe 63% of the unpaid value, so contact them first. Beauty and Men Fashion are the categories to restock less.**

## Problem

The warehouse wanted to know which categories were slowing down. Marketing wanted to know which unpaid customers to contact first.

## Data & Tools

- **Data:** simulated online store data, July 2021 to August 2022. It has 5,884 order lines, 3,998 customers and 15 categories.
- **Tools:** Python (pandas, Matplotlib) in Google Colab
- **Preparation:** joined four tables, fixed 2,200 dates with day and month swapped, and compared units per day because 2021 has fewer days of data

## Key Insights

- **820 customers left Rp2.78B unpaid in 2022.** The top 82 hold 63% of it.
- **Two payment methods hold 61% of the unpaid value.** Only 31% of Payaxis and 21% of Easypay order lines were paid, against 86% for cash on delivery.
- **Daily units fell 25.5% in Beauty & Grooming and 23.5% in Men Fashion,** without bulk orders. "Others" looked worst at first, but fell only 4.8%.
- **The weekend campaign can't be judged yet.** Once the dates are fixed, there are no orders in October to December 2022.

## Recommendation

1. Contact the 82 largest customers one by one, and send the rest an automatic reminder.
2. Cut restocking for Beauty & Grooming and Men Fashion first.
3. Check the failed Payaxis and Easypay payments, and offer another method right away.

## Dashboard

This is the dashboard design, built with the project's data. It is not a live dashboard.

![Unpaid orders page](images/dashboard_2.png)

More pages: [products and stock](images/dashboard_1.png), [campaign](images/dashboard_3.png)

## Files

- [`stock_and_payments.ipynb`](stock_and_payments.ipynb): full analysis with results. It loads its data from a public link, so it runs in Google Colab without uploading anything.

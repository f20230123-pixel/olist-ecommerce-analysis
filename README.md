# Olist E-commerce Analysis (SQL + BigQuery + Looker Studio + LLM)

Why do customers of a Brazilian marketplace leave bad reviews, and why do so few come back? This project analyses ~100k Olist orders (2016–2018) and 300 negative written reviews.

**[Live dashboard](https://datastudio.google.com/reporting/a4897f2b-35d7-49d5-b1ca-17519f8154ed)** · **[Dashboard PDF](dashboard.pdf)** · **[One-page insights](INSIGHTS.md)**

## Key findings

1. **Late delivery goes with bad reviews.** Average rating is 4.29 for on-time orders and 1.70 for orders 8+ days late. Late orders are 6.6% of deliveries but about 32% of 1–2★ reviews.
2. **On-time orders fail for a different reason.** Among negative reviews of on-time orders, 48% are about missing or wrong items.
3. **Rio de Janeiro is the biggest delivery opportunity.** 12.1% of its orders are late, against 4.5% in São Paulo.
4. **Few customers return.** Only 3.0% ever order again, and under 1% come back the next month.

## Business questions

| Question | SQL |
|---|---|
| What % of customers order again, and how do monthly cohorts retain? | [01_retention.sql](sql/01_retention.sql) |
| How often are orders late, and how do ratings change with lateness? | [02_delivery.sql](sql/02_delivery.sql) |
| Which categories earn the most, and which are rated worst? | [03_categories.sql](sql/03_categories.sql) |
| Which states have the slowest and latest deliveries? | [04_states.sql](sql/04_states.sql) |

## Review tagging with an LLM

- **Sample:** 300 reviews with 1–2★ and a written comment, in Portuguese, picked in a fixed pseudo-random order.
- **Method:** Claude gave each review one main complaint theme out of nine. The tags were then compared with delivery status.
- **Check:** I labelled 30 random reviews myself, using English translations and without seeing the tags. We agreed on 24 of 30 (80%).
- **Output:** [olist_reviews_tagged_300.csv](olist_reviews_tagged_300.csv)

## Definitions

- **Late:** delivered after the estimated delivery date. Delivery on the estimated date counts as on time.
- **Customer:** `customer_unique_id`, because `customer_id` changes with every order.
- **Month-1 retention:** share of a first-purchase cohort that orders again in the next calendar month.

## Stack

BigQuery (SQL) · Looker Studio (dashboard) · Claude (review tagging)

## Data

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), Kaggle.

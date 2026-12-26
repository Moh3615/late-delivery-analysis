# Order Fulfillment and Late Delivery Analysis

**Status: complete**

Which orders arrive late, where in the process does the delay happen, and how do late orders relate to customer reviews?

**Tools:** MySQL 8, Python (pandas, SciPy), Tableau Public
**Data:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle). Not included here; see its license on that page.

## Key findings
1. **Transit is the main bottleneck.** Late orders spend 27.9 days in transit on average, compared with 8.0 days for on-time orders.
2. **Location matters.** Alagoas has the highest late rate (21.4%, compared with 6.8% overall). Rio de Janeiro has a lower rate (12.1%) but many more late orders: 1,495, or 23% of the total.
3. **Late orders get much lower reviews.** They average 2.27 stars, compared with 4.29 for on-time orders. The biggest drop comes after the third day late.

## Recommendations
| Action | Owner | Based on |
|---|---|---|
| Review carrier performance on routes to Rio de Janeiro and Alagoas | Operations manager | Findings 1 and 2 |
| Contact customers before an order is more than 3 days late | Customer experience lead | Finding 3 |
| Contact the sellers with the highest late rates, and share what works for sellers with low rates | Seller support lead | The seller with the highest rate (at least 50 orders) was late on 30.1% of orders |

## Dashboard
[View the interactive dashboard on Tableau Public](https://public.tableau.com/views/Late_Delivery_Dashboard/Dashboard1)

![Tableau dashboard showing late delivery rates by month, state, category and seller](docs/dashboard.png)

## How to run
1. Download the dataset and unzip the 9 CSV files into `data/`.
2. In MySQL Workbench, run `SELECT VERSION();` (must be 8.0 or newer), then run `sql/01_schema.sql`. It adds a new `olist` database and leaves your other databases alone.
3. Install the packages and load the data:
   ```bash
   pip install -r requirements.txt
   python scripts/load_data.py
   ```
4. Run `sql/02_quality_checks.sql`, `sql/03_views.sql`, then `sql/04_analysis.sql`.
5. Run `python scripts/export_for_tableau.py`, then open `notebooks/review_analysis.ipynb`.

If your MySQL user is not `root`, set `OLIST_DB_USER` first. The scripts ask for your password; never save it in a file.

## Documents
- [Business requirements and user stories](docs/requirements.md)
- [Process map](docs/process_map.md)

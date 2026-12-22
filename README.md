# Revenue-Focused Customer Upsell Analytics

Which current telecom customers should be contacted first, and which add-on should they be offered?

**[Open the live dashboard](https://syed-abdullah-hassan-zaidi0.github.io/Revenue-Focused-Customer-Upsell-Analytics/)**

![Customer Upsell Dashboard](docs/dashboard.jpg)

## Results

- Of 7,043 customers, **3,492** are active internet customers with at least one add-on still open. Each one gets a best offer, a likelihood and a priority.
- **1,318** are high priority. Their expected added revenue is about **$7,420 a month**, out of $14,087 for all scored customers.
- Customers on two-year contracts are high priority 79% of the time, against 15% on month-to-month contracts.
- After four years with the company, 68% of scored customers are high priority. In the first year it is 5%.
- The top 1,000 customers hold 48% of the total expected value, so a small sales team can start there.

## How it works

1. **Choose who can be offered something.** Customers who left (1,869), have no internet (1,413) or already have all six add-ons (269) are left out.
2. **Find the add-on prices.** The data has no price list. A linear regression on the monthly charge recovers it (R² 0.9988): $5 for security, backup, device protection and tech support, and $10 for each streaming service.
3. **Model who has each add-on.** There is one logistic regression per add-on. It uses the customer profile, contract, tenure and the other add-ons they have. Monthly and total charges are left out, because they already include the add-on price and would give away the answer.
4. **Score each customer fairly.** With 5-fold cross-validation, every customer is scored by a model that did not see them.
5. **Pick the best offer.** For each add-on a customer does not have: expected added revenue = likelihood × monthly price. The highest one is the best offer.
6. **Set the priority.** High is a likelihood of 60% or more, Medium is 40% to 60%, and Low is below 40%.

### Model quality

AUC of 0.5 is guessing and 1.0 is perfect.

| Add-on | Decision tree | Logistic regression (used) |
|---|---|---|
| Online security | 0.727 | 0.745 |
| Online backup | 0.708 | 0.719 |
| Device protection | 0.749 | 0.771 |
| Tech support | 0.755 | 0.766 |
| Streaming TV | 0.769 | 0.794 |
| Streaming movies | 0.774 | 0.795 |
| **Average** | **0.747** | **0.765** |

The likelihoods also match reality. Among predictions of 70% to 80%, the average prediction is 75% and 74% of those customers have the add-on.

## Limits

- The likelihood is how often similar customers already have the add-on. It is not a measured purchase rate, because the data has no campaign results.
- Expected added revenue is an estimate for ranking customers, not a forecast.
- The 40% and 60% limits are choices made for this project.
- The next step would be a small test campaign: contact a random half of the high-priority group and compare the results.

The first version of this project used a rule (above-median charges and tenure) as the target, so the model only learned the rule back. This version predicts a recorded fact instead: whether a customer has the add-on.

## Files

```
data/Telco_customer_churn.csv             Public Telco Customer Churn dataset
notebook_SQL/Revenue_Analysis.ipynb       Cleaning, prices, models, scoring, export
notebook_SQL/queries.sql                  9 business questions in SQL
notebook_SQL/upsell.db                    SQLite database with the results
notebook_SQL/upsell_predictions.csv       One row per customer
PowerBI/Customer Upsell Dashboard.pbix    Power BI dashboard, with the data inside
PowerBI/Customer Upsell Dashboard.pbit    The same dashboard as a template, without data
PowerBI/Upsell_POwerbi.pbix               First version of the dashboard (old rule-based method)
PowerBI/upsell_powerbi.csv                Data for the dashboard
PowerBI/addon_summary.csv                 Price, ownership and AUC for each add-on
docs/                                     Live web dashboard
```

## Run it

1. Install the libraries: `pip install pandas numpy scikit-learn matplotlib jupyter`
2. Run `notebook_SQL/Revenue_Analysis.ipynb` from its own folder. It rebuilds the CSV files and the database.
3. Open `Customer Upsell Dashboard.pbix` in Power BI Desktop. To refresh it with your own files, go to **Transform data > Edit parameters** and set `DataFolder` to the full path of your `PowerBI` folder, ending with `\`.

**Tools:** Python (pandas, scikit-learn, matplotlib), SQL (SQLite), Power BI, HTML and JavaScript

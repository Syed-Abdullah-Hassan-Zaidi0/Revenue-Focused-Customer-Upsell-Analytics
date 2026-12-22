-- Customer Upsell Analytics: SQL queries (SQLite, database: upsell.db)
-- Tables:
--   upsell_predictions  one row per customer (7,043 rows)
--   addon_summary       one row per add-on (6 rows)
-- likelihood = how often similar customers already have the add-on. It is not a measured purchase rate.


-- 1. How many customers can be offered an add-on, and why are the others left out?
SELECT status,
       COUNT(*) AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_all
FROM upsell_predictions
GROUP BY status
ORDER BY customers DESC;


-- 2. Size and value of each priority group
SELECT priority,
       COUNT(*) AS customers,
       ROUND(AVG(likelihood), 2) AS avg_likelihood,
       ROUND(SUM(expected_added_revenue), 0) AS expected_added_revenue
FROM upsell_predictions
WHERE priority <> 'Not scored'
GROUP BY priority
ORDER BY avg_likelihood DESC;


-- 3. Top 20 customers to contact first
SELECT customerid, best_offer, offer_price, likelihood, expected_added_revenue, tenure_months, contract
FROM upsell_predictions
WHERE priority = 'High'
ORDER BY expected_added_revenue DESC
LIMIT 20;


-- 4. Which add-on is the best offer most often?
SELECT best_offer,
       COUNT(*) AS customers,
       SUM(CASE WHEN priority = 'High' THEN 1 ELSE 0 END) AS high_priority,
       ROUND(SUM(expected_added_revenue), 0) AS expected_added_revenue
FROM upsell_predictions
WHERE best_offer IS NOT NULL
GROUP BY best_offer
ORDER BY expected_added_revenue DESC;


-- 5. High-priority rate by contract type
SELECT contract,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG(priority = 'High'), 1) AS high_priority_pct
FROM upsell_predictions
WHERE priority <> 'Not scored'
GROUP BY contract
ORDER BY high_priority_pct DESC;


-- 6. High-priority rate by time with the company
SELECT tenure_group,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG(priority = 'High'), 1) AS high_priority_pct
FROM upsell_predictions
WHERE priority <> 'Not scored'
GROUP BY tenure_group
ORDER BY tenure_group;


-- 7. Three best customers for each add-on (window function)
WITH ranked AS (
    SELECT best_offer, customerid, likelihood, expected_added_revenue,
           ROW_NUMBER() OVER (PARTITION BY best_offer
                              ORDER BY expected_added_revenue DESC, customerid) AS place
    FROM upsell_predictions
    WHERE best_offer IS NOT NULL
)
SELECT best_offer, place, customerid, likelihood, expected_added_revenue
FROM ranked
WHERE place <= 3
ORDER BY best_offer, place;


-- 8. How much of the value comes from the top 1,000 customers? (CTE)
WITH ranked AS (
    SELECT expected_added_revenue,
           ROW_NUMBER() OVER (ORDER BY expected_added_revenue DESC) AS place
    FROM upsell_predictions
    WHERE expected_added_revenue IS NOT NULL
)
SELECT ROUND(SUM(CASE WHEN place <= 1000 THEN expected_added_revenue ELSE 0 END), 0) AS top_1000,
       ROUND(SUM(expected_added_revenue), 0) AS all_customers,
       ROUND(100.0 * SUM(CASE WHEN place <= 1000 THEN expected_added_revenue ELSE 0 END)
                   / SUM(expected_added_revenue), 1) AS top_1000_pct
FROM ranked;


-- 9. How good is the model for each add-on? (AUC: 0.5 = guessing, 1.0 = perfect)
SELECT add_on, monthly_price, ROUND(100 * have_it_pct, 1) AS have_it_pct, do_not_have_it, model_auc
FROM addon_summary
ORDER BY model_auc DESC;

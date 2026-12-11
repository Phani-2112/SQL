-- 04_advanced_sql.sql
-- Additional portfolio queries demonstrating CTEs and window functions.

-- 1. Rank customers by total credit value within each city.
WITH customer_credits AS (
    SELECT
        c.customer_id,
        c.name,
        c.city,
        COALESCE(SUM(t.amount) FILTER (
            WHERE t.transaction_type = 'credit'
        ), 0) AS total_credit_value
    FROM customers c
    LEFT JOIN accounts a ON c.customer_id = a.customer_id
    LEFT JOIN transactions t ON a.account_id = t.account_id
    GROUP BY c.customer_id, c.name, c.city
)
SELECT
    customer_id,
    name,
    city,
    total_credit_value,
    RANK() OVER (
        PARTITION BY city
        ORDER BY total_credit_value DESC
    ) AS credit_rank_in_city
FROM customer_credits
ORDER BY city, credit_rank_in_city;

-- 2. Assign a spending segment to each customer using debit value.
WITH customer_spending AS (
    SELECT
        c.customer_id,
        c.name,
        COALESCE(SUM(t.amount) FILTER (
            WHERE t.transaction_type = 'debit'
        ), 0) AS total_debit_spend
    FROM customers c
    LEFT JOIN accounts a ON c.customer_id = a.customer_id
    LEFT JOIN transactions t ON a.account_id = t.account_id
    GROUP BY c.customer_id, c.name
)
SELECT
    customer_id,
    name,
    total_debit_spend,
    CASE
        WHEN total_debit_spend >= 500000 THEN 'High Spend'
        WHEN total_debit_spend >= 200000 THEN 'Medium Spend'
        WHEN total_debit_spend > 0 THEN 'Low Spend'
        ELSE 'No Debit Activity'
    END AS spending_segment
FROM customer_spending
ORDER BY total_debit_spend DESC;

-- 3. Number transactions chronologically within each account.
SELECT
    account_id,
    transaction_id,
    transaction_date,
    transaction_type,
    amount,
    ROW_NUMBER() OVER (
        PARTITION BY account_id
        ORDER BY transaction_date, transaction_id
    ) AS transaction_sequence
FROM transactions
ORDER BY account_id, transaction_sequence;

-- 4. Compare each month's transaction volume with the previous month.
WITH monthly_totals AS (
    SELECT
        DATE_TRUNC('month', transaction_date)::DATE AS transaction_month,
        SUM(amount) AS monthly_transaction_value
    FROM transactions
    GROUP BY DATE_TRUNC('month', transaction_date)
)
SELECT
    transaction_month,
    monthly_transaction_value,
    LAG(monthly_transaction_value) OVER (
        ORDER BY transaction_month
    ) AS previous_month_value,
    monthly_transaction_value
      - LAG(monthly_transaction_value) OVER (
          ORDER BY transaction_month
        ) AS change_from_previous_month
FROM monthly_totals
ORDER BY transaction_month;

-- 5. Use GROUPING SETS for totals by city, gender, and overall.
SELECT
    c.city,
    c.gender,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    GROUPING(c.city) AS city_is_total,
    GROUPING(c.gender) AS gender_is_total
FROM customers c
GROUP BY GROUPING SETS (
    (c.city, c.gender),
    (c.city),
    (c.gender),
    ()
)
ORDER BY city NULLS LAST, gender NULLS LAST;

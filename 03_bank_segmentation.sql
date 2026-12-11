-- 03_bank_segmentation.sql
-- Core financial and customer analysis queries.

-- 1. Total spend per customer (debit transactions).
SELECT
    c.customer_id,
    c.name,
    SUM(t.amount) AS total_spent
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
JOIN transactions t ON a.account_id = t.account_id
WHERE t.transaction_type = 'debit'
GROUP BY c.customer_id, c.name
ORDER BY total_spent DESC;

-- 2. Monthly salary credit trend over the last 12 months.
SELECT
    TO_CHAR(DATE_TRUNC('month', t.transaction_date), 'YYYY-MM') AS month,
    SUM(t.amount) AS total_salary_credited
FROM transactions t
WHERE t.transaction_type = 'credit'
  AND LOWER(t.description) LIKE '%salary credited%'
  AND t.transaction_date >= CURRENT_DATE - INTERVAL '12 months'
GROUP BY DATE_TRUNC('month', t.transaction_date)
ORDER BY DATE_TRUNC('month', t.transaction_date);

-- 3. Most active accounts by transaction count.
SELECT
    t.account_id,
    c.name,
    COUNT(*) AS transaction_count
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
GROUP BY t.account_id, c.name
ORDER BY transaction_count DESC
LIMIT 10;

-- 4. Most active accounts by transaction volume.
SELECT
    t.account_id,
    c.name,
    a.account_number,
    COUNT(*) AS transaction_count,
    SUM(t.amount) AS total_transaction_volume,
    ROUND(AVG(t.amount), 2) AS average_transaction_amount,
    COUNT(*) FILTER (WHERE t.transaction_type = 'debit') AS debit_count,
    COUNT(*) FILTER (WHERE t.transaction_type = 'credit') AS credit_count,
    SUM(t.amount) FILTER (WHERE t.transaction_type = 'debit') AS total_debit_volume,
    SUM(t.amount) FILTER (WHERE t.transaction_type = 'credit') AS total_credit_volume
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
GROUP BY t.account_id, c.name, a.account_number
ORDER BY total_transaction_volume DESC
LIMIT 10;

-- 5. Monthly transaction breakdown (count and value).
SELECT
    DATE_TRUNC('month', transaction_date)::DATE AS transaction_month,
    COUNT(*) AS total_transactions,
    COUNT(*) FILTER (WHERE transaction_type = 'debit') AS debit_count,
    COUNT(*) FILTER (WHERE transaction_type = 'credit') AS credit_count,
    SUM(amount) FILTER (WHERE transaction_type = 'debit') AS total_debit_volume,
    SUM(amount) FILTER (WHERE transaction_type = 'credit') AS total_credit_volume,
    SUM(amount) AS total_transaction_volume,
    ROUND(AVG(amount), 2) AS average_transaction_amount
FROM transactions
GROUP BY DATE_TRUNC('month', transaction_date)
ORDER BY transaction_month;

-- 6. Yearly transaction breakdown.
SELECT
    DATE_TRUNC('year', transaction_date)::DATE AS transaction_year,
    COUNT(*) AS total_transactions,
    COUNT(*) FILTER (WHERE transaction_type = 'debit') AS debit_count,
    COUNT(*) FILTER (WHERE transaction_type = 'credit') AS credit_count,
    SUM(amount) FILTER (WHERE transaction_type = 'debit') AS total_debit_volume,
    SUM(amount) FILTER (WHERE transaction_type = 'credit') AS total_credit_volume,
    SUM(amount) AS total_transaction_volume,
    ROUND(AVG(amount), 2) AS average_transaction_amount
FROM transactions
GROUP BY DATE_TRUNC('year', transaction_date)
ORDER BY transaction_year;

-- 7. Top 20 high-value customers by total credit amount.
SELECT
    c.customer_id,
    c.name,
    c.gender,
    c.city,
    COUNT(t.transaction_id) AS credit_transaction_count,
    SUM(t.amount) AS total_credits
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
WHERE t.transaction_type = 'credit'
GROUP BY c.customer_id, c.name, c.gender, c.city
ORDER BY total_credits DESC
LIMIT 20;

-- 8. Dormant accounts: no transaction in the last 12 months.
-- LEFT JOIN keeps accounts that have never had a transaction.
SELECT
    a.account_id,
    a.account_number,
    c.customer_id,
    c.name,
    c.city,
    MAX(t.transaction_date) AS last_transaction_date
FROM accounts a
JOIN customers c ON a.customer_id = c.customer_id
LEFT JOIN transactions t ON a.account_id = t.account_id
GROUP BY a.account_id, a.account_number, c.customer_id, c.name, c.city
HAVING MAX(t.transaction_date) IS NULL
    OR MAX(t.transaction_date) < CURRENT_DATE - INTERVAL '12 months'
ORDER BY last_transaction_date NULLS FIRST;

-- 9. Customers with only one account.
SELECT
    c.customer_id,
    c.name,
    COUNT(a.account_id) AS total_accounts
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.name
HAVING COUNT(a.account_id) = 1
ORDER BY c.customer_id;

-- 10. Most-used transaction services/descriptions.
SELECT
    description,
    COUNT(*) AS transaction_count,
    SUM(amount) AS total_amount
FROM transactions
GROUP BY description
ORDER BY transaction_count DESC, total_amount DESC;

-- 11. City-wise customer and transaction performance.
SELECT
    c.city,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(t.transaction_id) AS total_transactions,
    COALESCE(SUM(t.amount), 0) AS total_transaction_amount,
    ROUND(AVG(t.amount), 2) AS average_transaction_amount
FROM customers c
LEFT JOIN accounts a ON c.customer_id = a.customer_id
LEFT JOIN transactions t ON a.account_id = t.account_id
GROUP BY c.city
ORDER BY total_transactions DESC;

-- 12. Active and dormant account engagement by city.
-- Each account is counted once, avoiding transaction-level overcounting.
WITH account_activity AS (
    SELECT
        a.account_id,
        c.city,
        MAX(t.transaction_date) AS last_transaction_date
    FROM accounts a
    JOIN customers c ON a.customer_id = c.customer_id
    LEFT JOIN transactions t ON a.account_id = t.account_id
    GROUP BY a.account_id, c.city
)
SELECT
    city,
    COUNT(*) AS total_accounts,
    COUNT(*) FILTER (
        WHERE last_transaction_date >= CURRENT_DATE - INTERVAL '12 months'
    ) AS active_accounts,
    COUNT(*) FILTER (
        WHERE last_transaction_date < CURRENT_DATE - INTERVAL '12 months'
           OR last_transaction_date IS NULL
    ) AS dormant_accounts
FROM account_activity
GROUP BY city
ORDER BY total_accounts DESC;

-- Bonus: highest-spending customer in each city.
WITH customer_spending AS (
    SELECT
        c.customer_id,
        c.name,
        c.city,
        SUM(t.amount) AS total_spent
    FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id
    JOIN transactions t ON a.account_id = t.account_id
    WHERE t.transaction_type = 'debit'
    GROUP BY c.customer_id, c.name, c.city
),
ranked_customers AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY city
            ORDER BY total_spent DESC
        ) AS city_rank
    FROM customer_spending
)
SELECT city, customer_id, name, total_spent
FROM ranked_customers
WHERE city_rank = 1
ORDER BY city;

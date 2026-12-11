-- 02_data_generation.sql
-- Generates fictional Nigerian banking data for portfolio practice.
-- Run after 01_schema_setup.sql.

-- 1. Generate 200 customers.
INSERT INTO customers (name, gender, dob, signup_date, city)
SELECT
    first_names[1 + FLOOR(RANDOM() * ARRAY_LENGTH(first_names, 1))::INT]
        || ' ' ||
    last_names[1 + FLOOR(RANDOM() * ARRAY_LENGTH(last_names, 1))::INT],
    CASE WHEN RANDOM() < 0.5 THEN 'M' ELSE 'F' END,
    DATE '1970-01-01' + FLOOR(RANDOM() * 10000)::INT,
    CURRENT_DATE - FLOOR(RANDOM() * 1095)::INT,
    cities[1 + FLOOR(RANDOM() * ARRAY_LENGTH(cities, 1))::INT]
FROM GENERATE_SERIES(1, 200)
CROSS JOIN LATERAL (
    SELECT
        ARRAY[
            'Chinedu', 'Aisha', 'Tunde', 'Ngozi', 'Bola', 'Obinna',
            'Fatima', 'Yakubu', 'Emeka', 'Zainab', 'Ifeanyi', 'Uche',
            'Abubakar', 'Lilian', 'Segun', 'Halima', 'Adesuwa',
            'Kehinde', 'Mercy', 'Emmanuel'
        ] AS first_names,
        ARRAY[
            'Okonkwo', 'Balogun', 'Adegoke', 'Nwachukwu', 'Danjuma',
            'Adelaja', 'Ibrahim', 'Umeh', 'Ogunleye', 'Abiola',
            'Mohammed', 'Eze', 'Lawal', 'Obi', 'Ahmed', 'Onyeka',
            'Nwabueze', 'Ajibade', 'Suleman', 'Johnson'
        ] AS last_names,
        ARRAY[
            'Lagos', 'Abuja', 'Port Harcourt', 'Enugu', 'Kano',
            'Ibadan', 'Jos', 'Abeokuta', 'Calabar', 'Owerri',
            'Benin City', 'Kaduna'
        ] AS cities
) AS lookup_values;

-- 2. Give every customer one account and randomly give some a second.
-- Account numbers are generated sequentially to guarantee uniqueness.
INSERT INTO accounts (customer_id, account_number, account_type, open_date, balance)
SELECT
    customer_id,
    LPAD((1000000000 + ROW_NUMBER() OVER (
        ORDER BY customer_id, account_sequence
    ))::TEXT, 10, '0'),
    (ARRAY['savings', 'current', 'loan'])[
        1 + FLOOR(RANDOM() * 3)::INT
    ],
    signup_date + FLOOR(RANDOM() * 90)::INT,
    ROUND((1000 + RANDOM() * 499000)::NUMERIC, 2)
FROM customers
CROSS JOIN LATERAL (
    SELECT 1 AS account_sequence
    UNION ALL
    SELECT 2 WHERE RANDOM() < 0.75
) AS account_choices;

-- 3. Generate 1,000 transactions across the available accounts.
INSERT INTO transactions (
    account_id, transaction_type, amount, transaction_date, description
)
SELECT
    tx.account_id,
    tx.transaction_type,
    tx.amount,
    tx.transaction_date,
    CASE
        WHEN tx.transaction_type = 'credit' THEN
            (ARRAY[
                'Salary credited',
                'Bank transfer from GTBank',
                'Credit alert from Zenith',
                'Reversal of failed transaction',
                'Loan disbursement',
                'Wallet top-up',
                'Refund from vendor',
                'POS reversal',
                'Received from customer',
                'Online payment received',
                'Cash deposit'
            ])[1 + FLOOR(RANDOM() * 11)::INT]
        ELSE
            (ARRAY[
                'POS payment at Shoprite',
                'MTN Airtime recharge',
                'Fuel purchase at Mobil',
                'Electricity bill payment',
                'Loan EMI debit',
                'House rent payment',
                'Online purchase at Jumia',
                'Cash withdrawal from ATM',
                'Subscription payment',
                'Insurance premium debit',
                'Bank transfer to Fidelity Bank'
            ])[1 + FLOOR(RANDOM() * 11)::INT]
    END
FROM (
    SELECT
        a.account_id,
        CASE WHEN RANDOM() < 0.5 THEN 'debit' ELSE 'credit' END AS transaction_type,
        ROUND((500 + RANDOM() * 249500)::NUMERIC, 2) AS amount,
        CURRENT_DATE - FLOOR(RANDOM() * 730)::INT AS transaction_date
    FROM accounts a
    CROSS JOIN GENERATE_SERIES(1, 10) AS gs(n)
    ORDER BY RANDOM()
    LIMIT 1000
) AS tx;

-- 4. Basic row-count checks.
SELECT COUNT(*) AS customer_count FROM customers;
SELECT COUNT(*) AS account_count FROM accounts;
SELECT COUNT(*) AS transaction_count FROM transactions;

-- 5. Check debit/credit distribution.
SELECT transaction_type, COUNT(*) AS transaction_count
FROM transactions
GROUP BY transaction_type
ORDER BY transaction_type;

-- 6. Check transaction description distribution.
SELECT description, COUNT(*) AS transaction_count
FROM transactions
GROUP BY description
ORDER BY transaction_count DESC;

-- 01_schema_setup.sql
-- Run this script in a new PostgreSQL database.

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    gender VARCHAR(1) CHECK (gender IN ('M', 'F')),
    dob DATE,
    signup_date DATE NOT NULL,
    city TEXT
);

CREATE TABLE accounts (
    account_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(customer_id),
    account_number VARCHAR(10) UNIQUE,
    account_type VARCHAR(20) CHECK (account_type IN ('savings', 'current', 'loan')),
    open_date DATE NOT NULL,
    balance NUMERIC(12, 2) DEFAULT 0
);

CREATE TABLE transactions (
    transaction_id SERIAL PRIMARY KEY,
    account_id INT NOT NULL REFERENCES accounts(account_id),
    transaction_date DATE NOT NULL,
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    transaction_type VARCHAR(20) CHECK (transaction_type IN ('debit', 'credit')),
    description VARCHAR(80)
);

-- Relationship summary:
-- customers (1) -------- (many) accounts
-- accounts  (1) -------- (many) transactions

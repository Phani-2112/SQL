# Bank Customer Segmentation Analysis (PostgreSQL)

## Project overview
This project analyses a **simulated Nigerian banking dataset** using PostgreSQL. It explores customer spending, salary credits, account activity, transaction trends, and geographic performance.

The project is designed as a SQL portfolio project and demonstrates relational database design, data generation, joins, aggregations, filtering, date functions, CTEs, and window functions.

> **Data note:** All customer names, account details, and transactions are simulated for learning. They are not real customer or bank records.

## Business questions
1. Which customers have the highest debit transaction spend?
2. How do salary credits change month by month?
3. Which accounts are most active by transaction count and value?
4. How do transaction counts and values vary by month and year?
5. Who are the top customers by incoming credit value?
6. Which accounts have had no activity in the last 12 months?
7. Which customers hold only one account?
8. Which transaction services are used most often?
9. Which cities have the highest customer and transaction activity?
10. How does customer/account engagement vary by city?

## Dataset design
The PostgreSQL scripts create three related tables:

- `customers` — customer profile, gender, date of birth, signup date, and city.
- `accounts` — customer account, account type, opening date, balance, and simulated account number.
- `transactions` — account transactions, date, amount, debit/credit type, and description.

The data-generation script inserts 200 customers, gives each customer at least one account with some customers receiving a second account, and generates up to 1,000 transactions.

## Repository structure
```text
Bank-Customer-Segmentation-SQL/
├── README.md
├── sql_queries/
│   ├── 01_schema_setup.sql
│   ├── 02_data_generation.sql
│   ├── 03_bank_segmentation.sql
│   └── 04_advanced_sql.sql
├── reports/
│   └── analysis_case_summary.md
└── screenshots/
    └── add-query-output-screenshots-here.txt
```

## Tools and SQL concepts
- PostgreSQL and pgAdmin
- Relational tables, primary keys, foreign keys, and constraints
- SELECT, WHERE, JOIN, GROUP BY, HAVING
- Aggregate functions: SUM, COUNT, AVG
- CASE expressions and FILTER
- CTEs and subqueries
- Window functions: ROW_NUMBER, RANK, DENSE_RANK
- Date functions: DATE_TRUNC, TO_CHAR, INTERVAL
- Data generation using PostgreSQL functions

## How to run the project
1. Open pgAdmin and connect to your PostgreSQL server.
2. Create a database, for example `bank_segmentation`.
3. Open Query Tool for that database.
4. Run `sql_queries/01_schema_setup.sql`.
5. Run `sql_queries/02_data_generation.sql`.
6. Run `sql_queries/03_bank_segmentation.sql`.
7. Run `sql_queries/04_advanced_sql.sql`.
8. Save screenshots of selected query outputs in the `screenshots/` folder.

Run the schema and data-generation scripts once on a fresh database. If you want to regenerate the data, clear the existing tables in dependency order or create a fresh database before rerunning.

## Analysis included
- Total spend per customer
- Monthly salary credit trends
- Most active accounts by transaction count and transaction volume
- Monthly and yearly transaction breakdowns
- Top 20 customers by credit value
- Dormant account identification
- Customers with a single account
- Most-used transaction descriptions
- City-wise customer and transaction performance
- Active and dormant account engagement by city
- Highest-spending customer in each city
- Regional/customer ranking using window functions

## Interpretation notes
- Debit transactions are treated as customer spending for this exercise.
- Credit transactions are treated as incoming funds.
- An account is classified as dormant when it has no transaction in the most recent 12 months. This is a project rule, not a statement of any bank's official dormant-account policy.
- The generated records are random. Exact totals and rankings can change when the data-generation script is run again.
- The scripts demonstrate analysis queries; they do not connect to a real bank or make financial recommendations.

## Author
**Tondapu L V Siva Naga Phani Kumar**

Add your own GitHub and LinkedIn profile URLs here when publishing the repository.

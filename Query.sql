USE BankManagementDB;

-- =========================================================
-- BASIC LEVEL - 15 QUERIES
-- =========================================================

-- 1. Show all customers.
SELECT * FROM customers;

-- 2. Show the first name and last name of all customers.
SELECT first_name, last_name
FROM customers;

-- 3. Show all bank branches.
SELECT * FROM branches;

-- 4. Show all accounts.
SELECT * FROM accounts;

-- 5. Show customers who are male.
SELECT *
FROM customers
WHERE gender = 'Male';

-- 6. Show customers who live in Chennai.
SELECT *
FROM customers
WHERE city = 'Chennai';

-- 7. Show all savings accounts.
SELECT *
FROM accounts
WHERE account_type = 'Savings';

-- 8. Show accounts with a balance greater than 100000.
SELECT *
FROM accounts
WHERE balance > 100000;

-- 9. Show the highest transaction amount.
SELECT MAX(amount) AS highest_transaction
FROM transactions;

-- 10. Show the lowest transaction amount.
SELECT MIN(amount) AS lowest_transaction
FROM transactions;

-- 11. Count the total number of customers.
SELECT COUNT(*) AS total_customers
FROM customers;

-- 12. Find the average transaction amount.
SELECT AVG(amount) AS average_transaction
FROM transactions;

-- 13. Show transactions in descending order of amount.
SELECT *
FROM transactions
ORDER BY amount DESC;

-- 14. Show customers whose first name starts with 'A'.
SELECT *
FROM customers
WHERE first_name LIKE 'A%';

-- 15. Show the full name of every customer.
SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM customers;


-- =========================================================
-- INTERMEDIATE LEVEL - 15 QUERIES
-- =========================================================

-- 16. Show customer names and their account numbers.
SELECT
    c.first_name,
    c.last_name,
    a.account_number
FROM customers AS c
INNER JOIN accounts AS a
    ON c.customer_id = a.customer_id;

-- 17. Show customer names and their account balances.
SELECT
    c.first_name,
    c.last_name,
    a.account_number,
    a.balance
FROM customers AS c
INNER JOIN accounts AS a
    ON c.customer_id = a.customer_id;

-- 18. Show customers who have loans.
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    l.loan_type,
    l.loan_amount
FROM customers AS c
INNER JOIN loans AS l
    ON c.customer_id = l.customer_id;

-- 19. Show all customers with their branch names.
SELECT
    c.first_name,
    c.last_name,
    b.branch_name
FROM customers AS c
INNER JOIN accounts AS a
    ON c.customer_id = a.customer_id
INNER JOIN branches AS b
    ON a.branch_id = b.branch_id;

-- 20. Find the total balance of all accounts.
SELECT SUM(balance) AS total_balance
FROM accounts;

-- 21. Find the total transaction amount for each transaction type.
SELECT
    transaction_type,
    SUM(amount) AS total_amount
FROM transactions
GROUP BY transaction_type;

-- 22. Count the number of customers in each city.
SELECT
    city,
    COUNT(*) AS customer_count
FROM customers
GROUP BY city;

-- 23. Find the average account balance for each account type.
SELECT
    account_type,
    AVG(balance) AS average_balance
FROM accounts
GROUP BY account_type;

-- 24. Show account types having an average balance greater than 100000.
SELECT
    account_type,
    AVG(balance) AS average_balance
FROM accounts
GROUP BY account_type
HAVING AVG(balance) > 100000;

-- 25. Show transactions with an amount greater than the average transaction amount.
SELECT *
FROM transactions
WHERE amount > (
    SELECT AVG(amount)
    FROM transactions
);

-- 26. Show customers whose names contain the word 'arun' (case-insensitive in common MySQL collations).
SELECT *
FROM customers
WHERE LOWER(first_name) LIKE '%arun%';

-- 27. Show active loans with loan amount greater than 1000000.
SELECT *
FROM loans
WHERE status = 'Active'
  AND loan_amount > 1000000;

-- 28. Find the total loan amount for each loan type.
SELECT
    loan_type,
    SUM(loan_amount) AS total_loan_amount
FROM loans
GROUP BY loan_type;

-- 29. Show the top 10 accounts with the highest balance.
SELECT *
FROM accounts
ORDER BY balance DESC
LIMIT 10;

-- 30. Show customers who have more than one account.
SELECT
    customer_id,
    COUNT(*) AS account_count
FROM accounts
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- =========================================================
-- ADVANCED LEVEL - 5 QUERIES
-- =========================================================

-- 31. Find the customer with the highest total account balance.
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    SUM(a.balance) AS total_balance
FROM customers AS c
INNER JOIN accounts AS a
    ON c.customer_id = a.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY total_balance DESC
LIMIT 1;

-- 32. Find the branch with the highest total account balance.
SELECT
    b.branch_id,
    b.branch_name,
    SUM(a.balance) AS total_balance
FROM branches AS b
INNER JOIN accounts AS a
    ON b.branch_id = a.branch_id
GROUP BY
    b.branch_id,
    b.branch_name
ORDER BY total_balance DESC
LIMIT 1;

-- 33. Find customers whose total loan amount is greater than the average total loan amount per customer.
WITH customer_loans AS (
    SELECT
        customer_id,
        SUM(loan_amount) AS total_loan
    FROM loans
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    cl.total_loan
FROM customer_loans AS cl
INNER JOIN customers AS c
    ON c.customer_id = cl.customer_id
WHERE cl.total_loan > (
    SELECT AVG(total_loan)
    FROM customer_loans
)
ORDER BY cl.total_loan DESC;

-- 34. Find the highest transaction amount for each transaction type.
WITH ranked_transactions AS (
    SELECT
        transaction_type,
        amount,
        transaction_id,
        ROW_NUMBER() OVER (
            PARTITION BY transaction_type
            ORDER BY amount DESC
        ) AS rn
    FROM transactions
)
SELECT
    transaction_type,
    transaction_id,
    amount
FROM ranked_transactions
WHERE rn = 1
ORDER BY transaction_type;

-- 35. Rank customers based on their total account balance.
WITH customer_balances AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        COALESCE(SUM(a.balance), 0) AS total_balance
    FROM customers AS c
    LEFT JOIN accounts AS a
        ON c.customer_id = a.customer_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
)
SELECT
    customer_id,
    first_name,
    last_name,
    total_balance,
    DENSE_RANK() OVER (
        ORDER BY total_balance DESC
    ) AS balance_rank
FROM customer_balances
ORDER BY balance_rank, customer_id;
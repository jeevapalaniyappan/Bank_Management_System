CREATE DATABASE BankManagementDB;
USE BankManagementDB;

-- Allow the recursive CTEs below to generate 1,500+ records.
SET SESSION cte_max_recursion_depth = 10000;



CREATE TABLE branches (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    ifsc_code VARCHAR(20) UNIQUE NOT NULL
);

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male','Female','Other'),
    phone VARCHAR(15) UNIQUE,
    email VARCHAR(100) UNIQUE,
    address VARCHAR(255),
    city VARCHAR(50),
    state VARCHAR(50),
    created_at DATE NOT NULL
);

CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    job_title VARCHAR(50),
    salary DECIMAL(12,2),
    hire_date DATE,
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

CREATE TABLE accounts (
    account_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    account_number VARCHAR(20) UNIQUE NOT NULL,
    account_type ENUM('Savings','Current','Salary') NOT NULL,
    balance DECIMAL(15,2) DEFAULT 0.00,
    opened_date DATE NOT NULL,
    status ENUM('Active','Inactive','Closed') DEFAULT 'Active',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

CREATE TABLE transactions (
    transaction_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    account_id BIGINT NOT NULL,
    transaction_type ENUM('Deposit','Withdrawal','Transfer') NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    transaction_date DATETIME NOT NULL,
    description VARCHAR(255),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    loan_type ENUM('Home','Personal','Car','Education','Business') NOT NULL,
    loan_amount DECIMAL(15,2) NOT NULL,
    interest_rate DECIMAL(5,2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    status ENUM('Active','Completed','Defaulted') DEFAULT 'Active',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

CREATE TABLE loan_payments (
    payment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    payment_amount DECIMAL(15,2) NOT NULL,
    payment_date DATE NOT NULL,
    payment_method ENUM('Cash','Online','Cheque','Auto Debit') NOT NULL,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);

-- =========================================================
-- INSERT BRANCHES
-- =========================================================

INSERT INTO branches
(branch_name, city, state, ifsc_code)
VALUES
('Anna Nagar Branch','Chennai','Tamil Nadu','BMS00000001'),
('T Nagar Branch','Chennai','Tamil Nadu','BMS00000002'),
('Adyar Branch','Chennai','Tamil Nadu','BMS00000003'),
('Velachery Branch','Chennai','Tamil Nadu','BMS00000004'),
('Tambaram Branch','Chennai','Tamil Nadu','BMS00000005'),
('Coimbatore Main','Coimbatore','Tamil Nadu','BMS00000006'),
('Madurai Main','Madurai','Tamil Nadu','BMS00000007'),
('Trichy Main','Trichy','Tamil Nadu','BMS00000008'),
('Salem Main','Salem','Tamil Nadu','BMS00000009'),
('Erode Main','Erode','Tamil Nadu','BMS00000010'),
('Bangalore Main','Bangalore','Karnataka','BMS00000011'),
('Mysore Main','Mysore','Karnataka','BMS00000012'),
('Hyderabad Main','Hyderabad','Telangana','BMS00000013'),
('Kochi Main','Kochi','Kerala','BMS00000014'),
('Mumbai Main','Mumbai','Maharashtra','BMS00000015'),
('Pune Main','Pune','Maharashtra','BMS00000016'),
('Delhi Main','Delhi','Delhi','BMS00000017'),
('Kolkata Main','Kolkata','West Bengal','BMS00000018'),
('Ahmedabad Main','Ahmedabad','Gujarat','BMS00000019'),
('Jaipur Main','Jaipur','Rajasthan','BMS00000020');

-- =========================================================
-- INSERT CUSTOMERS (1,000)
-- =========================================================

INSERT INTO customers
(
    first_name, last_name, date_of_birth, gender, phone, email,
    address, city, state, created_at
)
WITH RECURSIVE numbers AS
(
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 1000
)
SELECT
    CASE MOD(n,20)
        WHEN 0 THEN 'Arun'
        WHEN 1 THEN 'Rahul'
        WHEN 2 THEN 'Priya'
        WHEN 3 THEN 'Karthik'
        WHEN 4 THEN 'Ananya'
        WHEN 5 THEN 'Vijay'
        WHEN 6 THEN 'Sneha'
        WHEN 7 THEN 'Ravi'
        WHEN 8 THEN 'Divya'
        WHEN 9 THEN 'Suresh'
        WHEN 10 THEN 'Meena'
        WHEN 11 THEN 'Ajay'
        WHEN 12 THEN 'Kavya'
        WHEN 13 THEN 'Naveen'
        WHEN 14 THEN 'Pooja'
        WHEN 15 THEN 'Vignesh'
        WHEN 16 THEN 'Deepa'
        WHEN 17 THEN 'Manoj'
        WHEN 18 THEN 'Swathi'
        ELSE 'Prakash'
    END,
    CONCAT('Customer', n),
    DATE_ADD('1970-01-01', INTERVAL MOD(n * 137, 15000) DAY),
    CASE MOD(n,3)
        WHEN 0 THEN 'Male'
        WHEN 1 THEN 'Female'
        ELSE 'Other'
    END,
    CONCAT('9', LPAD(n,9,'0')),
    CONCAT('customer',n,'@example.com'),
    CONCAT('No. ',n,' Main Street'),
    CASE MOD(n,10)
        WHEN 0 THEN 'Chennai'
        WHEN 1 THEN 'Coimbatore'
        WHEN 2 THEN 'Madurai'
        WHEN 3 THEN 'Trichy'
        WHEN 4 THEN 'Salem'
        WHEN 5 THEN 'Bangalore'
        WHEN 6 THEN 'Hyderabad'
        WHEN 7 THEN 'Kochi'
        WHEN 8 THEN 'Mumbai'
        ELSE 'Delhi'
    END,
    CASE MOD(n,10)
        WHEN 0 THEN 'Tamil Nadu'
        WHEN 1 THEN 'Tamil Nadu'
        WHEN 2 THEN 'Tamil Nadu'
        WHEN 3 THEN 'Tamil Nadu'
        WHEN 4 THEN 'Tamil Nadu'
        WHEN 5 THEN 'Karnataka'
        WHEN 6 THEN 'Telangana'
        WHEN 7 THEN 'Kerala'
        WHEN 8 THEN 'Maharashtra'
        ELSE 'Delhi'
    END,
    DATE_ADD('2020-01-01', INTERVAL MOD(n * 17, 2400) DAY)
FROM numbers;

-- =========================================================
-- INSERT EMPLOYEES (100)
-- =========================================================

INSERT INTO employees
(
    branch_id, first_name, last_name, job_title, salary, hire_date
)
WITH RECURSIVE numbers AS
(
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 100
)
SELECT
    MOD(n - 1,20) + 1,
    CASE MOD(n,10)
        WHEN 0 THEN 'Raj'
        WHEN 1 THEN 'Anil'
        WHEN 2 THEN 'Sanjay'
        WHEN 3 THEN 'Neha'
        WHEN 4 THEN 'Asha'
        WHEN 5 THEN 'Ramesh'
        WHEN 6 THEN 'Divya'
        WHEN 7 THEN 'Vivek'
        WHEN 8 THEN 'Pavithra'
        ELSE 'Mohan'
    END,
    CONCAT('Employee',n),
    CASE MOD(n,5)
        WHEN 0 THEN 'Manager'
        WHEN 1 THEN 'Accountant'
        WHEN 2 THEN 'Cashier'
        WHEN 3 THEN 'Loan Officer'
        ELSE 'Clerk'
    END,
    25000 + MOD(n * 1375, 75000),
    DATE_ADD('2018-01-01', INTERVAL MOD(n * 29, 3000) DAY)
FROM numbers;

-- =========================================================
-- INSERT ACCOUNTS (1,500)
-- Duplicate account INSERT from the original files removed.
-- =========================================================

INSERT INTO accounts
(
    customer_id, branch_id, account_number, account_type,
    balance, opened_date, status
)
WITH RECURSIVE numbers AS
(
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 1500
)
SELECT
    MOD(n - 1,1000) + 1,
    MOD(n - 1,20) + 1,
    CONCAT('ACC',LPAD(n,12,'0')),
    CASE MOD(n,3)
        WHEN 0 THEN 'Savings'
        WHEN 1 THEN 'Current'
        ELSE 'Salary'
    END,
    5000 + MOD(n * 9871,500000),
    DATE_ADD('2021-01-01', INTERVAL MOD(n * 31,2000) DAY),
    CASE
        WHEN MOD(n,50) = 0 THEN 'Closed'
        WHEN MOD(n,20) = 0 THEN 'Inactive'
        ELSE 'Active'
    END
FROM numbers;

-- =========================================================
-- INSERT TRANSACTIONS (5,000)
-- =========================================================

INSERT INTO transactions
(
    account_id, transaction_type, amount,
    transaction_date, description
)
WITH RECURSIVE numbers AS
(
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 5000
)
SELECT
    MOD(n - 1,1500) + 1,
    CASE MOD(n,3)
        WHEN 0 THEN 'Deposit'
        WHEN 1 THEN 'Withdrawal'
        ELSE 'Transfer'
    END,
    100 + MOD(n * 7919,100000),
    DATE_ADD(
        '2024-01-01',
        INTERVAL MOD(n * 7,900) DAY
    ) + INTERVAL MOD(n,24) HOUR,
    CASE MOD(n,3)
        WHEN 0 THEN 'Cash deposit'
        WHEN 1 THEN 'ATM withdrawal'
        ELSE 'Online transfer'
    END
FROM numbers;

-- =========================================================
-- INSERT LOANS (500)
-- =========================================================

INSERT INTO loans
(
    customer_id, branch_id, loan_type, loan_amount,
    interest_rate, start_date, end_date, status
)
WITH RECURSIVE numbers AS
(
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 500
)
SELECT
    MOD(n - 1,1000) + 1,
    MOD(n - 1,20) + 1,
    CASE MOD(n,5)
        WHEN 0 THEN 'Home'
        WHEN 1 THEN 'Personal'
        WHEN 2 THEN 'Car'
        WHEN 3 THEN 'Education'
        ELSE 'Business'
    END,
    50000 + MOD(n * 12731,5000000),
    6.50 + MOD(n,75) / 10,
    DATE_ADD('2022-01-01', INTERVAL MOD(n * 19,1500) DAY),
    DATE_ADD('2027-01-01', INTERVAL MOD(n * 23,1500) DAY),
    CASE
        WHEN MOD(n,25) = 0 THEN 'Defaulted'
        WHEN MOD(n,10) = 0 THEN 'Completed'
        ELSE 'Active'
    END
FROM numbers;

-- =========================================================
-- INSERT LOAN PAYMENTS (2,000)
-- =========================================================

INSERT INTO loan_payments
(
    loan_id, payment_amount, payment_date, payment_method
)
WITH RECURSIVE numbers AS
(
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 2000
)
SELECT
    MOD(n - 1,500) + 1,
    1000 + MOD(n * 5431,75000),
    DATE_ADD('2023-01-01', INTERVAL MOD(n * 13,1100) DAY),
    CASE MOD(n,4)
        WHEN 0 THEN 'Cash'
        WHEN 1 THEN 'Online'
        WHEN 2 THEN 'Cheque'
        ELSE 'Auto Debit'
    END
FROM numbers;

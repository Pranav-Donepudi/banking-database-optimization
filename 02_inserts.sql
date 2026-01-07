-- ====================================================
-- Retail Banking Transaction Analysis System
-- Sample Data Insertion Script
-- ====================================================
-- This script inserts realistic sample data into all tables
-- Data is sufficient to demonstrate joins, grouping, and indexing
-- 
-- Execute: psql -U postgres -d banking_db -f 02_inserts.sql
-- Or in psql: \i 02_inserts.sql
-- ====================================================

-- ====================================================
-- INSERT: branch
-- ====================================================
-- Inserting 8 branches across different cities

INSERT INTO branch (branch_id, branch_name, branch_city, branch_state, established_date) VALUES
(NEXTVAL('seq_branch_id'), 'Downtown Main Branch', 'New York', 'NY', '2010-01-15'),
(NEXTVAL('seq_branch_id'), 'Central Plaza Branch', 'Los Angeles', 'CA', '2012-03-20'),
(NEXTVAL('seq_branch_id'), 'Financial District Branch', 'Chicago', 'IL', '2015-06-10'),
(NEXTVAL('seq_branch_id'), 'Riverside Branch', 'Houston', 'TX', '2018-09-05'),
(NEXTVAL('seq_branch_id'), 'Metro Branch', 'Phoenix', 'AZ', '2019-11-12'),
(NEXTVAL('seq_branch_id'), 'Northside Branch', 'Philadelphia', 'PA', '2020-02-28'),
(NEXTVAL('seq_branch_id'), 'South Park Branch', 'San Antonio', 'TX', '2021-04-15'),
(NEXTVAL('seq_branch_id'), 'West End Branch', 'San Diego', 'CA', '2022-07-01');

-- ====================================================
-- INSERT: customer
-- ====================================================
-- Inserting 80 customers with realistic data

INSERT INTO customer (customer_id, first_name, last_name, email, phone, date_of_birth, registration_date) VALUES
(NEXTVAL('seq_customer_id'), 'John', 'Smith', 'john.smith@email.com', '555-0101', '1985-03-15', '2020-01-10'),
(NEXTVAL('seq_customer_id'), 'Emily', 'Johnson', 'emily.j@email.com', '555-0102', '1990-07-22', '2020-02-05'),
(NEXTVAL('seq_customer_id'), 'Michael', 'Williams', 'michael.w@email.com', '555-0103', '1988-11-30', '2020-02-18'),
(NEXTVAL('seq_customer_id'), 'Sarah', 'Brown', 'sarah.brown@email.com', '555-0104', '1992-05-08', '2020-03-12'),
(NEXTVAL('seq_customer_id'), 'David', 'Jones', 'david.jones@email.com', '555-0105', '1987-09-14', '2020-03-25'),
(NEXTVAL('seq_customer_id'), 'Jessica', 'Garcia', 'jessica.g@email.com', '555-0106', '1993-12-20', '2020-04-08'),
(NEXTVAL('seq_customer_id'), 'Christopher', 'Miller', 'chris.miller@email.com', '555-0107', '1986-02-28', '2020-04-22'),
(NEXTVAL('seq_customer_id'), 'Amanda', 'Davis', 'amanda.d@email.com', '555-0108', '1991-08-05', '2020-05-10'),
(NEXTVAL('seq_customer_id'), 'James', 'Rodriguez', 'james.r@email.com', '555-0109', '1989-04-12', '2020-05-24'),
(NEXTVAL('seq_customer_id'), 'Ashley', 'Martinez', 'ashley.m@email.com', '555-0110', '1994-10-18', '2020-06-07'),
(NEXTVAL('seq_customer_id'), 'Robert', 'Hernandez', 'robert.h@email.com', '555-0111', '1984-06-25', '2020-06-20'),
(NEXTVAL('seq_customer_id'), 'Michelle', 'Lopez', 'michelle.l@email.com', '555-0112', '1995-01-31', '2020-07-03'),
(NEXTVAL('seq_customer_id'), 'William', 'Wilson', 'william.w@email.com', '555-0113', '1983-09-08', '2020-07-17'),
(NEXTVAL('seq_customer_id'), 'Stephanie', 'Anderson', 'stephanie.a@email.com', '555-0114', '1996-03-15', '2020-08-01'),
(NEXTVAL('seq_customer_id'), 'Richard', 'Thomas', 'richard.t@email.com', '555-0115', '1982-11-22', '2020-08-14'),
(NEXTVAL('seq_customer_id'), 'Melissa', 'Taylor', 'melissa.t@email.com', '555-0116', '1997-07-29', '2020-08-28'),
(NEXTVAL('seq_customer_id'), 'Joseph', 'Moore', 'joseph.m@email.com', '555-0117', '1981-05-06', '2020-09-11'),
(NEXTVAL('seq_customer_id'), 'Nicole', 'Jackson', 'nicole.j@email.com', '555-0118', '1998-12-13', '2020-09-25'),
(NEXTVAL('seq_customer_id'), 'Thomas', 'Martin', 'thomas.m@email.com', '555-0119', '1980-08-20', '2020-10-09'),
(NEXTVAL('seq_customer_id'), 'Lauren', 'Lee', 'lauren.l@email.com', '555-0120', '1999-04-27', '2020-10-23'),
(NEXTVAL('seq_customer_id'), 'Daniel', 'Thompson', 'daniel.t@email.com', '555-0121', '1979-02-03', '2020-11-06'),
(NEXTVAL('seq_customer_id'), 'Kimberly', 'White', 'kimberly.w@email.com', '555-0122', '2000-10-10', '2020-11-20'),
(NEXTVAL('seq_customer_id'), 'Matthew', 'Harris', 'matthew.h@email.com', '555-0123', '1978-06-17', '2020-12-04'),
(NEXTVAL('seq_customer_id'), 'Rachel', 'Clark', 'rachel.c@email.com', '555-0124', '2001-01-24', '2020-12-18'),
(NEXTVAL('seq_customer_id'), 'Anthony', 'Lewis', 'anthony.l@email.com', '555-0125', '1977-09-01', '2021-01-01'),
(NEXTVAL('seq_customer_id'), 'Samantha', 'Robinson', 'samantha.r@email.com', '555-0126', '2002-05-08', '2021-01-15'),
(NEXTVAL('seq_customer_id'), 'Mark', 'Walker', 'mark.w@email.com', '555-0127', '1976-12-15', '2021-01-29'),
(NEXTVAL('seq_customer_id'), 'Lisa', 'Young', 'lisa.y@email.com', '555-0128', '2003-08-22', '2021-02-12'),
(NEXTVAL('seq_customer_id'), 'Donald', 'King', 'donald.k@email.com', '555-0129', '1975-04-29', '2021-02-26'),
(NEXTVAL('seq_customer_id'), 'Angela', 'Wright', 'angela.w@email.com', '555-0130', '2004-11-05', '2021-03-12'),
(NEXTVAL('seq_customer_id'), 'Steven', 'Lopez', 'steven.l@email.com', '555-0131', '1974-07-12', '2021-03-26'),
(NEXTVAL('seq_customer_id'), 'Maria', 'Hill', 'maria.h@email.com', '555-0132', '2005-02-19', '2021-04-09'),
(NEXTVAL('seq_customer_id'), 'Paul', 'Scott', 'paul.s@email.com', '555-0133', '1973-10-26', '2021-04-23'),
(NEXTVAL('seq_customer_id'), 'Patricia', 'Green', 'patricia.g@email.com', '555-0134', '2006-06-03', '2021-05-07'),
(NEXTVAL('seq_customer_id'), 'Andrew', 'Adams', 'andrew.a@email.com', '555-0135', '1972-01-10', '2021-05-21'),
(NEXTVAL('seq_customer_id'), 'Nancy', 'Baker', 'nancy.b@email.com', '555-0136', '2007-09-17', '2021-06-04'),
(NEXTVAL('seq_customer_id'), 'Joshua', 'Gonzalez', 'joshua.g@email.com', '555-0137', '1971-05-24', '2021-06-18'),
(NEXTVAL('seq_customer_id'), 'Betty', 'Nelson', 'betty.n@email.com', '555-0138', '2008-12-31', '2021-07-02'),
(NEXTVAL('seq_customer_id'), 'Kenneth', 'Carter', 'kenneth.c@email.com', '555-0139', '1970-08-07', '2021-07-16'),
(NEXTVAL('seq_customer_id'), 'Helen', 'Mitchell', 'helen.m@email.com', '555-0140', '2009-04-14', '2021-07-30'),
(NEXTVAL('seq_customer_id'), 'Kevin', 'Perez', 'kevin.p@email.com', '555-0141', '1969-11-21', '2021-08-13'),
(NEXTVAL('seq_customer_id'), 'Sandra', 'Roberts', 'sandra.r@email.com', '555-0142', '2010-07-28', '2021-08-27'),
(NEXTVAL('seq_customer_id'), 'Brian', 'Turner', 'brian.t@email.com', '555-0143', '1968-03-06', '2021-09-10'),
(NEXTVAL('seq_customer_id'), 'Donna', 'Phillips', 'donna.p@email.com', '555-0144', '2011-10-13', '2021-09-24'),
(NEXTVAL('seq_customer_id'), 'George', 'Campbell', 'george.c@email.com', '555-0145', '1967-05-20', '2021-10-08'),
(NEXTVAL('seq_customer_id'), 'Carol', 'Parker', 'carol.p@email.com', '555-0146', '2012-12-27', '2021-10-22'),
(NEXTVAL('seq_customer_id'), 'Edward', 'Evans', 'edward.e@email.com', '555-0147', '1966-08-03', '2021-11-05'),
(NEXTVAL('seq_customer_id'), 'Ruth', 'Edwards', 'ruth.e@email.com', '555-0148', '2013-04-10', '2021-11-19'),
(NEXTVAL('seq_customer_id'), 'Ronald', 'Collins', 'ronald.c@email.com', '555-0149', '1965-11-17', '2021-12-03'),
(NEXTVAL('seq_customer_id'), 'Sharon', 'Stewart', 'sharon.s@email.com', '555-0150', '2014-06-24', '2021-12-17'),
(NEXTVAL('seq_customer_id'), 'Timothy', 'Sanchez', 'timothy.s@email.com', '555-0151', '1964-02-01', '2022-01-01'),
(NEXTVAL('seq_customer_id'), 'Michelle', 'Morris', 'michelle.m@email.com', '555-0152', '2015-09-08', '2022-01-15'),
(NEXTVAL('seq_customer_id'), 'Jason', 'Rogers', 'jason.r@email.com', '555-0153', '1963-05-15', '2022-01-29'),
(NEXTVAL('seq_customer_id'), 'Laura', 'Reed', 'laura.r@email.com', '555-0154', '2016-12-22', '2022-02-12'),
(NEXTVAL('seq_customer_id'), 'Jeffrey', 'Cook', 'jeffrey.c@email.com', '555-0155', '1962-08-29', '2022-02-26'),
(NEXTVAL('seq_customer_id'), 'Deborah', 'Morgan', 'deborah.m@email.com', '555-0156', '2017-04-05', '2022-03-12'),
(NEXTVAL('seq_customer_id'), 'Ryan', 'Bell', 'ryan.b@email.com', '555-0157', '1961-11-12', '2022-03-26'),
(NEXTVAL('seq_customer_id'), 'Cynthia', 'Murphy', 'cynthia.m@email.com', '555-0158', '2018-07-19', '2022-04-09'),
(NEXTVAL('seq_customer_id'), 'Jacob', 'Bailey', 'jacob.b@email.com', '555-0159', '1960-02-26', '2022-04-23'),
(NEXTVAL('seq_customer_id'), 'Amy', 'Rivera', 'amy.r@email.com', '555-0160', '2019-10-03', '2022-05-07'),
(NEXTVAL('seq_customer_id'), 'Gary', 'Cooper', 'gary.c@email.com', '555-0161', '1959-05-10', '2022-05-21'),
(NEXTVAL('seq_customer_id'), 'Kathleen', 'Richardson', 'kathleen.r@email.com', '555-0162', '2020-12-17', '2022-06-04'),
(NEXTVAL('seq_customer_id'), 'Nicholas', 'Cox', 'nicholas.c@email.com', '555-0163', '1958-08-24', '2022-06-18'),
(NEXTVAL('seq_customer_id'), 'Shirley', 'Howard', 'shirley.h@email.com', '555-0164', '2021-03-31', '2022-07-02'),
(NEXTVAL('seq_customer_id'), 'Eric', 'Ward', 'eric.w@email.com', '555-0165', '1957-11-07', '2022-07-16'),
(NEXTVAL('seq_customer_id'), 'Emma', 'Torres', 'emma.t@email.com', '555-0166', '2022-06-14', '2022-07-30'),
(NEXTVAL('seq_customer_id'), 'Stephen', 'Peterson', 'stephen.p@email.com', '555-0167', '1956-02-21', '2022-08-13'),
(NEXTVAL('seq_customer_id'), 'Anna', 'Gray', 'anna.g@email.com', '555-0168', '2023-09-28', '2022-08-27'),
(NEXTVAL('seq_customer_id'), 'Jonathan', 'Ramirez', 'jonathan.r@email.com', '555-0169', '1955-06-05', '2022-09-10'),
(NEXTVAL('seq_customer_id'), 'Frances', 'James', 'frances.j@email.com', '555-0170', '2024-12-12', '2022-09-24'),
(NEXTVAL('seq_customer_id'), 'Larry', 'Watson', 'larry.w@email.com', '555-0171', '1954-08-19', '2022-10-08'),
(NEXTVAL('seq_customer_id'), 'Joyce', 'Brooks', 'joyce.b@email.com', '555-0172', '2025-04-26', '2022-10-22'),
(NEXTVAL('seq_customer_id'), 'Justin', 'Kelly', 'justin.k@email.com', '555-0173', '1953-11-02', '2022-11-05'),
(NEXTVAL('seq_customer_id'), 'Virginia', 'Sanders', 'virginia.s@email.com', '555-0174', '2026-07-09', '2022-11-19'),
(NEXTVAL('seq_customer_id'), 'Scott', 'Price', 'scott.p@email.com', '555-0175', '1952-02-16', '2022-12-03'),
(NEXTVAL('seq_customer_id'), 'Marie', 'Bennett', 'marie.b@email.com', '555-0176', '2027-09-23', '2022-12-17'),
(NEXTVAL('seq_customer_id'), 'Benjamin', 'Wood', 'benjamin.w@email.com', '555-0177', '1951-05-30', '2023-01-01'),
(NEXTVAL('seq_customer_id'), 'Janet', 'Barnes', 'janet.b@email.com', '555-0178', '2028-12-07', '2023-01-15'),
(NEXTVAL('seq_customer_id'), 'Brandon', 'Ross', 'brandon.r@email.com', '555-0179', '1950-08-14', '2023-01-29'),
(NEXTVAL('seq_customer_id'), 'Catherine', 'Henderson', 'catherine.h@email.com', '555-0180', '2029-04-21', '2023-02-12');

-- ====================================================
-- INSERT: account
-- ====================================================
-- Inserting 150 accounts (customers can have multiple accounts)
-- Mix of account types and statuses

INSERT INTO account (account_id, customer_id, branch_id, account_type, balance, opened_date, status) VALUES
-- Customer 1 (John Smith) - 2 accounts
(NEXTVAL('seq_account_id'), 1, 1, 'Savings', 12500.00, '2020-02-01', 'Active'),
(NEXTVAL('seq_account_id'), 1, 1, 'Checking', 3500.00, '2020-02-01', 'Active'),

-- Customer 2 (Emily Johnson) - 1 account
(NEXTVAL('seq_account_id'), 2, 2, 'Savings', 8500.00, '2020-03-10', 'Active'),

-- Customer 3 (Michael Williams) - 3 accounts
(NEXTVAL('seq_account_id'), 3, 3, 'Checking', 2200.00, '2020-03-20', 'Active'),
(NEXTVAL('seq_account_id'), 3, 3, 'Savings', 15000.00, '2020-03-20', 'Active'),
(NEXTVAL('seq_account_id'), 3, 3, 'Fixed Deposit', 50000.00, '2020-04-15', 'Active'),

-- Customer 4 (Sarah Brown) - 1 account
(NEXTVAL('seq_account_id'), 4, 4, 'Savings', 6200.00, '2020-04-05', 'Active'),

-- Customer 5 (David Jones) - 2 accounts
(NEXTVAL('seq_account_id'), 5, 5, 'Checking', 1800.00, '2020-04-20', 'Active'),
(NEXTVAL('seq_account_id'), 5, 5, 'Savings', 11000.00, '2020-04-20', 'Active'),

-- Customer 6 (Jessica Garcia) - 1 account
(NEXTVAL('seq_account_id'), 6, 6, 'Savings', 4500.00, '2020-05-12', 'Active'),

-- Customer 7 (Christopher Miller) - 2 accounts
(NEXTVAL('seq_account_id'), 7, 7, 'Checking', 3200.00, '2020-05-25', 'Active'),
(NEXTVAL('seq_account_id'), 7, 7, 'Savings', 18000.00, '2020-05-25', 'Active'),

-- Customer 8 (Amanda Davis) - 1 account
(NEXTVAL('seq_account_id'), 8, 8, 'Savings', 7800.00, '2020-06-08', 'Active'),

-- Customer 9 (James Rodriguez) - 3 accounts
(NEXTVAL('seq_account_id'), 9, 1, 'Checking', 4100.00, '2020-06-22', 'Active'),
(NEXTVAL('seq_account_id'), 9, 1, 'Savings', 22000.00, '2020-06-22', 'Active'),
(NEXTVAL('seq_account_id'), 9, 1, 'Fixed Deposit', 75000.00, '2020-07-10', 'Active'),

-- Customer 10 (Ashley Martinez) - 1 account
(NEXTVAL('seq_account_id'), 10, 2, 'Savings', 5600.00, '2020-07-05', 'Active'),

-- Continue with more accounts to reach ~150 accounts
-- Distributing across all customers and branches
(NEXTVAL('seq_account_id'), 11, 3, 'Checking', 2900.00, '2020-07-18', 'Active'),
(NEXTVAL('seq_account_id'), 11, 3, 'Savings', 13000.00, '2020-07-18', 'Active'),
(NEXTVAL('seq_account_id'), 12, 4, 'Savings', 6700.00, '2020-08-01', 'Active'),
(NEXTVAL('seq_account_id'), 13, 5, 'Checking', 2400.00, '2020-08-14', 'Active'),
(NEXTVAL('seq_account_id'), 13, 5, 'Savings', 16000.00, '2020-08-14', 'Active'),
(NEXTVAL('seq_account_id'), 14, 6, 'Savings', 5100.00, '2020-08-28', 'Active'),
(NEXTVAL('seq_account_id'), 15, 7, 'Checking', 3600.00, '2020-09-11', 'Active'),
(NEXTVAL('seq_account_id'), 15, 7, 'Savings', 19000.00, '2020-09-11', 'Active'),
(NEXTVAL('seq_account_id'), 16, 8, 'Savings', 7200.00, '2020-09-25', 'Active'),
(NEXTVAL('seq_account_id'), 17, 1, 'Checking', 2800.00, '2020-10-09', 'Active'),
(NEXTVAL('seq_account_id'), 17, 1, 'Savings', 14000.00, '2020-10-09', 'Active'),
(NEXTVAL('seq_account_id'), 18, 2, 'Savings', 5900.00, '2020-10-23', 'Active'),
(NEXTVAL('seq_account_id'), 19, 3, 'Checking', 3300.00, '2020-11-06', 'Active'),
(NEXTVAL('seq_account_id'), 19, 3, 'Savings', 17000.00, '2020-11-06', 'Active'),
(NEXTVAL('seq_account_id'), 20, 4, 'Savings', 6400.00, '2020-11-20', 'Active'),
(NEXTVAL('seq_account_id'), 21, 5, 'Checking', 2100.00, '2020-12-04', 'Active'),
(NEXTVAL('seq_account_id'), 21, 5, 'Savings', 12000.00, '2020-12-04', 'Active'),
(NEXTVAL('seq_account_id'), 22, 6, 'Savings', 4800.00, '2020-12-18', 'Active'),
(NEXTVAL('seq_account_id'), 23, 7, 'Checking', 3800.00, '2021-01-01', 'Active'),
(NEXTVAL('seq_account_id'), 23, 7, 'Savings', 21000.00, '2021-01-01', 'Active'),
(NEXTVAL('seq_account_id'), 24, 8, 'Savings', 7500.00, '2021-01-15', 'Active'),
(NEXTVAL('seq_account_id'), 25, 1, 'Checking', 2600.00, '2021-01-29', 'Active'),
(NEXTVAL('seq_account_id'), 25, 1, 'Savings', 15000.00, '2021-01-29', 'Active'),
(NEXTVAL('seq_account_id'), 26, 2, 'Savings', 6100.00, '2021-02-12', 'Active'),
(NEXTVAL('seq_account_id'), 27, 3, 'Checking', 3400.00, '2021-02-26', 'Active'),
(NEXTVAL('seq_account_id'), 27, 3, 'Savings', 18000.00, '2021-02-26', 'Active'),
(NEXTVAL('seq_account_id'), 28, 4, 'Savings', 6900.00, '2021-03-12', 'Active'),
(NEXTVAL('seq_account_id'), 29, 5, 'Checking', 2200.00, '2021-03-26', 'Active'),
(NEXTVAL('seq_account_id'), 29, 5, 'Savings', 13000.00, '2021-03-26', 'Active'),
(NEXTVAL('seq_account_id'), 30, 6, 'Savings', 5400.00, '2021-04-09', 'Active'),
(NEXTVAL('seq_account_id'), 31, 7, 'Checking', 3900.00, '2021-04-23', 'Active'),
(NEXTVAL('seq_account_id'), 31, 7, 'Savings', 20000.00, '2021-04-23', 'Active'),
(NEXTVAL('seq_account_id'), 32, 8, 'Savings', 8000.00, '2021-05-07', 'Active'),
(NEXTVAL('seq_account_id'), 33, 1, 'Checking', 2700.00, '2021-05-21', 'Active'),
(NEXTVAL('seq_account_id'), 33, 1, 'Savings', 14000.00, '2021-05-21', 'Active'),
(NEXTVAL('seq_account_id'), 34, 2, 'Savings', 5700.00, '2021-06-04', 'Active'),
(NEXTVAL('seq_account_id'), 35, 3, 'Checking', 3100.00, '2021-06-18', 'Active'),
(NEXTVAL('seq_account_id'), 35, 3, 'Savings', 16000.00, '2021-06-18', 'Active'),
(NEXTVAL('seq_account_id'), 36, 4, 'Savings', 6600.00, '2021-07-02', 'Active'),
(NEXTVAL('seq_account_id'), 37, 5, 'Checking', 2500.00, '2021-07-16', 'Active'),
(NEXTVAL('seq_account_id'), 37, 5, 'Savings', 11000.00, '2021-07-16', 'Active'),
(NEXTVAL('seq_account_id'), 38, 6, 'Savings', 5000.00, '2021-07-30', 'Active'),
(NEXTVAL('seq_account_id'), 39, 7, 'Checking', 3700.00, '2021-08-13', 'Active'),
(NEXTVAL('seq_account_id'), 39, 7, 'Savings', 19000.00, '2021-08-13', 'Active'),
(NEXTVAL('seq_account_id'), 40, 8, 'Savings', 7300.00, '2021-08-27', 'Active'),
(NEXTVAL('seq_account_id'), 41, 1, 'Checking', 3000.00, '2021-09-10', 'Active'),
(NEXTVAL('seq_account_id'), 41, 1, 'Savings', 15000.00, '2021-09-10', 'Active'),
(NEXTVAL('seq_account_id'), 42, 2, 'Savings', 6000.00, '2021-09-24', 'Active'),
(NEXTVAL('seq_account_id'), 43, 3, 'Checking', 3500.00, '2021-10-08', 'Active'),
(NEXTVAL('seq_account_id'), 43, 3, 'Savings', 17000.00, '2021-10-08', 'Active'),
(NEXTVAL('seq_account_id'), 44, 4, 'Savings', 6800.00, '2021-10-22', 'Active'),
(NEXTVAL('seq_account_id'), 45, 5, 'Checking', 2300.00, '2021-11-05', 'Active'),
(NEXTVAL('seq_account_id'), 45, 5, 'Savings', 12000.00, '2021-11-05', 'Active'),
(NEXTVAL('seq_account_id'), 46, 6, 'Savings', 5200.00, '2021-11-19', 'Active'),
(NEXTVAL('seq_account_id'), 47, 7, 'Checking', 4000.00, '2021-12-03', 'Active'),
(NEXTVAL('seq_account_id'), 47, 7, 'Savings', 22000.00, '2021-12-03', 'Active'),
(NEXTVAL('seq_account_id'), 48, 8, 'Savings', 7700.00, '2021-12-17', 'Active'),
(NEXTVAL('seq_account_id'), 49, 1, 'Checking', 2900.00, '2022-01-01', 'Active'),
(NEXTVAL('seq_account_id'), 49, 1, 'Savings', 13000.00, '2022-01-01', 'Active'),
(NEXTVAL('seq_account_id'), 50, 2, 'Savings', 5500.00, '2022-01-15', 'Active'),
(NEXTVAL('seq_account_id'), 51, 3, 'Checking', 3200.00, '2022-01-29', 'Active'),
(NEXTVAL('seq_account_id'), 51, 3, 'Savings', 18000.00, '2022-01-29', 'Active'),
(NEXTVAL('seq_account_id'), 52, 4, 'Savings', 6300.00, '2022-02-12', 'Active'),
(NEXTVAL('seq_account_id'), 53, 5, 'Checking', 2400.00, '2022-02-26', 'Active'),
(NEXTVAL('seq_account_id'), 53, 5, 'Savings', 14000.00, '2022-02-26', 'Active'),
(NEXTVAL('seq_account_id'), 54, 6, 'Savings', 4900.00, '2022-03-12', 'Active'),
(NEXTVAL('seq_account_id'), 55, 7, 'Checking', 3800.00, '2022-03-26', 'Active'),
(NEXTVAL('seq_account_id'), 55, 7, 'Savings', 20000.00, '2022-03-26', 'Active'),
(NEXTVAL('seq_account_id'), 56, 8, 'Savings', 7100.00, '2022-04-09', 'Active'),
(NEXTVAL('seq_account_id'), 57, 1, 'Checking', 2600.00, '2022-04-23', 'Active'),
(NEXTVAL('seq_account_id'), 57, 1, 'Savings', 15000.00, '2022-04-23', 'Active'),
(NEXTVAL('seq_account_id'), 58, 2, 'Savings', 5800.00, '2022-05-07', 'Active'),
(NEXTVAL('seq_account_id'), 59, 3, 'Checking', 3300.00, '2022-05-21', 'Active'),
(NEXTVAL('seq_account_id'), 59, 3, 'Savings', 16000.00, '2022-05-21', 'Active'),
(NEXTVAL('seq_account_id'), 60, 4, 'Savings', 6500.00, '2022-06-04', 'Active'),
(NEXTVAL('seq_account_id'), 61, 5, 'Checking', 2100.00, '2022-06-18', 'Active'),
(NEXTVAL('seq_account_id'), 61, 5, 'Savings', 11000.00, '2022-06-18', 'Active'),
(NEXTVAL('seq_account_id'), 62, 6, 'Savings', 5100.00, '2022-07-02', 'Active'),
(NEXTVAL('seq_account_id'), 63, 7, 'Checking', 3900.00, '2022-07-16', 'Active'),
(NEXTVAL('seq_account_id'), 63, 7, 'Savings', 21000.00, '2022-07-16', 'Active'),
(NEXTVAL('seq_account_id'), 64, 8, 'Savings', 7400.00, '2022-07-30', 'Active'),
(NEXTVAL('seq_account_id'), 65, 1, 'Checking', 2800.00, '2022-08-13', 'Active'),
(NEXTVAL('seq_account_id'), 65, 1, 'Savings', 14000.00, '2022-08-13', 'Active'),
(NEXTVAL('seq_account_id'), 66, 2, 'Savings', 5900.00, '2022-08-27', 'Active'),
(NEXTVAL('seq_account_id'), 67, 3, 'Checking', 3400.00, '2022-09-10', 'Active'),
(NEXTVAL('seq_account_id'), 67, 3, 'Savings', 17000.00, '2022-09-10', 'Active'),
(NEXTVAL('seq_account_id'), 68, 4, 'Savings', 6700.00, '2022-09-24', 'Active'),
(NEXTVAL('seq_account_id'), 69, 5, 'Checking', 2200.00, '2022-10-08', 'Active'),
(NEXTVAL('seq_account_id'), 69, 5, 'Savings', 12000.00, '2022-10-08', 'Active'),
(NEXTVAL('seq_account_id'), 70, 6, 'Savings', 5300.00, '2022-10-22', 'Active'),
(NEXTVAL('seq_account_id'), 71, 7, 'Checking', 4000.00, '2022-11-05', 'Active'),
(NEXTVAL('seq_account_id'), 71, 7, 'Savings', 23000.00, '2022-11-05', 'Active'),
(NEXTVAL('seq_account_id'), 72, 8, 'Savings', 7600.00, '2022-11-19', 'Active'),
(NEXTVAL('seq_account_id'), 73, 1, 'Checking', 2700.00, '2022-12-03', 'Active'),
(NEXTVAL('seq_account_id'), 73, 1, 'Savings', 15000.00, '2022-12-03', 'Active'),
(NEXTVAL('seq_account_id'), 74, 2, 'Savings', 6000.00, '2022-12-17', 'Active'),
(NEXTVAL('seq_account_id'), 75, 3, 'Checking', 3500.00, '2023-01-01', 'Active'),
(NEXTVAL('seq_account_id'), 75, 3, 'Savings', 18000.00, '2023-01-01', 'Active'),
(NEXTVAL('seq_account_id'), 76, 4, 'Savings', 6400.00, '2023-01-15', 'Active'),
(NEXTVAL('seq_account_id'), 77, 5, 'Checking', 2300.00, '2023-01-29', 'Active'),
(NEXTVAL('seq_account_id'), 77, 5, 'Savings', 13000.00, '2023-01-29', 'Active'),
(NEXTVAL('seq_account_id'), 78, 6, 'Savings', 5400.00, '2023-02-12', 'Active'),
(NEXTVAL('seq_account_id'), 79, 7, 'Checking', 4100.00, '2023-02-26', 'Active'),
(NEXTVAL('seq_account_id'), 79, 7, 'Savings', 24000.00, '2023-02-26', 'Active'),
(NEXTVAL('seq_account_id'), 80, 8, 'Savings', 7800.00, '2023-03-12', 'Active');

-- Add some closed/suspended accounts for variety
UPDATE account SET status = 'Closed', balance = 0.00 WHERE account_id IN (5, 15, 25);
UPDATE account SET status = 'Suspended' WHERE account_id IN (10, 20, 30);

-- ====================================================
-- INSERT: bank_transaction
-- ====================================================
-- Inserting 800+ transactions across various accounts
-- Mix of transaction types, dates, and statuses

-- Generate transactions for accounts (using a function-like approach with multiple inserts)
-- Transactions for Account 1
INSERT INTO bank_transaction (account_id, transaction_type, amount, transaction_date, status, description) VALUES
(1, 'Deposit', 5000.00, '2020-02-05 10:30:00', 'Success', 'Initial deposit'),
(1, 'Deposit', 2500.00, '2020-03-15 14:20:00', 'Success', 'Salary credit'),
(1, 'Withdrawal', 1000.00, '2020-04-10 09:15:00', 'Success', 'ATM withdrawal'),
(1, 'Interest', 125.00, '2020-05-01 00:00:00', 'Success', 'Monthly interest'),
(1, 'Deposit', 3000.00, '2020-06-20 11:45:00', 'Success', 'Transfer received'),
(1, 'Withdrawal', 500.00, '2020-07-05 16:30:00', 'Success', 'Online payment'),
(1, 'Interest', 130.00, '2020-08-01 00:00:00', 'Success', 'Monthly interest'),
(1, 'Deposit', 2000.00, '2020-09-12 13:20:00', 'Success', 'Refund'),
(1, 'Withdrawal', 750.00, '2020-10-18 10:10:00', 'Success', 'Bill payment'),
(1, 'Interest', 135.00, '2020-11-01 00:00:00', 'Success', 'Monthly interest');

-- Transactions for Account 2
INSERT INTO bank_transaction (account_id, transaction_type, amount, transaction_date, status, description) VALUES
(2, 'Deposit', 3500.00, '2020-02-15 09:00:00', 'Success', 'Initial deposit'),
(2, 'Deposit', 2000.00, '2020-03-25 15:30:00', 'Success', 'Salary credit'),
(2, 'Withdrawal', 800.00, '2020-04-20 11:20:00', 'Success', 'ATM withdrawal'),
(2, 'Interest', 85.00, '2020-05-01 00:00:00', 'Success', 'Monthly interest'),
(2, 'Deposit', 1500.00, '2020-06-15 14:45:00', 'Success', 'Transfer received'),
(2, 'Withdrawal', 400.00, '2020-07-10 10:15:00', 'Success', 'Online payment'),
(2, 'Interest', 90.00, '2020-08-01 00:00:00', 'Success', 'Monthly interest'),
(2, 'Deposit', 2500.00, '2020-09-20 12:30:00', 'Success', 'Bonus credit'),
(2, 'Withdrawal', 600.00, '2020-10-25 16:00:00', 'Success', 'Bill payment'),
(2, 'Interest', 95.00, '2020-11-01 00:00:00', 'Success', 'Monthly interest');

-- Continue with more transactions for other accounts
-- Using a pattern to generate diverse transaction data

-- Bulk insert for remaining accounts (simplified pattern)
-- This will create transactions for accounts 3-150
DO $$
DECLARE
    acc_id INTEGER;
    trans_date TIMESTAMP;
    trans_type VARCHAR(20);
    trans_amount DECIMAL(15,2);
    i INTEGER;
    month_offset INTEGER;
BEGIN
    -- Loop through accounts 3 to 150
    FOR acc_id IN 3..150 LOOP
        -- Generate 5-8 transactions per account
        FOR i IN 1..(5 + (acc_id % 4)) LOOP
            -- Calculate transaction date (spread over account's lifetime)
            month_offset := (acc_id % 12) + i;
            trans_date := (SELECT opened_date FROM account WHERE account_id = acc_id) + 
                         (month_offset || ' months')::INTERVAL + 
                         ((i * 3) || ' days')::INTERVAL +
                         ((i * 2) || ' hours')::INTERVAL;
            
            -- Determine transaction type (cycle through types)
            CASE (i % 4)
                WHEN 0 THEN trans_type := 'Deposit';
                WHEN 1 THEN trans_type := 'Withdrawal';
                WHEN 2 THEN trans_type := 'Transfer';
                ELSE trans_type := 'Interest';
            END CASE;
            
            -- Determine amount based on type
            CASE trans_type
                WHEN 'Deposit' THEN trans_amount := 500.00 + (RANDOM() * 4500.00);
                WHEN 'Withdrawal' THEN trans_amount := 100.00 + (RANDOM() * 900.00);
                WHEN 'Transfer' THEN trans_amount := 200.00 + (RANDOM() * 1800.00);
                ELSE trans_amount := 50.00 + (RANDOM() * 150.00);
            END CASE;
            
            -- Insert transaction (mostly successful, some failed/pending)
            INSERT INTO bank_transaction (account_id, transaction_type, amount, transaction_date, status, description)
            VALUES (
                acc_id,
                trans_type,
                trans_amount,
                trans_date,
                CASE WHEN (i % 10) = 0 THEN 'Failed' 
                     WHEN (i % 15) = 0 THEN 'Pending'
                     ELSE 'Success' END,
                trans_type || ' transaction #' || i
            );
        END LOOP;
    END LOOP;
END $$;

-- Add some specific high-value transactions for demonstration
INSERT INTO bank_transaction (account_id, transaction_type, amount, transaction_date, status, description) VALUES
(3, 'Deposit', 10000.00, '2020-05-10 10:00:00', 'Success', 'Large deposit'),
(9, 'Deposit', 25000.00, '2020-08-15 14:30:00', 'Success', 'Investment return'),
(15, 'Transfer', 5000.00, '2021-02-20 11:15:00', 'Success', 'Business transfer'),
(25, 'Deposit', 15000.00, '2021-06-10 09:45:00', 'Success', 'Loan disbursement'),
(35, 'Withdrawal', 3000.00, '2021-09-25 16:20:00', 'Success', 'Large withdrawal'),
(45, 'Deposit', 20000.00, '2022-01-15 10:30:00', 'Success', 'Property sale'),
(55, 'Transfer', 8000.00, '2022-05-20 13:00:00', 'Success', 'Family transfer'),
(65, 'Deposit', 12000.00, '2022-09-10 15:45:00', 'Success', 'Bonus payment'),
(75, 'Withdrawal', 5000.00, '2023-01-25 11:30:00', 'Success', 'Major purchase');

-- ====================================================
-- DATA VERIFICATION
-- ====================================================
-- Run these queries to verify data insertion

-- Count records
-- SELECT 'Branches' as table_name, COUNT(*) as count FROM branch
-- UNION ALL
-- SELECT 'Customers', COUNT(*) FROM customer
-- UNION ALL
-- SELECT 'Accounts', COUNT(*) FROM account
-- UNION ALL
-- SELECT 'Transactions', COUNT(*) FROM bank_transaction;

-- Sample queries to verify relationships
-- SELECT c.first_name, c.last_name, COUNT(a.account_id) as account_count
-- FROM customer c
-- LEFT JOIN account a ON c.customer_id = a.customer_id
-- GROUP BY c.customer_id, c.first_name, c.last_name
-- ORDER BY account_count DESC
-- LIMIT 10;

-- SELECT b.branch_name, COUNT(a.account_id) as account_count, SUM(a.balance) as total_balance
-- FROM branch b
-- LEFT JOIN account a ON b.branch_id = a.branch_id
-- GROUP BY b.branch_id, b.branch_name
-- ORDER BY total_balance DESC;

-- ====================================================
-- END OF DATA INSERTION SCRIPT
-- ====================================================


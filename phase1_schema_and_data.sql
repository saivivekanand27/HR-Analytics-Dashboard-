-- ============================================================
-- HR ANALYTICS PROJECT
-- Phase 1: Schema Definition and Sample Data
-- ============================================================
-- Compatible with PostgreSQL / MySQL
-- Total: 5 departments, 50 employees, 15 attrition records,
--        100 performance reviews
-- ============================================================


-- ============================================================
-- SECTION 1: SCHEMA DEFINITION
-- ============================================================

-- Drop tables if they exist (in reverse dependency order)
DROP TABLE IF EXISTS performance;
DROP TABLE IF EXISTS attrition;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;


-- ------------------------------------------------------------
-- Table: departments
-- Stores department information and location
-- ------------------------------------------------------------
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50),
    manager_id INT,
    location VARCHAR(50)
);


-- ------------------------------------------------------------
-- Table: employees
-- Core employee data including demographics and employment status
-- Status: 'Active' or 'Attrited'
-- ------------------------------------------------------------
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    name VARCHAR(100),
    age INT,
    gender VARCHAR(10),
    dept_id INT REFERENCES departments(dept_id),
    job_role VARCHAR(50),
    salary DECIMAL(10,2),
    hire_date DATE,
    status VARCHAR(20)
);


-- ------------------------------------------------------------
-- Table: attrition
-- Records for employees who have left the organization
-- exit_type: 'Voluntary' or 'Involuntary'
-- ------------------------------------------------------------
CREATE TABLE attrition (
    attrition_id INT PRIMARY KEY,
    emp_id INT REFERENCES employees(emp_id),
    exit_date DATE,
    reason VARCHAR(100),
    exit_type VARCHAR(20)
);


-- ------------------------------------------------------------
-- Table: performance
-- Annual performance reviews with ratings and promotion flags
-- rating: 1.0 to 5.0 scale
-- ------------------------------------------------------------
CREATE TABLE performance (
    perf_id INT PRIMARY KEY,
    emp_id INT REFERENCES employees(emp_id),
    review_year INT,
    rating DECIMAL(2,1),
    promotion_flag BOOLEAN
);


-- ============================================================
-- SECTION 2: DEPARTMENT DATA (5 departments)
-- ============================================================

INSERT INTO departments (dept_id, dept_name, manager_id, location) VALUES
(1, 'Sales',      1,  'New York'),
(2, 'IT',         11, 'San Francisco'),
(3, 'HR',         23, 'Chicago'),
(4, 'Finance',    31, 'Boston'),
(5, 'Operations', 41, 'Dallas');


-- ============================================================
-- SECTION 3: EMPLOYEE DATA (50 employees, 15 attrited = 30%)
-- ============================================================

-- ------------------------------------------------------------
-- Sales Department (dept_id=1, 10 employees, 3 attrited)
-- ------------------------------------------------------------
INSERT INTO employees (emp_id, name, age, gender, dept_id, job_role, salary, hire_date, status) VALUES
(1,  'Rajesh Kumar',    35, 'Male',   1, 'Sales Manager',        85000.00, '2018-03-15', 'Active'),
(2,  'Emily Carter',    28, 'Female', 1, 'Sales Representative', 52000.00, '2019-07-22', 'Active'),
(3,  'James Wilson',    42, 'Male',   1, 'Account Executive',    78000.00, '2018-11-01', 'Attrited'),
(4,  'Priya Sharma',    31, 'Female', 1, 'Sales Representative', 48000.00, '2020-02-10', 'Active'),
(5,  'Michael Brown',   38, 'Male',   1, 'Sales Representative', 55000.00, '2019-05-18', 'Active'),
(6,  'Sarah Johnson',   26, 'Female', 1, 'Sales Associate',      42000.00, '2022-01-09', 'Attrited'),
(7,  'David Lee',       45, 'Male',   1, 'Account Executive',    82000.00, '2018-06-20', 'Active'),
(8,  'Ananya Patel',    29, 'Female', 1, 'Sales Representative', 50000.00, '2021-04-12', 'Active'),
(9,  'Robert Taylor',   33, 'Male',   1, 'Sales Associate',      45000.00, '2020-08-03', 'Attrited'),
(10, 'Lisa Anderson',   37, 'Female', 1, 'Sales Manager',        88000.00, '2019-01-14', 'Active');

-- ------------------------------------------------------------
-- IT Department (dept_id=2, 12 employees, 4 attrited)
-- ------------------------------------------------------------
INSERT INTO employees (emp_id, name, age, gender, dept_id, job_role, salary, hire_date, status) VALUES
(11, 'Chen Wei',          40, 'Male',   2, 'IT Manager',         95000.00, '2018-02-01', 'Active'),
(12, 'Jessica Martinez',  27, 'Female', 2, 'Software Developer', 72000.00, '2020-06-15', 'Active'),
(13, 'Arjun Reddy',       32, 'Male',   2, 'Software Developer', 75000.00, '2019-09-22', 'Attrited'),
(14, 'Nicole White',      35, 'Female', 2, 'Data Analyst',       68000.00, '2019-03-10', 'Active'),
(15, 'Kevin Park',        29, 'Male',   2, 'Software Developer', 70000.00, '2021-01-18', 'Active'),
(16, 'Samantha Davis',    25, 'Female', 2, 'QA Engineer',        58000.00, '2022-05-07', 'Attrited'),
(17, 'Vikram Singh',      44, 'Male',   2, 'IT Manager',         98000.00, '2018-08-12', 'Active'),
(18, 'Amanda Clark',      30, 'Female', 2, 'Data Analyst',       65000.00, '2020-11-25', 'Active'),
(19, 'Thomas Harris',     36, 'Male',   2, 'DevOps Engineer',    80000.00, '2019-07-08', 'Attrited'),
(20, 'Maria Garcia',      28, 'Female', 2, 'Software Developer', 71000.00, '2021-09-14', 'Active'),
(21, 'Daniel Kim',        31, 'Male',   2, 'QA Engineer',        60000.00, '2020-04-20', 'Attrited'),
(22, 'Sophia Turner',     26, 'Female', 2, 'Software Developer', 67000.00, '2023-02-13', 'Active');

-- ------------------------------------------------------------
-- HR Department (dept_id=3, 8 employees, 2 attrited)
-- ------------------------------------------------------------
INSERT INTO employees (emp_id, name, age, gender, dept_id, job_role, salary, hire_date, status) VALUES
(23, 'Patricia Moore',    48, 'Female', 3, 'HR Director',       92000.00, '2018-01-10', 'Active'),
(24, 'Carlos Rodriguez',  34, 'Male',   3, 'HR Specialist',     55000.00, '2019-06-17', 'Active'),
(25, 'Aisha Khan',        30, 'Female', 3, 'Recruiter',         50000.00, '2020-10-05', 'Attrited'),
(26, 'Brian Thompson',    39, 'Male',   3, 'HR Specialist',     58000.00, '2019-02-28', 'Active'),
(27, 'Deepika Nair',      27, 'Female', 3, 'Recruiter',         48000.00, '2021-07-19', 'Active'),
(28, 'William Jackson',   43, 'Male',   3, 'Training Manager',  72000.00, '2018-09-03', 'Active'),
(29, 'Rachel Green',      32, 'Female', 3, 'HR Analyst',        54000.00, '2022-03-21', 'Attrited'),
(30, 'Omar Hassan',       36, 'Male',   3, 'HR Specialist',     57000.00, '2020-01-06', 'Active');

-- ------------------------------------------------------------
-- Finance Department (dept_id=4, 10 employees, 3 attrited)
-- ------------------------------------------------------------
INSERT INTO employees (emp_id, name, age, gender, dept_id, job_role, salary, hire_date, status) VALUES
(31, 'Margaret Chen',       50, 'Female', 4, 'Finance Director',   105000.00, '2018-04-02', 'Active'),
(32, 'Steven Wright',       38, 'Male',   4, 'Financial Analyst',   72000.00, '2019-08-19', 'Active'),
(33, 'Neha Gupta',          29, 'Female', 4, 'Accountant',          55000.00, '2020-05-11', 'Attrited'),
(34, 'Christopher Allen',   41, 'Male',   4, 'Financial Analyst',   76000.00, '2018-12-07', 'Active'),
(35, 'Lauren Phillips',     33, 'Female', 4, 'Accountant',          58000.00, '2021-02-23', 'Active'),
(36, 'Rahul Mehta',         37, 'Male',   4, 'Finance Manager',     88000.00, '2019-04-15', 'Active'),
(37, 'Jennifer Scott',      26, 'Female', 4, 'Junior Accountant',   45000.00, '2022-08-30', 'Attrited'),
(38, 'Alexander King',      44, 'Male',   4, 'Senior Analyst',      82000.00, '2018-07-22', 'Active'),
(39, 'Fatima Ali',           31, 'Female', 4, 'Accountant',          56000.00, '2020-09-14', 'Active'),
(40, 'Nathan Brooks',       35, 'Male',   4, 'Financial Analyst',   70000.00, '2021-06-08', 'Attrited');

-- ------------------------------------------------------------
-- Operations Department (dept_id=5, 10 employees, 3 attrited)
-- ------------------------------------------------------------
INSERT INTO employees (emp_id, name, age, gender, dept_id, job_role, salary, hire_date, status) VALUES
(41, 'Richard Evans',     47, 'Male',   5, 'Operations Director',    96000.00, '2018-05-14', 'Active'),
(42, 'Michelle Torres',   30, 'Female', 5, 'Operations Analyst',     52000.00, '2020-03-22', 'Active'),
(43, 'Suresh Iyer',       36, 'Male',   5, 'Logistics Coordinator',  48000.00, '2019-11-08', 'Attrited'),
(44, 'Angela Robinson',   28, 'Female', 5, 'Operations Analyst',     50000.00, '2021-08-16', 'Active'),
(45, 'Mark Phillips',     42, 'Male',   5, 'Supply Chain Manager',   78000.00, '2018-10-29', 'Active'),
(46, 'Kavita Joshi',      25, 'Female', 5, 'Operations Associate',   42000.00, '2023-01-09', 'Attrited'),
(47, 'Gregory Hall',      39, 'Male',   5, 'Logistics Coordinator',  52000.00, '2019-06-25', 'Active'),
(48, 'Diana Murphy',      34, 'Female', 5, 'Operations Analyst',     54000.00, '2020-07-13', 'Active'),
(49, 'Amit Verma',        31, 'Male',   5, 'Operations Associate',   44000.00, '2022-04-18', 'Attrited'),
(50, 'Sandra Cooper',     40, 'Female', 5, 'Supply Chain Manager',   76000.00, '2019-01-30', 'Active');


-- ============================================================
-- SECTION 4: ATTRITION DATA (15 records)
-- Records for all employees with status = 'Attrited'
-- ============================================================

INSERT INTO attrition (attrition_id, emp_id, exit_date, reason, exit_type) VALUES
(1,  3,  '2023-06-15', 'Better Opportunity',  'Voluntary'),
(2,  6,  '2023-09-30', 'Work-Life Balance',   'Voluntary'),
(3,  9,  '2022-12-01', 'Low Compensation',    'Voluntary'),
(4,  13, '2022-08-15', 'Career Growth',       'Voluntary'),
(5,  16, '2024-01-20', 'Relocation',          'Voluntary'),
(6,  19, '2023-03-10', 'Better Opportunity',  'Voluntary'),
(7,  21, '2023-11-05', 'Management Issues',   'Involuntary'),
(8,  25, '2023-04-22', 'Low Compensation',    'Voluntary'),
(9,  29, '2024-02-14', 'Work-Life Balance',   'Voluntary'),
(10, 33, '2023-07-30', 'Career Growth',       'Voluntary'),
(11, 37, '2024-03-15', 'Low Compensation',    'Voluntary'),
(12, 40, '2023-01-20', 'Better Opportunity',  'Voluntary'),
(13, 43, '2022-05-17', 'Relocation',          'Voluntary'),
(14, 46, '2024-04-10', 'Management Issues',   'Involuntary'),
(15, 49, '2023-08-25', 'Work-Life Balance',   'Voluntary');


-- ============================================================
-- SECTION 5: PERFORMANCE DATA (100 records)
-- 2 reviews per employee (2022 and 2023) = 100 total
-- Ratings: 2.0 to 5.0 scale
-- ~15-20% promotion_flag = TRUE
-- Attrited employees tend toward slightly lower ratings
-- ============================================================

-- ------------------------------------------------------------
-- Performance Reviews - 2022
-- ------------------------------------------------------------
INSERT INTO performance (perf_id, emp_id, review_year, rating, promotion_flag) VALUES
-- Sales Department (2022)
(1,  1,  2022, 4.5, TRUE),     -- Rajesh Kumar (Active, high performer)
(2,  2,  2022, 3.8, FALSE),    -- Emily Carter (Active)
(3,  3,  2022, 3.2, FALSE),    -- James Wilson (Attrited)
(4,  4,  2022, 3.5, FALSE),    -- Priya Sharma (Active)
(5,  5,  2022, 3.9, FALSE),    -- Michael Brown (Active)
(6,  6,  2022, 2.8, FALSE),    -- Sarah Johnson (Attrited, lower rating)
(7,  7,  2022, 4.2, TRUE),     -- David Lee (Active, promoted)
(8,  8,  2022, 3.6, FALSE),    -- Ananya Patel (Active)
(9,  9,  2022, 2.5, FALSE),    -- Robert Taylor (Attrited, low rating)
(10, 10, 2022, 4.3, FALSE),    -- Lisa Anderson (Active, high performer)

-- IT Department (2022)
(11, 11, 2022, 4.6, TRUE),     -- Chen Wei (Active, promoted)
(12, 12, 2022, 4.0, FALSE),    -- Jessica Martinez (Active)
(13, 13, 2022, 3.1, FALSE),    -- Arjun Reddy (Attrited)
(14, 14, 2022, 3.7, FALSE),    -- Nicole White (Active)
(15, 15, 2022, 4.1, FALSE),    -- Kevin Park (Active)
(16, 16, 2022, 2.9, FALSE),    -- Samantha Davis (Attrited, lower rating)
(17, 17, 2022, 4.4, TRUE),     -- Vikram Singh (Active, promoted)
(18, 18, 2022, 3.5, FALSE),    -- Amanda Clark (Active)
(19, 19, 2022, 3.0, FALSE),    -- Thomas Harris (Attrited)
(20, 20, 2022, 3.8, FALSE),    -- Maria Garcia (Active)
(21, 21, 2022, 2.7, FALSE),    -- Daniel Kim (Attrited, low rating)
(22, 22, 2022, 3.9, FALSE),    -- Sophia Turner (Active)

-- HR Department (2022)
(23, 23, 2022, 4.7, TRUE),     -- Patricia Moore (Active, promoted)
(24, 24, 2022, 3.6, FALSE),    -- Carlos Rodriguez (Active)
(25, 25, 2022, 3.0, FALSE),    -- Aisha Khan (Attrited)
(26, 26, 2022, 3.8, FALSE),    -- Brian Thompson (Active)
(27, 27, 2022, 3.4, FALSE),    -- Deepika Nair (Active)
(28, 28, 2022, 4.1, FALSE),    -- William Jackson (Active)
(29, 29, 2022, 2.6, FALSE),    -- Rachel Green (Attrited, low rating)
(30, 30, 2022, 3.7, FALSE),    -- Omar Hassan (Active)

-- Finance Department (2022)
(31, 31, 2022, 4.8, TRUE),     -- Margaret Chen (Active, promoted)
(32, 32, 2022, 4.0, FALSE),    -- Steven Wright (Active)
(33, 33, 2022, 3.3, FALSE),    -- Neha Gupta (Attrited)
(34, 34, 2022, 3.9, FALSE),    -- Christopher Allen (Active)
(35, 35, 2022, 3.5, FALSE),    -- Lauren Phillips (Active)
(36, 36, 2022, 4.2, TRUE),     -- Rahul Mehta (Active, promoted)
(37, 37, 2022, 2.4, FALSE),    -- Jennifer Scott (Attrited, low rating)
(38, 38, 2022, 4.3, FALSE),    -- Alexander King (Active)
(39, 39, 2022, 3.6, FALSE),    -- Fatima Ali (Active)
(40, 40, 2022, 3.2, FALSE),    -- Nathan Brooks (Attrited)

-- Operations Department (2022)
(41, 41, 2022, 4.5, TRUE),     -- Richard Evans (Active, promoted)
(42, 42, 2022, 3.7, FALSE),    -- Michelle Torres (Active)
(43, 43, 2022, 2.8, FALSE),    -- Suresh Iyer (Attrited, lower rating)
(44, 44, 2022, 3.4, FALSE),    -- Angela Robinson (Active)
(45, 45, 2022, 4.0, FALSE),    -- Mark Phillips (Active)
(46, 46, 2022, 3.1, FALSE),    -- Kavita Joshi (Attrited)
(47, 47, 2022, 3.6, FALSE),    -- Gregory Hall (Active)
(48, 48, 2022, 3.8, FALSE),    -- Diana Murphy (Active)
(49, 49, 2022, 2.3, FALSE),    -- Amit Verma (Attrited, low rating)
(50, 50, 2022, 4.1, TRUE),     -- Sandra Cooper (Active, promoted)

-- ------------------------------------------------------------
-- Performance Reviews - 2023
-- ------------------------------------------------------------
-- Sales Department (2023)
(51, 1,  2023, 4.6, FALSE),    -- Rajesh Kumar (Active, consistent high)
(52, 2,  2023, 4.1, TRUE),     -- Emily Carter (Active, promoted)
(53, 3,  2023, 3.0, FALSE),    -- James Wilson (Attrited, declining)
(54, 4,  2023, 3.7, FALSE),    -- Priya Sharma (Active)
(55, 5,  2023, 4.0, FALSE),    -- Michael Brown (Active, improved)
(56, 6,  2023, 2.5, FALSE),    -- Sarah Johnson (Attrited, low rating)
(57, 7,  2023, 4.4, FALSE),    -- David Lee (Active, consistent)
(58, 8,  2023, 3.9, FALSE),    -- Ananya Patel (Active, improving)
(59, 9,  2023, 2.2, FALSE),    -- Robert Taylor (Attrited, declining)
(60, 10, 2023, 4.5, TRUE),     -- Lisa Anderson (Active, promoted)

-- IT Department (2023)
(61, 11, 2023, 4.7, FALSE),    -- Chen Wei (Active, consistent)
(62, 12, 2023, 4.2, TRUE),     -- Jessica Martinez (Active, promoted)
(63, 13, 2023, 2.8, FALSE),    -- Arjun Reddy (Attrited, declining)
(64, 14, 2023, 4.0, FALSE),    -- Nicole White (Active, improved)
(65, 15, 2023, 4.3, TRUE),     -- Kevin Park (Active, promoted)
(66, 16, 2023, 2.6, FALSE),    -- Samantha Davis (Attrited, low)
(67, 17, 2023, 4.5, FALSE),    -- Vikram Singh (Active, consistent)
(68, 18, 2023, 3.8, FALSE),    -- Amanda Clark (Active)
(69, 19, 2023, 2.7, FALSE),    -- Thomas Harris (Attrited, declining)
(70, 20, 2023, 4.0, FALSE),    -- Maria Garcia (Active, improved)
(71, 21, 2023, 2.4, FALSE),    -- Daniel Kim (Attrited, declining)
(72, 22, 2023, 4.1, FALSE),    -- Sophia Turner (Active, improved)

-- HR Department (2023)
(73, 23, 2023, 4.8, FALSE),    -- Patricia Moore (Active, top performer)
(74, 24, 2023, 3.9, FALSE),    -- Carlos Rodriguez (Active, improving)
(75, 25, 2023, 2.8, FALSE),    -- Aisha Khan (Attrited)
(76, 26, 2023, 4.0, TRUE),     -- Brian Thompson (Active, promoted)
(77, 27, 2023, 3.7, FALSE),    -- Deepika Nair (Active)
(78, 28, 2023, 4.3, FALSE),    -- William Jackson (Active)
(79, 29, 2023, 2.3, FALSE),    -- Rachel Green (Attrited, declining)
(80, 30, 2023, 3.9, FALSE),    -- Omar Hassan (Active)

-- Finance Department (2023)
(81, 31, 2023, 4.9, FALSE),    -- Margaret Chen (Active, top performer)
(82, 32, 2023, 4.2, TRUE),     -- Steven Wright (Active, promoted)
(83, 33, 2023, 3.1, FALSE),    -- Neha Gupta (Attrited)
(84, 34, 2023, 4.1, FALSE),    -- Christopher Allen (Active)
(85, 35, 2023, 3.8, FALSE),    -- Lauren Phillips (Active)
(86, 36, 2023, 4.4, FALSE),    -- Rahul Mehta (Active, consistent)
(87, 37, 2023, 2.2, FALSE),    -- Jennifer Scott (Attrited, low)
(88, 38, 2023, 4.5, TRUE),     -- Alexander King (Active, promoted)
(89, 39, 2023, 3.8, FALSE),    -- Fatima Ali (Active)
(90, 40, 2023, 3.0, FALSE),    -- Nathan Brooks (Attrited, declining)

-- Operations Department (2023)
(91, 41, 2023, 4.6, FALSE),    -- Richard Evans (Active, consistent)
(92, 42, 2023, 4.0, TRUE),     -- Michelle Torres (Active, promoted)
(93, 43, 2023, 2.5, FALSE),    -- Suresh Iyer (Attrited, low)
(94, 44, 2023, 3.6, FALSE),    -- Angela Robinson (Active)
(95, 45, 2023, 4.2, FALSE),    -- Mark Phillips (Active)
(96, 46, 2023, 2.9, FALSE),    -- Kavita Joshi (Attrited)
(97, 47, 2023, 3.8, FALSE),    -- Gregory Hall (Active)
(98, 48, 2023, 4.1, FALSE),    -- Diana Murphy (Active, improved)
(99, 49, 2023, 2.0, FALSE),    -- Amit Verma (Attrited, lowest)
(100,50, 2023, 4.3, FALSE);    -- Sandra Cooper (Active, consistent)


-- ============================================================
-- END OF PHASE 1: Schema and Data
-- ============================================================
-- Summary:
--   Departments:          5 records
--   Employees:           50 records (35 Active, 15 Attrited)
--   Attrition:           15 records (13 Voluntary, 2 Involuntary)
--   Performance Reviews: 100 records (50 employees × 2 years)
--   Promotions:          18 out of 100 reviews (18%)
-- ============================================================

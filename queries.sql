-- ==========================================
-- ANSI SQL Practice: Basic to Medium Queries
-- Schema: Departments, Employees, Orders
-- ==========================================

-- 0. Table Definitions (DDL)
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL,
    location VARCHAR(50)
);

CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    dept_id INT,
    manager_id INT,
    salary DECIMAL(10, 2),
    hire_date DATE,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    emp_id INT,
    order_amount DECIMAL(10, 2),
    order_date DATE,
    status VARCHAR(20),
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

-- ==========================================
-- PART 1: BASIC FILTERING & SORTING
-- ==========================================

-- 1. Employees earning more than 60,000 sorted from highest to lowest salary
SELECT emp_name, salary, hire_date
FROM employees
WHERE salary > 60000
ORDER BY salary DESC;

-- 2. Pattern matching (LIKE) and date range filtering (BETWEEN)
SELECT emp_name, hire_date
FROM employees
WHERE emp_name LIKE 'A%'
  AND hire_date BETWEEN '2024-01-01' AND '2025-12-31';

-- 3. Unique department IDs for employees who report to a manager (NULL handling)
SELECT DISTINCT dept_id
FROM employees
WHERE manager_id IS NOT NULL;

-- 4. Fetch top 3 highest-paid employees
SELECT emp_name, salary
FROM employees
ORDER BY salary DESC
LIMIT 3;

-- ==========================================
-- PART 2: AGGREGATIONS, GROUP BY & HAVING
-- ==========================================

-- 5. Company-wide salary summary using aggregate functions
SELECT COUNT(*) AS total_employees,
       ROUND(AVG(salary), 2) AS avg_salary,
       MAX(salary) AS highest_salary,
       MIN(salary) AS lowest_salary
FROM employees;

-- 6. Employee count and average salary per department
SELECT dept_id,
       COUNT(emp_id) AS emp_count,
       ROUND(AVG(salary), 2) AS avg_salary
FROM employees
GROUP BY dept_id;

-- 7. Departments with total payroll exceeding 150,000 (HAVING clause)
SELECT dept_id, SUM(salary) AS total_payroll
FROM employees
GROUP BY dept_id
HAVING SUM(salary) > 150000;

-- 8. Categorize employees into salary bands using CASE WHEN
SELECT emp_name,
       salary,
       CASE
           WHEN salary >= 90000 THEN 'High'
           WHEN salary >= 60000 THEN 'Medium'
           ELSE 'Entry'
       END AS salary_band
FROM employees;

-- ==========================================
-- PART 3: JOINS (INNER, LEFT, SELF, MULTI-TABLE)
-- ==========================================

-- 9. INNER JOIN: List each employee with their department name and location
SELECT e.emp_name, d.dept_name, d.location, e.salary
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id;

-- 10. LEFT JOIN: Find departments that currently have no employees
SELECT d.dept_id, d.dept_name
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
WHERE e.emp_id IS NULL;

-- 11. SELF JOIN: Pair each employee with their manager's name
SELECT e.emp_name AS employee_name,
       m.emp_name AS manager_name
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- 12. Multi-table JOIN with aggregation: Total completed order revenue per department
SELECT d.dept_name,
       COUNT(o.order_id) AS completed_orders,
       SUM(o.order_amount) AS total_revenue
FROM orders o
INNER JOIN employees e ON o.emp_id = e.emp_id
INNER JOIN departments d ON e.dept_id = d.dept_id
WHERE o.status = 'Completed'
GROUP BY d.dept_name
ORDER BY total_revenue DESC;

-- ==========================================
-- PART 4: MEDIUM QUERIES & SUBQUERIES
-- ==========================================

-- 13. Find the second highest distinct salary using a subquery
SELECT MAX(salary) AS second_highest_salary
FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);

-- 14. Correlated subquery: Employees earning above their own department's average
SELECT e.emp_name, e.dept_id, e.salary
FROM employees e
WHERE e.salary > (
    SELECT AVG(e2.salary)
    FROM employees e2
    WHERE e2.dept_id = e.dept_id
);

-- 15. Identify repeat customers (duplicate detection with HAVING)
SELECT customer_name, COUNT(*) AS order_count
FROM orders
GROUP BY customer_name
HAVING COUNT(*) > 1
ORDER BY order_count DESC;

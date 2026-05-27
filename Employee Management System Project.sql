CREATE DATABASE EMP_MANAGEMENT;
USE EMP_MANAGEMENT;

-- Table 1: Job Department
CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);
-- Table 2: Salary/Bonus
CREATE TABLE SalaryBonus (
    salary_ID INT PRIMARY KEY,
    Job_ID INT,
    amount DECIMAL(10,2),
    annual DECIMAL(10,2),
    bonus DECIMAL(10,2),
    CONSTRAINT fk_salary_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(Job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
-- Table 3: Employee
CREATE TABLE Employee (
    emp_ID INT PRIMARY KEY,
    firstname VARCHAR(50),
    lastname VARCHAR(50),
    gender VARCHAR(10),
    age INT,
    contact_add VARCHAR(100),
    emp_email VARCHAR(100) UNIQUE,
    emp_pass VARCHAR(50),
    Job_ID INT,
    CONSTRAINT fk_employee_job FOREIGN KEY (Job_ID)
        REFERENCES JobDepartment(Job_ID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- Table 4: Qualification
CREATE TABLE Qualification (
    QualID INT PRIMARY KEY,
    Emp_ID INT,
    Position VARCHAR(50),
    Requirements VARCHAR(255),
    Date_In DATE,
    CONSTRAINT fk_qualification_emp FOREIGN KEY (Emp_ID)
        REFERENCES Employee(emp_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Table 5: Leaves
CREATE TABLE Leaves (
    leave_ID INT PRIMARY KEY,
    emp_ID INT,
    date DATE,
    reason TEXT,
    CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- Table 6: Payroll
CREATE TABLE Payroll (
    payroll_ID INT PRIMARY KEY,
    emp_ID INT,
    job_ID INT,
    salary_ID INT,
    leave_ID INT,
    date DATE,
    report TEXT,
    total_amount DECIMAL(10,2),
    CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) REFERENCES SalaryBonus(salary_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);

SELECT * FROM EMPLOYEE;
SELECT * FROM JOBDEPARTMENT;
SELECT * FROM LEAVES;
SELECT * FROM PAYROLL;
SELECT * FROM QUALIFICATION;
SELECT * FROM SALARYBONUS;

-- 1 EMPLOYEE INSIGHTS
-- How many unique employees are currently in the system?
SELECT COUNT(DISTINCT emp_ID) AS unique_employeeS
FROM employee;

-- Which departments have the highest number of employees?
SELECT J.Jobdept,COUNT(E.emp_ID) FROM EMPLOYEE AS E
JOIN JOBDEPARTMENT AS J
ON E.Job_ID = J.Job_ID
GROUP BY J.Jobdept
ORDER BY COUNT(EMP_ID) DESC
LIMIT 2;

-- What is the average salary per department?
SELECT j.jobdept,AVG(s.amount) AS avg_salary
FROM Employee as e
JOIN jobdepartment as j
ON e.Job_ID = j.Job_ID
JOIN Salarybonus s
ON j.Job_ID = s.Job_ID
GROUP BY j.jobdept
ORDER BY avg_salary DESC;

-- Who are the top 5 highest-paid employees
SELECT e.emp_ID,e.FirstName,e.LastName,j.jobdept,s.amount
FROM Employee e
JOIN JobDepartment j
ON e.Job_ID = j.Job_ID
JOIN SalaryBonus s
ON j.Job_ID = s.Job_ID
ORDER BY s.amount DESC
LIMIT 5;

-- What is the total salary expenditure across the company?
SELECT SUM(s.amount) AS total_salary_expenditure
FROM Employee e
JOIN SalaryBonus s
ON e.Job_ID = s.Job_ID;

-- 2. JOB ROLE AND DEPARTMENT ANALYSIS
-- How many different job roles exist in each department?
SELECT jobdept AS department,COUNT(DISTINCT name) AS total_job_roles
FROM jobdepartment
GROUP BY jobdept
ORDER BY total_job_roles DESC;

-- What is the average salary range per department?
SELECT Jobdept AS Department,
ROUND(AVG(
(CAST(REPLACE(SUBSTRING_INDEX(SalaryRange, '-', 1), '$', '') AS UNSIGNED) 
+
CAST(REPLACE(SUBSTRING_INDEX(SalaryRange, '-', -1), '$', '') AS UNSIGNED)
) / 2
), 2) AS Avg_SalaryRange
FROM JobDepartment
GROUP BY JobDept
ORDER BY Avg_SalaryRange DESC;

-- Which job roles offer the highest salary?
SELECT j.jobdept,SUM(s.amount) as Salary
from jobdepartment as j
join salarybonus as s
on j.job_ID = s.job_ID
group by j.jobdept
order by Salary desc
limit 1;

-- Which departments have the highest total salary allocation?
SELECT j.jobdept AS department_name,SUM(s.amount) AS total_monthly_salary
FROM jobdepartment j
JOIN salarybonus s
ON j.Job_ID = s.Job_ID
GROUP BY j.jobdept
ORDER BY total_monthly_salary DESC
limit 1;

-- 3. QUALIFICATION AND SKILLS ANALYSIS

-- How many employees have at least one qualification listed?
SELECT COUNT(DISTINCT Emp_ID) AS employees_with_qualifications
FROM qualification;

-- Which positions require the most qualifications?
SELECT Position,COUNT(*) AS total_qualifications_required
FROM qualification
GROUP BY Position
ORDER BY total_qualifications_required DESC;

-- Which employees have the highest number of qualifications?
SELECT e.emp_ID,e.firstname,e.lastname,COUNT(q.QualID) AS total_qualifications
FROM employee e
JOIN qualification q
ON e.emp_ID = q.Emp_ID
GROUP BY e.emp_ID, e.firstname, e.lastname
ORDER BY total_qualifications DESC;

-- 4. LEAVE AND ABSENCE PATTERNS
-- Which year had the most employees taking leaves?
SELECT YEAR(date) AS leave_year,COUNT(DISTINCT emp_ID) AS employees_on_leave
FROM leaves
GROUP BY YEAR(date)
ORDER BY employees_on_leave DESC;

-- What is the average number of leave days taken by its employees per department?
SELECT jd.jobdept AS department_name, round(AVG(emp_leaves.total_leave_days),0) AS avg_leave_days_per_employee
FROM employee e
JOIN jobdepartment jd
ON e.Job_ID = jd.Job_ID
JOIN (SELECT emp_ID,COUNT(leave_ID) AS total_leave_days
FROM leaves
GROUP BY emp_ID
) as emp_leaves
ON e.emp_ID = emp_leaves.emp_ID
GROUP BY jd.jobdept
ORDER BY avg_leave_days_per_employee DESC;

-- Which employees have taken the most leaves?
SELECT e.emp_ID,e.firstname,e.lastname,COUNT(l.leave_ID) AS total_leaves_taken
FROM employee e
JOIN leaves l
ON e.emp_ID = l.emp_ID
GROUP BY e.emp_ID, e.firstname, e.lastname
ORDER BY total_leaves_taken DESC;

-- What is the total number of leave days taken company-wide?
SELECT COUNT(leave_ID) AS total_leave_days_companywide
FROM leaves;

-- How do leave days correlate with payroll amounts?
SELECT e.emp_id,e.firstname,SUM(l.leave_id) AS total_leave_days,p.total_amount
FROM employee as e
JOIN leaves as l 
ON e.emp_id = l.emp_id
JOIN payroll as p 
ON e.emp_id = p.emp_id
GROUP BY e.emp_id,p.total_amount
ORDER BY total_leave_days DESC;  # if total leaves increases , salary amount decreases.

-- 5. PAYROLL AND COMPENSATION ANALYSIS
-- What is the total monthly payroll processed?
SELECT SUM(total_amount) AS total_monthly_payroll
FROM payroll;

-- What is the average bonus given per department?
SELECT jd.jobdept AS department_name,ROUND(AVG(sb.bonus),2) AS avg_bonus
FROM jobdepartment jd
JOIN salarybonus sb
ON jd.Job_ID = sb.Job_ID
GROUP BY jd.jobdept
ORDER BY avg_bonus DESC;

-- Which department receives the highest total bonuses?
SELECT jd.jobdept AS department_name,SUM(sb.bonus) AS total_bonus
FROM jobdepartment jd
JOIN salarybonus sb
ON jd.Job_ID = sb.Job_ID
GROUP BY jd.jobdept
ORDER BY total_bonus DESC;

-- What is the average value of total_amount after considering leave deductions?
SELECT ROUND(AVG(total_amount),2) AS avg_payroll_after_leave_deductions
FROM payroll;
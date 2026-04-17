create database employeemanagement;
use employeemanagement;

-- Table 1: Job Department
CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);

select * from jobdepartment;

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

select * from salarybonus;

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

select * from employee;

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

select * from qualification;

-- Table 5: Leaves
CREATE TABLE Leaves (
    leave_ID INT PRIMARY KEY,
    emp_ID INT,
    date DATE,
    reason TEXT,
    CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

select * from leaves;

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

select * from payroll;

-- EMPLOYEE INSIGHTS
-- 1.How many unique employees are currently in the system?
select count(*) as Count_Unique_Emp from Employee;

-- 2. Which departments have the highest number of employees?
select j.jobdept, count(e.emp_id) as emp_count
from jobdepartment j
join employee e 
on j.job_id = e.job_id
group by j.jobdept
order by emp_count desc;


-- 3.What is the average salary per department?
select j.jobdept , avg(s.annual) as average_salary
from jobdepartment j 
join salarybonus s 
on j.job_id = s.job_id
group by j.jobdept;

-- 4.Who are the top 5 highest-paid employees?
select e.emp_id, concat(firstname,' ',lastname) as full_name, s.amount
from employee e
join salarybonus s
on e.job_id = s.job_id
order by s.annual desc
limit 5;

-- 5. What is the total salary expenditure across the company?
select sum(s.annual) as total_salary_expenditure_company
from employee e 
join salarybonus s
on e.job_id = s.job_id;

-- 2. JOB ROLE AND DEPARTMENT ANALYSIS

-- 1. How many different job roles exist in each department?
SELECT jobdept,
       COUNT(DISTINCT name) AS job_roles
FROM jobdepartment
GROUP BY jobdept;

-- 2. What is the average salary range per department?
select j.jobdept, avg(s.annual) as average_salary
from jobdepartment j 
join salarybonus s 
on j.job_id = s.job_id
group by j.jobdept;

-- 3. Which job roles offer the highest salary?
SELECT j.name, s.annual
FROM JobDepartment j
JOIN SalaryBonus s
ON j.Job_ID = s.Job_ID
WHERE s.annual = (SELECT MAX(annual) FROM SalaryBonus);

-- 4. Which departments have the highest total salary allocation?
select j.jobdept, sum(s.annual) as highest_total_salary
from jobdepartment j
join salarybonus s
on j.Job_ID = s.Job_ID
group by j.jobdept
order by highest_total_salary desc;

-- 3. QUALIFICATION AND SKILLS ANALYSIS
-- 1. How many employees have at least one qualification listed?
SELECT COUNT(DISTINCT emp_id) as Emp_Count
FROM qualification;

-- 2. Which positions require the most qualifications?
SELECT position, COUNT(requirements) as requirements_count
FROM qualification 
GROUP BY position
order by requirements_count desc;

-- 3. Which employees have the highest number of qualifications?
select concat(e.firstname,' ',e.lastname) as full_name, 
	   count(q.requirements) as requirements_count
from employee e
join qualification q
on e.emp_id = q.emp_id
group by e.emp_id
order by requirements_count desc;


-- 4. LEAVE AND ABSENCE PATTERNS
-- 1. Which year had the most employees taking leaves?
SELECT YEAR(date) AS leave_year,
       COUNT(emp_id) AS leave_count
FROM leaves
GROUP BY YEAR(date)
ORDER BY leave_count DESC
LIMIT 1;

-- 2. What is the average number of leave days taken by its employees per department?
SELECT jd.jobdept,
       AVG(emp_leave_count) AS avg_leave_days
FROM (
        SELECT e.emp_id,
               e.job_id,
               COUNT(l.leave_id) AS emp_leave_count
        FROM employee e
        LEFT JOIN leaves l
        ON e.emp_id = l.emp_id
        GROUP BY e.emp_id, e.job_id
     ) AS sub
JOIN JobDepartment jd
ON sub.job_id = jd.job_id
GROUP BY jd.jobdept;

-- 3. Which employees have taken the most leaves?
SELECT e.emp_ID,e.firstname,e.lastname,
       COUNT(l.leave_ID) AS count_emp_leave
FROM employee e
JOIN leaves l
ON e.emp_ID = l.emp_ID
GROUP BY e.emp_ID, e.firstname, e.lastname
ORDER BY count_emp_leave DESC;

-- 4. What is the total number of leave days taken company-wide?
select count(date) as total_leave_days from leaves;

-- 5. How do leave days correlate with payroll amounts?
SELECT e.emp_id,
       COUNT(l.leave_id) AS leave_days,
       SUM(p.total_amount) AS total_payroll
FROM employee e
LEFT JOIN leaves l
ON e.emp_id = l.emp_id
LEFT JOIN payroll p
ON e.emp_id = p.emp_id
GROUP BY e.emp_id;

-- 5. PAYROLL AND COMPENSATION ANALYSIS
-- 1. What is the total monthly payroll processed?
select year(date) as year,
	   month(date) as month,
       sum(total_amount) as total_payroll
from payroll
group by year(date),month(date)
order by year,month;

-- 2. What is the average bonus given per department?
select jd.jobdept, avg(bonus) as avg_bonus_department
from salarybonus s
left join jobdepartment jd
on jd.job_id = s.job_id
group by jd.jobdept;

-- 3. Which department receives the highest total bonuses?
select jd.jobdept, sum(bonus) as sum_bonus_department
from salarybonus s
left join jobdepartment jd
on jd.job_id = s.job_id
group by jd.jobdept
order by sum_bonus_department desc
limit 1;

-- 4. What is the average value of total_amount after considering leave deductions?
select avg(total_amount) as avg_total_amount
from payroll;


-- Subqueries
select * from employee;
select * from salarybonus;

select avg(annual) as avg_salary_company from salarybonus;
select e.emp_id,s.annual as salary 
from employee e
join salarybonus s
on e.job_id = s.job_id
where s.annual > (select avg(s.annual) from salarybonus);
select min(annual) from salarybonus;
select max(annual) from salarybonus;

SELECT e.emp_id, s.annual
FROM employee e
JOIN salarybonus s
ON e.job_id = s.job_id
WHERE s.annual > (
        SELECT AVG(annual)
        FROM salarybonus
);

select * from payroll;
select * from employee;

select e.emp_id, p.total_amount
from employee e 
join payroll p
on e.emp_id = p.emp_id
where p.total_amount > (select avg(total_amount) from payroll);

select jd.name, sb.annual as salary 
from jobdepartment jd
join salarybonus sb
on jd.job_id = sb.job_id
where sb.annual > (select min(annual) from salarybonus);

-- Find departments where the total salary is greater than the overall average department salary.
select * from jobdepartment;
select * from salarybonus;

select jd.jobdept, sum(sb.annual) as total_salary
from jobdepartment jd
join salarybonus sb
on sb.job_id = jd.job_id 
group by jd.jobdept
having sum(sb.annual)>(select avg(annual) from salarybonus);

SELECT e.emp_id, e.firstname, e.lastname
FROM employee e
WHERE e.job_id IN (
        SELECT jd.job_id
        FROM jobdepartment jd
        GROUP BY jd.jobdept
        HAVING COUNT(jd.name) > 1
);
SELECT e.emp_id, e.firstname, e.lastname
FROM employee e
WHERE e.job_id IN (
        SELECT jd.job_id
        FROM jobdepartment jd
        WHERE jd.jobdept IN (
                SELECT jobdept
                FROM jobdepartment
                GROUP BY jobdept
                HAVING COUNT(name) > 1
        )
);

select * from employee;
select * from jobdepartment;
select * from leaves;
select * from payroll;
select * from qualification;
select * from salarybonus;
-- Retrieve the minimum salary for all of the employees
select min(salary) from employee;
-- Retrieve all of the data for each employee who earns the minimum salary for all of the employees
select * from employee where salary = (select min(salary) from employee);
-- Retrieve all of the data for each employee who earns either the minimum or maximum salary for all of the employees
select * from employee where salary = (select min(salary) from employee) or salary = (select max(salary) from employee);
-- or (union only works if same number of columns and have same data types)
select * from employee where salary = (select min(salary) from employee)
union select * from employee where salary = (select max(salary) from employee);
-- or
select * from employee where salary in (select min(salary) from employee union select max(salary) from employee);
-- Retrieve the Social Security Numbers (ssn) for all employees who are either department managers or earn more than 40000
select mgrssn from department
union select ssn from employee where salary > 40000;
-- or
select ssn from employee where ssn in (select mgrssn from department) or salary > 40000;
-- CS4400: Introduction to Database Systems: Monday, September 12, 2022
-- SQL Autograding Environment (v15.1): Global Company Database (COMPLETE FOR EXAMS)
-- Version 15.1: Updates to the scoring_logic() and category_logic()

/* This is a standard preamble for most of our scripts.  The intent is to establish
a consistent environment for the database behavior. */
set global transaction isolation level serializable;
set global SQL_MODE = 'ANSI,TRADITIONAL';
set names utf8mb4;
set SQL_SAFE_UPDATES = 0;
set @thisDatabase = 'global_company';

-- -------------------------------------------------
-- ENTER YOUR QUERY SOLUTIONS STARTING AT LINE 179
-- -------------------------------------------------

drop database if exists global_company;
create database if not exists global_company;
use global_company;

-- -----------------------------------------------
-- table structures
-- -----------------------------------------------

create table employee (
  fname char(10) not null,
  lname char(20) not null,
  ssn decimal(9, 0) not null,
  bdate date not null,
  address char(30) not null,
  sex char(1) not null,
  salary decimal(5, 0) not null,
  superssn decimal(9, 0) default null,
  dno decimal(1, 0) not null,
  primary key (ssn)
) engine = innodb;

create table dependent (
  essn decimal(9, 0) not null,
  dependent_name char(10) not null,
  sex char(1) not null,
  bdate date not null,
  relationship char(30) not null,
  primary key (essn, dependent_name)
) engine = innodb;

create table department (
  dname char(20) not null,
  dnumber decimal(1, 0) not null,
  mgrssn decimal(9, 0) not null,
  mgrstartdate date not null,
  primary key (dnumber),
  unique key (dname)
) engine = innodb;

create table dept_locations (
  dnumber decimal(1, 0) not null,
  dlocation char(15) not null,
  primary key (dnumber, dlocation)
) engine = innodb;

create table project (
  pname char(20) not null,
  pnumber decimal(2, 0) not null,
  plocation char(20) not null,
  dnum decimal(1, 0) not null,
  primary key (pnumber),
  unique key (pname)
) engine = innodb;

create table works_on (
  essn decimal(9, 0) not null,
  pno decimal(2, 0) not null,
  hours decimal(5, 1) default null,
  primary key (essn, pno)
) engine = innodb;

create table fund_source (
  fsid integer not null,
  remaining integer default null,
  usage_rate integer default null,
  pnumber decimal(2, 0) default null,
  primary key (fsid)
) engine = innodb;

create table customer (
  cid varchar(100) not null,
  company varchar(200) default null,
  location char(20) default null,
  assets integer default null,
  fsid integer not null,
  primary key (cid)
) engine = innodb;

create table budget (
  dnumber decimal(1, 0) not null,
  bcode integer not null,
  balance integer default null,
  fsid integer default null,
  primary key (dnumber, bcode)
) engine = innodb;

create table remote_access (
  ssn decimal(9, 0) not null,
  ip_address varchar(39) default null,
  user_account varchar(200) default null,
  primary key (ssn),
  unique key (ip_address)
) engine = innodb;

create table time_frames (
  ssn decimal(9, 0) not null,
  start_hour integer not null,
  duration integer not null,
  primary key (ssn, start_hour, duration)
) engine = innodb;

create table in_office (
  ssn decimal(9, 0) not null,
  building varchar(200) default null,
  room varchar(200) default null,
  primary key (ssn)
) engine = innodb;

create table analysis (
  pnumber decimal(2, 0) not null,
  title text default null,
  frequency integer default null,
  quantity integer default null,
  primary key (pnumber)
) engine = innodb;

create table operations (
  pnumber decimal(2, 0) not null,
  title text default null,
  team_size integer default null,
  primary key (pnumber)
) engine = innodb;

create table operation_skills (
  pnumber decimal(2, 0) not null,
  skill_name varchar(200) not null,
  primary key (pnumber, skill_name)
) engine = innodb;

create table maintenance (
  pnumber decimal(2, 0) not null,
  primary key (pnumber)
) engine = innodb;

create table maintenance_types (
  pnumber decimal(2, 0) not null,
  remote_access enum('none', 'intranet', 'vpn', 'open') not null,
  frequency integer not null,
  cost integer not null,
  primary key (pnumber, remote_access, frequency, cost)
) engine = innodb;

create table interns_in (
  essn decimal(9, 0) not null,
  dependent_name char(10) not null,
  dnumber decimal(1, 0) not null,
  rating integer default null,
  primary key (essn, dependent_name, dnumber)
) engine = innodb;

-- Enter your queries in the area below using this format:
-- create or replace view practiceQuery<#> as
-- <your proposed query solution>;

-- Be sure to end all queries with a semi-colon (';') and make sure that
-- the <#> value matches the query value from the practice sheet

-- -------------------------------------------------
-- view structures (student created solutions)
-- PUT ALL PROPOSED QUERY SOLUTIONS BELOW THIS LINE
-- -------------------------------------------------

create or replace view practiceQuery541 as select pname, remaining, usage_rate from project as p join fund_source as fs on p.pnumber = fs.pnumber where usage_rate >= 1000 and usage_rate <= 5000;
create or replace view practiceQuery209 as select company, location, assets from customer where (location like '%Houston%' or location like '%Atlanta%') and assets > 380000;
create or replace view practiceQuery353 as select essn, count(essn) as total_dependents, max(bdate) as youngest_birthdate from dependent group by essn;
create or replace view practiceQuery664 as select p.pnumber, pname, title from project as p join analysis as a on p.pnumber = a.pnumber where quantity > 1;
create or replace view practiceQuery833 as select pnumber, (count(*) - 1) as different_types, (sum(cost) - min(cost)) as total_costs_without_minimums from maintenance_types group by pnumber;
create or replace view practiceQuery676 as select pname, pnumber, plocation, dnum from project where pnumber in (select pnumber from operation_skills group by pnumber having count(*) > 2);

-- -------------------------------------------------
-- PUT ALL PROPOSED QUERY SOLUTIONS ABOVE THIS LINE
-- -------------------------------------------------

-- The sole purpose of the following instruction is to minimize the impact of student-entered code
-- on the remainder of the autograding processes below
set @unused_variable_dont_care_about_value = 0;

-- -----------------------------------------------
-- table data
-- -----------------------------------------------

insert into employee values
('John', 'Smith', 123456789, '1965-01-09', '731 Fondren, Houston TX', 'M', 30000, 333445555, 5),
('Franklin', 'Wong', 333445555, '1955-12-08', '638 Voss, Houston TX', 'M', 40000, 888665555, 5),
('Joyce', 'English', 453453453, '1972-07-31', '5631 Rice, Houston TX', 'F', 25000, 333445555, 5),
('Ramesh', 'Narayan', 666884444, '1962-09-15', '975 Fire Oak, Humble TX', 'M', 38000, 333445555, 5),
('James', 'Borg', 888665555, '1937-11-10', '450 Stone, Houston TX', 'M', 55000, null, 1),
('Jennifer', 'Wallace', 987654321, '1941-06-20', '291 Berry, Bellaire TX', 'F', 43000, 888665555, 4),
('Ahmad', 'Jabbar', 987987987, '1969-03-29', '980 Dallas, Houston TX', 'M', 25000, 987654321, 4),
('Alicia', 'Zelaya', 999887777, '1968-01-19', '3321 Castle, Spring TX', 'F', 25000, 987654321, 4);

insert into dependent values
(123456789, 'Alice', 'F', '1988-12-30', 'Daughter'),
(123456789, 'Elizabeth', 'F', '1967-05-05', 'Spouse'),
(123456789, 'Michael', 'M', '1988-01-04', 'Son'),
(333445555, 'Alice', 'F', '1986-04-04', 'Daughter'),
(333445555, 'Joy', 'F', '1958-05-03', 'Spouse'),
(333445555, 'Theodore', 'M', '1983-10-25', 'Son'),
(987654321, 'Abner', 'M', '1942-02-28', 'Spouse');

insert into department values
('Headquarters', 1, 888665555, '1981-06-19'),
('Administration', 4, 987654321, '1995-01-01'),
('Research', 5, 333445555, '1988-05-22');

insert into dept_locations values
(1, 'Houston'),
(4, 'Stafford'),
(5, 'Bellaire'),
(5, 'Houston'),
(5, 'Sugarland');

insert into project values
('ProductX', 1, 'Bellaire', 5),
('ProductY', 2, 'Sugarland', 5),
('ProductZ', 3, 'Houston', 5),
('Computerization', 10, 'Stafford', 4),
('Reorganization', 20, 'Houston', 1),
('Newbenefits', 30, 'Stafford', 4);

insert into works_on values
(123456789, 1, 32.5),
(123456789, 2, 7.5),
(333445555, 2, 10.0),
(333445555, 3, 10.0),
(333445555, 10, 10.0),
(333445555, 20, 10.0),
(453453453, 1, 20.0),
(453453453, 2, 20.0),
(666884444, 3, 40.0),
(888665555, 20, null),
(987654321, 20, 15.0),
(987654321, 30, 20.0),
(987987987, 10, 35.0),
(987987987, 30, 5.0),
(999887777, 10, 10.0),
(999887777, 30, 30.0);

insert into fund_source values
(2, 10000, 1000, 1),
(3, 27000, 1000, 2),
(5, 31000, 2000, 2),
(7, 16000, 1000, 3),
(11, 6000, 1000, 10),
(13, 9000, 2000, 10),
(17, 61000, 5000, 10),
(23, 24000, 3000, 20),
(29, 21000, 1000, 30);

insert into customer values
('bank1', 'Second National Bank', 'Dallas', 350000, 2),
('bank2', 'Tempest Bank', 'Atlanta', 200000, 3),
('mgmt1', 'Power, Water & Copper', 'Dallas', null, 7),
('tech2', 'Cumulus Cloud Computing', null, 380000, 11),
('tech3', null, 'Houston', 850000, 13),
('bank3', 'Credit Union Universal', 'New York', 417000, 23),
('bank4', 'Anytime Anywhere Crypto', 'Houston', 619000, 29);

insert into budget values
(1, 10, 170000, 5),
(4, 6, 64000, null),
(5, 0, 516000, 17);

insert into remote_access values
(666884444, '403e:8f59:336e:d11b:0425:ed18:2f34:48a3', 'rnarayan3'),
(888665555, '26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4', 'jborg1'),
(987654321, '3208:78e4:578b:034b:c7ff:1b55:6e41:8ece', 'jwallace3');

insert into time_frames values
(666884444, 13, 9),
(987654321, 11, 4),
(987654321, 23, 5),
(888665555, 15, 4);

insert into in_office values
(123456789, 'Main', '33-C'),
(333445555, 'Main', '100'),
(453453453, 'Main', '33-C'),
(987987987, 'Computing', 'Bridge'),
(999887777, 'Research', null);

insert into analysis values
(2, 'stock market prediction', 60, 2),
(30, 'cryptocurrency correlation', 30, 1);

insert into operations values
(2, 'stock ticker collection', 2),
(10, 'drone traffic control', 4),
(20, 'cloud conversion', 5),
(30, 'crypto monitoring', 2);

insert into operation_skills values
(2, 'financial analysis'),
(2, 'data storage management'),
(2, 'data visualization'),
(10, 'drone piloting'),
(10, 'real-time operating systems'),
(10, 'wireless networking'),
(20, 'cloud computing'),
(30, 'financial analysis'),
(30, 'data storage management'),
(30, 'pattern mining'),
(30, 'data visualization');

insert into maintenance values
(1),
(2),
(10);

insert into maintenance_types values
(1, 'intranet', 4, 500),
(1, 'open', 12, 100),
(2, 'none', 1, 2000),
(2, 'intranet', 10, 200),
(2, 'vpn', 30, 100),
(10, 'vpn', 4, 400),
(10, 'open', 20, 100);

insert into interns_in values
(123456789, 'Alice', 1, 7),
(123456789, 'Alice', 4, 8),
(123456789, 'Michael', 4, 6),
(123456789, 'Michael', 5, 8),
(333445555, 'Alice', 5, 10);

-- -------------------------------------------------
-- database state management
-- -------------------------------------------------

create table magic44_database_state (
  state_id integer not null,
  state_description varchar(2000) default null,
  primary key (state_id)
) engine = innodb;

insert into magic44_database_state values
(0,'initial/original state'),
(1,'deleted department 4'),
(2,'deleted department 5'),
(3,'add new department 9'),
(4,'random value perturbations');

create table magic44_state_holds_rows (
  state_id integer not null,
  row_id varchar(100) not null,
  primary key (state_id, row_id)
) engine = innodb;

insert into magic44_state_holds_rows values
(0,'analysis_1'),
(0,'analysis_2'),
(0,'budget_1'),
(0,'budget_2'),
(0,'budget_3'),
(0,'customer_1'),
(0,'customer_2'),
(0,'customer_3'),
(0,'customer_4'),
(0,'customer_5'),
(0,'customer_6'),
(0,'customer_7'),
(0,'department_1'),
(0,'department_2'),
(0,'department_3'),
(0,'dependent_1'),
(0,'dependent_2'),
(0,'dependent_3'),
(0,'dependent_4'),
(0,'dependent_5'),
(0,'dependent_6'),
(0,'dependent_7'),
(0,'dept_locations_1'),
(0,'dept_locations_2'),
(0,'dept_locations_3'),
(0,'dept_locations_4'),
(0,'dept_locations_5'),
(0,'employee_1'),
(0,'employee_2'),
(0,'employee_3'),
(0,'employee_4'),
(0,'employee_5'),
(0,'employee_6'),
(0,'employee_7'),
(0,'employee_8'),
(0,'fund_source_1'),
(0,'fund_source_2'),
(0,'fund_source_3'),
(0,'fund_source_4'),
(0,'fund_source_5'),
(0,'fund_source_6'),
(0,'fund_source_7'),
(0,'fund_source_8'),
(0,'fund_source_9'),
(0,'in_office_1'),
(0,'in_office_2'),
(0,'in_office_3'),
(0,'in_office_4'),
(0,'in_office_5'),
(0,'interns_in_1'),
(0,'interns_in_2'),
(0,'interns_in_3'),
(0,'interns_in_4'),
(0,'interns_in_5'),
(0,'maintenance_1'),
(0,'maintenance_2'),
(0,'maintenance_3'),
(0,'maintenance_types_1'),
(0,'maintenance_types_2'),
(0,'maintenance_types_3'),
(0,'maintenance_types_4'),
(0,'maintenance_types_5'),
(0,'maintenance_types_6'),
(0,'maintenance_types_7'),
(0,'operation_skills_1'),
(0,'operation_skills_10'),
(0,'operation_skills_11'),
(0,'operation_skills_2'),
(0,'operation_skills_3'),
(0,'operation_skills_4'),
(0,'operation_skills_5'),
(0,'operation_skills_6'),
(0,'operation_skills_7'),
(0,'operation_skills_8'),
(0,'operation_skills_9'),
(0,'operations_1'),
(0,'operations_2'),
(0,'operations_3'),
(0,'operations_4'),
(0,'project_1'),
(0,'project_2'),
(0,'project_3'),
(0,'project_4'),
(0,'project_5'),
(0,'project_6'),
(0,'remote_access_1'),
(0,'remote_access_2'),
(0,'remote_access_3'),
(0,'time_frames_1'),
(0,'time_frames_2'),
(0,'time_frames_3'),
(0,'time_frames_4'),
(0,'works_on_1'),
(0,'works_on_10'),
(0,'works_on_11'),
(0,'works_on_12'),
(0,'works_on_13'),
(0,'works_on_14'),
(0,'works_on_15'),
(0,'works_on_16'),
(0,'works_on_2'),
(0,'works_on_3'),
(0,'works_on_4'),
(0,'works_on_5'),
(0,'works_on_6'),
(0,'works_on_7'),
(0,'works_on_8'),
(0,'works_on_9'),
(1,'analysis_1'),
(1,'budget_1'),
(1,'customer_1'),
(1,'customer_2'),
(1,'customer_3'),
(1,'customer_5'),
(1,'department_1'),
(1,'department_3'),
(1,'dependent_1'),
(1,'dependent_2'),
(1,'dependent_3'),
(1,'dependent_4'),
(1,'dependent_5'),
(1,'dependent_6'),
(1,'dept_locations_1'),
(1,'dept_locations_3'),
(1,'dept_locations_4'),
(1,'dept_locations_5'),
(1,'employee_1'),
(1,'employee_2'),
(1,'employee_3'),
(1,'employee_4'),
(1,'employee_5'),
(1,'fund_source_1'),
(1,'fund_source_2'),
(1,'fund_source_3'),
(1,'fund_source_4'),
(1,'fund_source_8'),
(1,'in_office_1'),
(1,'in_office_2'),
(1,'in_office_3'),
(1,'interns_in_1'),
(1,'interns_in_4'),
(1,'interns_in_5'),
(1,'maintenance_1'),
(1,'maintenance_2'),
(1,'maintenance_types_1'),
(1,'maintenance_types_2'),
(1,'maintenance_types_3'),
(1,'maintenance_types_4'),
(1,'maintenance_types_5'),
(1,'operation_skills_1'),
(1,'operation_skills_2'),
(1,'operation_skills_3'),
(1,'operation_skills_7'),
(1,'operations_1'),
(1,'operations_3'),
(1,'project_1'),
(1,'project_2'),
(1,'project_3'),
(1,'project_5'),
(1,'remote_access_1'),
(1,'remote_access_2'),
(1,'time_frames_1'),
(1,'time_frames_2'),
(1,'works_on_1'),
(1,'works_on_10'),
(1,'works_on_2'),
(1,'works_on_3'),
(1,'works_on_4'),
(1,'works_on_6'),
(1,'works_on_7'),
(1,'works_on_8'),
(1,'works_on_9'),
(2,'analysis_2'),
(2,'budget_2'),
(2,'customer_3'),
(2,'customer_4'),
(2,'customer_6'),
(2,'customer_7'),
(2,'department_1'),
(2,'department_2'),
(2,'dependent_7'),
(2,'dept_locations_1'),
(2,'dept_locations_2'),
(2,'employee_5'),
(2,'employee_6'),
(2,'employee_7'),
(2,'employee_8'),
(2,'fund_source_5'),
(2,'fund_source_6'),
(2,'fund_source_7'),
(2,'fund_source_8'),
(2,'fund_source_9'),
(2,'in_office_4'),
(2,'in_office_5'),
(2,'maintenance_3'),
(2,'maintenance_types_6'),
(2,'maintenance_types_7'),
(2,'operation_skills_10'),
(2,'operation_skills_11'),
(2,'operation_skills_4'),
(2,'operation_skills_5'),
(2,'operation_skills_6'),
(2,'operation_skills_7'),
(2,'operation_skills_8'),
(2,'operation_skills_9'),
(2,'operations_2'),
(2,'operations_3'),
(2,'operations_4'),
(2,'project_4'),
(2,'project_5'),
(2,'project_6'),
(2,'remote_access_2'),
(2,'remote_access_3'),
(2,'time_frames_2'),
(2,'time_frames_3'),
(2,'time_frames_4'),
(2,'works_on_10'),
(2,'works_on_11'),
(2,'works_on_12'),
(2,'works_on_13'),
(2,'works_on_14'),
(2,'works_on_15'),
(2,'works_on_16'),
(3,'analysis_1'),
(3,'analysis_2'),
(3,'budget_1'),
(3,'budget_2'),
(3,'budget_3'),
(3,'budget_5'),
(3,'customer_1'),
(3,'customer_10'),
(3,'customer_2'),
(3,'customer_3'),
(3,'customer_4'),
(3,'customer_5'),
(3,'customer_6'),
(3,'customer_7'),
(3,'department_1'),
(3,'department_2'),
(3,'department_3'),
(3,'department_4'),
(3,'dependent_1'),
(3,'dependent_10'),
(3,'dependent_2'),
(3,'dependent_3'),
(3,'dependent_4'),
(3,'dependent_5'),
(3,'dependent_6'),
(3,'dependent_7'),
(3,'dependent_9'),
(3,'dept_location_6'),
(3,'dept_location_7'),
(3,'dept_locations_1'),
(3,'dept_locations_2'),
(3,'dept_locations_3'),
(3,'dept_locations_4'),
(3,'dept_locations_5'),
(3,'employee_1'),
(3,'employee_10'),
(3,'employee_11'),
(3,'employee_12'),
(3,'employee_13'),
(3,'employee_2'),
(3,'employee_3'),
(3,'employee_4'),
(3,'employee_5'),
(3,'employee_6'),
(3,'employee_7'),
(3,'employee_8'),
(3,'employee_9'),
(3,'fund_source_1'),
(3,'fund_source_2'),
(3,'fund_source_20'),
(3,'fund_source_21'),
(3,'fund_source_3'),
(3,'fund_source_4'),
(3,'fund_source_5'),
(3,'fund_source_6'),
(3,'fund_source_7'),
(3,'fund_source_8'),
(3,'fund_source_9'),
(3,'in_office_1'),
(3,'in_office_2'),
(3,'in_office_3'),
(3,'in_office_4'),
(3,'in_office_5'),
(3,'in_office_6'),
(3,'interns_in_1'),
(3,'interns_in_10'),
(3,'interns_in_2'),
(3,'interns_in_3'),
(3,'interns_in_4'),
(3,'interns_in_5'),
(3,'interns_in_9'),
(3,'maintenance_1'),
(3,'maintenance_2'),
(3,'maintenance_3'),
(3,'maintenance_5'),
(3,'maintenance_types_1'),
(3,'maintenance_types_10'),
(3,'maintenance_types_2'),
(3,'maintenance_types_3'),
(3,'maintenance_types_4'),
(3,'maintenance_types_5'),
(3,'maintenance_types_6'),
(3,'maintenance_types_7'),
(3,'maintenance_types_9'),
(3,'operation_skills_1'),
(3,'operation_skills_10'),
(3,'operation_skills_11'),
(3,'operation_skills_2'),
(3,'operation_skills_22'),
(3,'operation_skills_3'),
(3,'operation_skills_4'),
(3,'operation_skills_5'),
(3,'operation_skills_6'),
(3,'operation_skills_7'),
(3,'operation_skills_8'),
(3,'operation_skills_9'),
(3,'operations_1'),
(3,'operations_2'),
(3,'operations_3'),
(3,'operations_4'),
(3,'operations_9'),
(3,'project_1'),
(3,'project_12'),
(3,'project_2'),
(3,'project_3'),
(3,'project_4'),
(3,'project_5'),
(3,'project_6'),
(3,'remote_access_1'),
(3,'remote_access_2'),
(3,'remote_access_3'),
(3,'remote_access_5'),
(3,'remote_access_6'),
(3,'time_frames_1'),
(3,'time_frames_10'),
(3,'time_frames_11'),
(3,'time_frames_2'),
(3,'time_frames_3'),
(3,'time_frames_4'),
(3,'time_frames_9'),
(3,'works_on_1'),
(3,'works_on_10'),
(3,'works_on_11'),
(3,'works_on_12'),
(3,'works_on_13'),
(3,'works_on_14'),
(3,'works_on_15'),
(3,'works_on_16'),
(3,'works_on_2'),
(3,'works_on_3'),
(3,'works_on_36'),
(3,'works_on_37'),
(3,'works_on_38'),
(3,'works_on_4'),
(3,'works_on_5'),
(3,'works_on_6'),
(3,'works_on_7'),
(3,'works_on_8'),
(3,'works_on_9'),
(4,'analysis_1'),
(4,'analysis_2'),
(4,'budget_6'),
(4,'budget_7'),
(4,'budget_8'),
(4,'customer_11'),
(4,'customer_12'),
(4,'customer_13'),
(4,'customer_14'),
(4,'customer_15'),
(4,'customer_3'),
(4,'customer_5'),
(4,'department_1'),
(4,'department_2'),
(4,'department_3'),
(4,'dependent_1'),
(4,'dependent_2'),
(4,'dependent_3'),
(4,'dependent_4'),
(4,'dependent_5'),
(4,'dependent_6'),
(4,'dependent_7'),
(4,'dept_locations_1'),
(4,'dept_locations_2'),
(4,'dept_locations_3'),
(4,'dept_locations_4'),
(4,'dept_locations_5'),
(4,'employee_16'),
(4,'employee_17'),
(4,'employee_18'),
(4,'employee_19'),
(4,'employee_20'),
(4,'employee_3'),
(4,'employee_4'),
(4,'employee_5'),
(4,'fund_source_23'),
(4,'fund_source_24'),
(4,'fund_source_25'),
(4,'fund_source_26'),
(4,'fund_source_27'),
(4,'fund_source_28'),
(4,'fund_source_29'),
(4,'fund_source_30'),
(4,'fund_source_31'),
(4,'in_office_1'),
(4,'in_office_2'),
(4,'in_office_3'),
(4,'in_office_4'),
(4,'in_office_5'),
(4,'interns_in_12'),
(4,'interns_in_13'),
(4,'interns_in_14'),
(4,'interns_in_2'),
(4,'interns_in_4'),
(4,'maintenance_1'),
(4,'maintenance_2'),
(4,'maintenance_3'),
(4,'maintenance_types_12'),
(4,'maintenance_types_13'),
(4,'maintenance_types_14'),
(4,'maintenance_types_15'),
(4,'maintenance_types_16'),
(4,'maintenance_types_3'),
(4,'maintenance_types_6'),
(4,'operation_skills_1'),
(4,'operation_skills_10'),
(4,'operation_skills_11'),
(4,'operation_skills_2'),
(4,'operation_skills_3'),
(4,'operation_skills_4'),
(4,'operation_skills_5'),
(4,'operation_skills_6'),
(4,'operation_skills_7'),
(4,'operation_skills_8'),
(4,'operation_skills_9'),
(4,'operations_1'),
(4,'operations_2'),
(4,'operations_3'),
(4,'operations_4'),
(4,'project_1'),
(4,'project_2'),
(4,'project_3'),
(4,'project_4'),
(4,'project_5'),
(4,'project_6'),
(4,'remote_access_1'),
(4,'remote_access_2'),
(4,'remote_access_3'),
(4,'time_frames_1'),
(4,'time_frames_2'),
(4,'time_frames_3'),
(4,'time_frames_4'),
(4,'works_on_10'),
(4,'works_on_14'),
(4,'works_on_15'),
(4,'works_on_39'),
(4,'works_on_40'),
(4,'works_on_41'),
(4,'works_on_42'),
(4,'works_on_43'),
(4,'works_on_44'),
(4,'works_on_45'),
(4,'works_on_46'),
(4,'works_on_47'),
(4,'works_on_48'),
(4,'works_on_49'),
(4,'works_on_50'),
(4,'works_on_6');

create table magic44_employee_datastore (
  fname char(10) not null,
  lname char(20) not null,
  ssn decimal(9, 0) not null,
  bdate date not null,
  address char(30) not null,
  sex char(1) not null,
  salary decimal(5, 0) not null,
  superssn decimal(9, 0) default null,
  dno decimal(1, 0) not null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_employee_datastore values
('John','Smith',123456789,'1965-01-09','731 Fondren, Houston TX','M',30000,333445555,5,'employee_1',1),
('Franklin','Wong',333445555,'1955-12-08','638 Voss, Houston TX','M',40000,888665555,5,'employee_2',2),
('Joyce','English',453453453,'1972-07-31','5631 Rice, Houston TX','F',25000,333445555,5,'employee_3',3),
('Ramesh','Narayan',666884444,'1962-09-15','975 Fire Oak, Humble TX','M',38000,333445555,5,'employee_4',4),
('James','Borg',888665555,'1937-11-10','450 Stone, Houston TX','M',55000,null,1,'employee_5',5),
('Jennifer','Wallace',987654321,'1941-06-20','291 Berry, Bellaire TX','F',43000,888665555,4,'employee_6',6),
('Ahmad','Jabbar',987987987,'1969-03-29','980 Dallas, Houston TX','M',25000,987654321,4,'employee_7',7),
('Alicia','Zelaya',999887777,'1968-01-19','3321 Castle, Spring TX','F',25000,987654321,4,'employee_8',8),
('Camila','Jackson',163479608,'1975-04-20','3830 Stellar Fruit, Tulsa OK','F',37000,235711131,9,'employee_9',9),
('Hector','Cuevas',235711131,'1970-11-06','107 Five Finger Way, Dallas TX','M',31000,888665555,9,'employee_10',10),
('Heike','Weiss',378990405,'1966-11-13','219 Zoo Palast, Norman OK','F',41000,235711131,9,'employee_11',11),
('Hiroto','Watanabe',510176317,'1961-11-17','606 Spring Tail, Houston TX','M',38000,235711131,9,'employee_12',12),
('Alicia','Smith',701294005,'1967-03-19','2 Teleport, Dallas TX','F',51000,235711131,9,'employee_13',13),
('John','Smith',123456789,'1965-01-09','731 Fondren, Houston TX','M',36000,333445555,5,'employee_16',16),
('Franklin','Wong',333445555,'1955-12-08','638 Voss, Houston TX','M',37000,888665555,5,'employee_17',17),
('Jennifer','Wallace',987654321,'1941-06-20','291 Berry, Bellaire TX','F',46000,888665555,4,'employee_18',18),
('Ahmad','Jabbar',987987987,'1969-03-29','980 Dallas, Houston TX','M',34000,987654321,4,'employee_19',19),
('Alicia','Zelaya',999887777,'1968-01-19','3321 Castle, Spring TX','F',31000,987654321,4,'employee_20',20);

create table magic44_dependent_datastore (
  essn decimal(9, 0) not null,
  dependent_name char(10) not null,
  sex char(1) not null,
  bdate date not null,
  relationship char(30) not null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_dependent_datastore values
(123456789,'Alice','F','1988-12-30','Daughter','dependent_1',1),
(123456789,'Elizabeth','F','1967-05-05','Spouse','dependent_2',2),
(123456789,'Michael','M','1988-01-04','Son','dependent_3',3),
(333445555,'Alice','F','1986-04-04','Daughter','dependent_4',4),
(333445555,'Joy','F','1958-05-03','Spouse','dependent_5',5),
(333445555,'Theodore','M','1983-10-25','Son','dependent_6',6),
(987654321,'Abner','M','1942-02-28','Spouse','dependent_7',7),
(999887777,'Aurora','F','2010-01-01','Daughter','dependent_8',8),
(378990405,'Ariel','M','1989-05-25','Son','dependent_9',9),
(378990405,'Florence','F','1966-01-25','Spouse','dependent_10',10);

create table magic44_department_datastore (
  dname char(20) not null,
  dnumber decimal(1, 0) not null,
  mgrssn decimal(9, 0) not null,
  mgrstartdate date not null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_department_datastore values
('Headquarters',1,888665555,'1981-06-19','department_1',1),
('Administration',4,987654321,'1995-01-01','department_2',2),
('Research',5,333445555,'1988-05-22','department_3',3),
('Reverse Engineering',9,235711131,'2002-06-22','department_4',4);

create table magic44_dept_locations_datastore (
  dnumber decimal(1, 0) not null,
  dlocation char(15) not null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_dept_locations_datastore values
(1,'Houston','dept_locations_1',1),
(4,'Stafford','dept_locations_2',2),
(5,'Bellaire','dept_locations_3',3),
(5,'Houston','dept_locations_4',4),
(5,'Sugarland','dept_locations_5',5),
(9,'Dallas','dept_location_6',6),
(9,'Sugarland','dept_location_7',7);

create table magic44_project_datastore (
  pname char(20) not null,
  pnumber decimal(2, 0) not null,
  plocation char(20) not null,
  dnum decimal(1, 0) not null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_project_datastore values
('ProductX',1,'Bellaire',5,'project_1',1),
('ProductY',2,'Sugarland',5,'project_2',2),
('ProductZ',3,'Houston',5,'project_3',3),
('Computerization',10,'Stafford',4,'project_4',4),
('Reorganization',20,'Houston',1,'project_5',5),
('Newbenefits',30,'Stafford',4,'project_6',6),
('Special',41,'Stafford',4,'project_8',8),
('Community',43,'Amarillo',5,'project_9',9),
('WrongPlace',55,'Bellaire',4,'project_10',10),
('WrongDept',66,'Amarillo',1,'project_11',11),
('Hindsight',55,'Dallas',9,'project_12',12);

create table magic44_works_on_datastore (
  essn decimal(9, 0) not null,
  pno decimal(2, 0) not null,
  hours decimal(5, 1) default null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_works_on_datastore values
(123456789,1,32.5,'works_on_1',1),
(123456789,2,7.5,'works_on_2',2),
(333445555,2,10.0,'works_on_3',3),
(333445555,3,10.0,'works_on_4',4),
(333445555,10,10.0,'works_on_5',5),
(333445555,20,10.0,'works_on_6',6),
(453453453,1,20.0,'works_on_7',7),
(453453453,2,20.0,'works_on_8',8),
(666884444,3,40.0,'works_on_9',9),
(888665555,20,null,'works_on_10',10),
(987654321,20,15.0,'works_on_11',11),
(987654321,30,20.0,'works_on_12',12),
(987987987,10,35.0,'works_on_13',13),
(987987987,30,5.0,'works_on_14',14),
(999887777,10,10.0,'works_on_15',15),
(999887777,30,30.0,'works_on_16',16),
(123456789,41,99.0,'works_on_32',32),
(333445555,41,99.0,'works_on_33',33),
(333445555,43,99.0,'works_on_34',34),
(987654321,41,99.0,'works_on_35',35),
(163479608,55,35.0,'works_on_36',36),
(235711131,55,10.0,'works_on_37',37),
(701294005,55,20.0,'works_on_38',38),
(123456789,1,44.5,'works_on_39',39),
(123456789,2,9.0,'works_on_40',40),
(333445555,2,11.5,'works_on_41',41),
(333445555,3,14.5,'works_on_42',42),
(333445555,10,13.0,'works_on_43',43),
(453453453,1,30.5,'works_on_44',44),
(453453453,2,27.5,'works_on_45',45),
(666884444,3,49.0,'works_on_46',46),
(987654321,20,27.0,'works_on_47',47),
(987654321,30,24.5,'works_on_48',48),
(987987987,10,41.0,'works_on_49',49),
(999887777,30,31.5,'works_on_50',50);

create table magic44_fund_source_datastore (
  fsid integer not null,
  remaining integer default null,
  usage_rate integer default null,
  pnumber decimal(2, 0) default null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_fund_source_datastore values
(2,10000,1000,1,'fund_source_1',1),
(3,27000,1000,2,'fund_source_2',2),
(5,31000,2000,2,'fund_source_3',3),
(7,16000,1000,3,'fund_source_4',4),
(11,6000,1000,10,'fund_source_5',5),
(13,9000,2000,10,'fund_source_6',6),
(17,61000,5000,10,'fund_source_7',7),
(23,24000,3000,20,'fund_source_8',8),
(29,21000,1000,30,'fund_source_9',9),
(31,6999,500,1,'fund_source_16',16),
(37,7000,500,1,'fund_source_17',17),
(41,7000,500,1,'fund_source_18',18),
(43,23400,1500,3,'fund_source_19',19),
(31,66000,3000,55,'fund_source_20',20),
(37,29000,1000,55,'fund_source_21',21),
(2,6000,1000,1,'fund_source_23',23),
(3,19000,1000,2,'fund_source_24',24),
(5,29000,2000,2,'fund_source_25',25),
(7,12000,1000,3,'fund_source_26',26),
(11,0,1000,10,'fund_source_27',27),
(13,3000,2000,10,'fund_source_28',28),
(17,59000,5000,10,'fund_source_29',29),
(23,25000,3000,20,'fund_source_30',30),
(29,20000,1000,30,'fund_source_31',31);

create table magic44_customer_datastore (
  cid varchar(100) not null,
  company varchar(200) default null,
  location char(20) default null,
  assets integer default null,
  fsid integer not null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_customer_datastore values
('bank1','Second National Bank','Dallas',350000,2,'customer_1',1),
('bank2','Tempest Bank','Atlanta',200000,3,'customer_2',2),
('bank3','Credit Union Universal','New York',417000,23,'customer_3',3),
('bank4','Anytime Anywhere Crypto','Houston',619000,29,'customer_4',4),
('mgmt1','Power, Water & Copper','Dallas',null,7,'customer_5',5),
('tech2','Cumulus Cloud Computing',null,380000,11,'customer_6',6),
('tech3',null,'Houston',850000,13,'customer_7',7),
('ebank1','Fourth National Bank','Miami',600000,2,'customer_8',8),
('ebank2','Third National Bank','Dallas',500000,2,'customer_9',9),
('mgmt2','Shell Oil & Gas','Lubbock',415000,37,'customer_10',10),
('bank1','Second National Bank','Dallas',360000,2,'customer_11',11),
('bank2','Tempest Bank','Atlanta',220000,3,'customer_12',12),
('bank4','Anytime Anywhere Crypto','Houston',649000,29,'customer_13',13),
('tech2','Cumulus Cloud Computing',null,370000,11,'customer_14',14),
('tech3',null,'Houston',840000,13,'customer_15',15);

create table magic44_budget_datastore (
  dnumber decimal(1, 0) not null,
  bcode integer not null,
  balance integer default null,
  fsid integer default null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_budget_datastore values
(1,10,170000,5,'budget_1',1),
(4,6,64000,null,'budget_2',2),
(5,0,516000,17,'budget_3',3),
(4,99,164000,43,'budget_4',4),
(9,5,100000,31,'budget_5',5),
(1,10,160000,5,'budget_6',6),
(4,6,74000,null,'budget_7',7),
(5,0,506000,17,'budget_8',8);

create table magic44_remote_access_datastore (
  ssn decimal(9, 0) not null,
  ip_address varchar(39) default null,
  user_account varchar(200) default null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_remote_access_datastore values
(666884444,'403e:8f59:336e:d11b:0425:ed18:2f34:48a3','rnarayan3','remote_access_1',1),
(888665555,'26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4','jborg1','remote_access_2',2),
(987654321,'3208:78e4:578b:034b:c7ff:1b55:6e41:8ece','jwallace3','remote_access_3',3),
(987654321,'3208:78e4:578b:034b:c7ee:1b55:6e41:8ecf','jwallace3','remote_access_4',4),
(378990405,'27ad:3301:bc3f:0002:0004:0015:41fe:3e3a','hweiss10','remote_access_5',5),
(701294005,'403e:4186:578b:0002:0425:4b03:6e41:3e3a','asmith26','remote_access_6',6);

create table magic44_time_frames_datastore (
  ssn decimal(9, 0) not null,
  start_hour integer not null,
  duration integer not null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_time_frames_datastore values
(666884444,13,9,'time_frames_1',1),
(888665555,15,4,'time_frames_2',2),
(987654321,11,4,'time_frames_3',3),
(987654321,23,5,'time_frames_4',4),
(987654321,6,3,'time_frames_8',8),
(378990405,20,8,'time_frames_9',9),
(701294005,5,10,'time_frames_10',10),
(701294005,23,2,'time_frames_11',11);

create table magic44_in_office_datastore (
  ssn decimal(9, 0) not null,
  building varchar(200) default null,
  room varchar(200) default null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_in_office_datastore values
(123456789,'Main','33-C','in_office_1',1),
(333445555,'Main','100','in_office_2',2),
(453453453,'Main','33-C','in_office_3',3),
(987987987,'Computing','Bridge','in_office_4',4),
(999887777,'Research',null,'in_office_5',5),
(235711131,'Main','100','in_office_6',6);

create table magic44_analysis_datastore (
  pnumber decimal(2, 0) not null,
  title text default null,
  frequency integer default null,
  quantity integer default null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_analysis_datastore values
(2,'stock market prediction',60,2,'analysis_1',1),
(30,'cryptocurrency correlation',30,1,'analysis_2',2);

create table magic44_operations_datastore (
  pnumber decimal(2, 0) not null,
  title text default null,
  team_size integer default null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_operations_datastore values
(2,'stock ticker collection',2,'operations_1',1),
(10,'drone traffic control',4,'operations_2',2),
(20,'cloud conversion',5,'operations_3',3),
(30,'crypto monitoring',2,'operations_4',4),
(1,'foreign language translation',31,'operations_8',8),
(55,'dataflow graph analysis',6,'operations_9',9);

create table magic44_operation_skills_datastore (
  pnumber decimal(2, 0) not null,
  skill_name varchar(200) not null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_operation_skills_datastore values
(2,'data storage management','operation_skills_1',1),
(2,'data visualization','operation_skills_2',2),
(2,'financial analysis','operation_skills_3',3),
(10,'drone piloting','operation_skills_4',4),
(10,'real-time operating systems','operation_skills_5',5),
(10,'wireless networking','operation_skills_6',6),
(20,'cloud computing','operation_skills_7',7),
(30,'data storage management','operation_skills_8',8),
(30,'data visualization','operation_skills_9',9),
(30,'financial analysis','operation_skills_10',10),
(30,'pattern mining','operation_skills_11',11),
(2,'cloud computing','operation_skills_16',16),
(2,'deep-space astronomical data','operation_skills_17',17),
(2,'no-code automated data correlation','operation_skills_18',18),
(2,'non-relational database','operation_skills_19',19),
(20,'scalable quantum computing','operation_skills_20',20),
(20,'scalable virtual reality','operation_skills_21',21),
(55,'dataflow graph analysis','operation_skills_22',22);

create table magic44_maintenance_datastore (
  pnumber decimal(2, 0) not null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_maintenance_datastore values
(1,'maintenance_1',1),
(2,'maintenance_2',2),
(10,'maintenance_3',3),
(30,'maintenance_4',4),
(55,'maintenance_5',5);

create table magic44_maintenance_types_datastore (
  pnumber decimal(2, 0) not null,
  remote_access enum('none', 'intranet', 'vpn', 'open') not null,
  frequency integer not null,
  cost integer not null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_maintenance_types_datastore values
(1,'intranet',4,500,'maintenance_types_1',1),
(1,'open',12,100,'maintenance_types_2',2),
(2,'none',1,2000,'maintenance_types_3',3),
(2,'intranet',10,200,'maintenance_types_4',4),
(2,'vpn',30,100,'maintenance_types_5',5),
(10,'vpn',4,400,'maintenance_types_6',6),
(10,'open',20,100,'maintenance_types_7',7),
(10,'intranet',4,50,'maintenance_types_8',8),
(55,'intranet',15,600,'maintenance_types_9',9),
(55,'vpn',2,2000,'maintenance_types_10',10),
(1,'intranet',4,700,'maintenance_types_12',12),
(1,'open',12,200,'maintenance_types_13',13),
(2,'intranet',10,300,'maintenance_types_14',14),
(2,'vpn',30,200,'maintenance_types_15',15),
(10,'open',20,300,'maintenance_types_16',16);

create table magic44_interns_in_datastore (
  essn decimal(9, 0) not null,
  dependent_name char(10) not null,
  dnumber decimal(1, 0) not null,
  rating integer default null,
  row_id varchar(100) default null,
  auto_id integer not null auto_increment,
  primary key (auto_id)
) engine = innodb;

insert into magic44_interns_in_datastore values
(123456789,'Alice',1,7,'interns_in_1',1),
(123456789,'Alice',4,8,'interns_in_2',2),
(123456789,'Michael',4,6,'interns_in_3',3),
(123456789,'Michael',5,8,'interns_in_4',4),
(333445555,'Alice',5,10,'interns_in_5',5),
(999887777,'Aurora',4,9,'interns_in_8',8),
(378990405,'Ariel',5,8,'interns_in_9',9),
(378990405,'Ariel',9,8,'interns_in_10',10),
(123456789,'Alice',1,6,'interns_in_12',12),
(123456789,'Michael',4,5,'interns_in_13',13),
(333445555,'Alice',5,8,'interns_in_14',14);

-- -------------------------------------------------
-- allow controlled changes to the database state
-- -------------------------------------------------

drop procedure if exists magic44_set_database_state;
delimiter //
create procedure magic44_set_database_state (in requestedState integer)
begin
	-- Purge and then reload all of the database rows back into the tables.
    -- Ensure that the data is deleted in reverse order with respect to the
    -- foreign key dependencies (i.e., from children up to parents).
	delete from interns_in;
	delete from maintenance_types;
	delete from maintenance;
	delete from operation_skills;
	delete from operations;
	delete from analysis;
	delete from in_office;
	delete from time_frames;
	delete from remote_access;
	delete from customer;
	delete from budget;
	delete from fund_source;
	delete from dept_locations;
	delete from works_on;
	delete from dependent;
	delete from project;
	delete from department;
	delete from employee;
    
    -- Check the validity of the requested state
    if exists(select * from magic44_state_holds_rows where state_id = requestedState) then
		set @trueState = requestedState;
	else
		set @trueState = 0;
	end if;

    -- Ensure that the data is inserted in order with respect to the foreign
    -- key dependencies (i.e., from parents down to children)
    insert into employee (select fname, lname, ssn, bdate, address, sex, salary,
		superssn, dno from magic44_employee_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
	insert into dependent (select essn, dependent_name, sex, bdate, relationship
		from magic44_dependent_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
	insert into department (select dname, dnumber, mgrssn, mgrstartdate
		from magic44_department_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
	insert into dept_locations (select dnumber, dlocation
		from magic44_dept_locations_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
	insert into project (select pname, pnumber, plocation, dnum
		from magic44_project_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
	insert into works_on (select essn, pno, hours
		from magic44_works_on_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
	insert into fund_source (select fsid, remaining, usage_rate, pnumber
		from magic44_fund_source_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
	insert into customer (select cid, company, location, assets, fsid
		from magic44_customer_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));        
	insert into budget (select dnumber, bcode, balance, fsid
		from magic44_budget_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
	insert into remote_access (select ssn, ip_address, user_account
		from magic44_remote_access_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
	insert into time_frames (select ssn, start_hour, duration
		from magic44_time_frames_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));        
	insert into in_office (select ssn, building, room
		from magic44_in_office_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
	insert into analysis (select pnumber, title, frequency, quantity
		from magic44_analysis_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));        
	insert into operations (select pnumber, title, team_size
		from magic44_operations_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));        
	insert into operation_skills (select pnumber, skill_name
		from magic44_operation_skills_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
	insert into maintenance (select pnumber
		from magic44_maintenance_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
	insert into maintenance_types (select pnumber, remote_access, frequency, cost
		from magic44_maintenance_types_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
	insert into interns_in (select essn, dependent_name, dnumber, rating
		from magic44_interns_in_datastore where row_id in
        (select row_id from magic44_state_holds_rows where state_id = @trueState));
end //
delimiter ;

-- -------------------------------------------------
-- expected answers for autograding comparisons
-- -------------------------------------------------

-- These tables are used to store the answers and test results.  The answers are generated by executing
-- the test script against our reference solution.  The test results are collected by running the test
-- script against your submission in order to compare the results.

-- the results from magic44_data_capture the are transferred into the magic44_test_results table
drop table if exists magic44_test_results;
create table magic44_test_results (
	state_id integer not null,
    query_id integer,
	row_hash varchar(2000) not null
);

-- the answers generated from the reference solution are loaded below
drop table if exists magic44_expected_results;
create table magic44_expected_results (
	state_id integer not null,
    query_id integer,
	row_hash varchar(2000) not null
);

insert into magic44_expected_results values
(0,200,'result#set#exists############'),
(0,209,'result#set#exists############'),
(0,227,'result#set#exists############'),
(0,256,'result#set#exists############'),
(0,263,'result#set#exists############'),
(0,290,'result#set#exists############'),
(0,291,'result#set#exists############'),
(0,301,'result#set#exists############'),
(0,310,'result#set#exists############'),
(0,350,'result#set#exists############'),
(0,353,'result#set#exists############'),
(0,355,'result#set#exists############'),
(0,361,'result#set#exists############'),
(0,366,'result#set#exists############'),
(0,409,'result#set#exists############'),
(0,414,'result#set#exists############'),
(0,419,'result#set#exists############'),
(0,441,'result#set#exists############'),
(0,500,'result#set#exists############'),
(0,515,'result#set#exists############'),
(0,541,'result#set#exists############'),
(0,544,'result#set#exists############'),
(0,547,'result#set#exists############'),
(0,568,'result#set#exists############'),
(0,574,'result#set#exists############'),
(0,605,'result#set#exists############'),
(0,616,'result#set#exists############'),
(0,622,'result#set#exists############'),
(0,646,'result#set#exists############'),
(0,647,'result#set#exists############'),
(0,650,'result#set#exists############'),
(0,664,'result#set#exists############'),
(0,676,'result#set#exists############'),
(0,683,'result#set#exists############'),
(0,689,'result#set#exists############'),
(0,701,'result#set#exists############'),
(0,710,'result#set#exists############'),
(0,717,'result#set#exists############'),
(0,733,'result#set#exists############'),
(0,738,'result#set#exists############'),
(0,758,'result#set#exists############'),
(0,771,'result#set#exists############'),
(0,783,'result#set#exists############'),
(0,800,'result#set#exists############'),
(0,805,'result#set#exists############'),
(0,813,'result#set#exists############'),
(0,816,'result#set#exists############'),
(0,826,'result#set#exists############'),
(0,833,'result#set#exists############'),
(0,857,'result#set#exists############'),
(1,200,'result#set#exists############'),
(1,209,'result#set#exists############'),
(1,227,'result#set#exists############'),
(1,256,'result#set#exists############'),
(1,263,'result#set#exists############'),
(1,290,'result#set#exists############'),
(1,291,'result#set#exists############'),
(1,301,'result#set#exists############'),
(1,310,'result#set#exists############'),
(1,350,'result#set#exists############'),
(1,353,'result#set#exists############'),
(1,355,'result#set#exists############'),
(1,361,'result#set#exists############'),
(1,366,'result#set#exists############'),
(1,409,'result#set#exists############'),
(1,414,'result#set#exists############'),
(1,419,'result#set#exists############'),
(1,441,'result#set#exists############'),
(1,500,'result#set#exists############'),
(1,515,'result#set#exists############'),
(1,541,'result#set#exists############'),
(1,544,'result#set#exists############'),
(1,547,'result#set#exists############'),
(1,568,'result#set#exists############'),
(1,574,'result#set#exists############'),
(1,605,'result#set#exists############'),
(1,616,'result#set#exists############'),
(1,622,'result#set#exists############'),
(1,646,'result#set#exists############'),
(1,647,'result#set#exists############'),
(1,650,'result#set#exists############'),
(1,664,'result#set#exists############'),
(1,676,'result#set#exists############'),
(1,683,'result#set#exists############'),
(1,689,'result#set#exists############'),
(1,701,'result#set#exists############'),
(1,710,'result#set#exists############'),
(1,717,'result#set#exists############'),
(1,733,'result#set#exists############'),
(1,738,'result#set#exists############'),
(1,758,'result#set#exists############'),
(1,771,'result#set#exists############'),
(1,783,'result#set#exists############'),
(1,800,'result#set#exists############'),
(1,805,'result#set#exists############'),
(1,813,'result#set#exists############'),
(1,816,'result#set#exists############'),
(1,826,'result#set#exists############'),
(1,833,'result#set#exists############'),
(1,857,'result#set#exists############'),
(2,200,'result#set#exists############'),
(2,209,'result#set#exists############'),
(2,227,'result#set#exists############'),
(2,256,'result#set#exists############'),
(2,263,'result#set#exists############'),
(2,290,'result#set#exists############'),
(2,291,'result#set#exists############'),
(2,301,'result#set#exists############'),
(2,310,'result#set#exists############'),
(2,350,'result#set#exists############'),
(2,353,'result#set#exists############'),
(2,355,'result#set#exists############'),
(2,361,'result#set#exists############'),
(2,366,'result#set#exists############'),
(2,409,'result#set#exists############'),
(2,414,'result#set#exists############'),
(2,419,'result#set#exists############'),
(2,441,'result#set#exists############'),
(2,500,'result#set#exists############'),
(2,515,'result#set#exists############'),
(2,541,'result#set#exists############'),
(2,544,'result#set#exists############'),
(2,547,'result#set#exists############'),
(2,568,'result#set#exists############'),
(2,574,'result#set#exists############'),
(2,605,'result#set#exists############'),
(2,616,'result#set#exists############'),
(2,622,'result#set#exists############'),
(2,646,'result#set#exists############'),
(2,647,'result#set#exists############'),
(2,650,'result#set#exists############'),
(2,664,'result#set#exists############'),
(2,676,'result#set#exists############'),
(2,683,'result#set#exists############'),
(2,689,'result#set#exists############'),
(2,701,'result#set#exists############'),
(2,710,'result#set#exists############'),
(2,717,'result#set#exists############'),
(2,733,'result#set#exists############'),
(2,738,'result#set#exists############'),
(2,758,'result#set#exists############'),
(2,771,'result#set#exists############'),
(2,783,'result#set#exists############'),
(2,800,'result#set#exists############'),
(2,805,'result#set#exists############'),
(2,813,'result#set#exists############'),
(2,816,'result#set#exists############'),
(2,826,'result#set#exists############'),
(2,833,'result#set#exists############'),
(2,857,'result#set#exists############'),
(3,200,'result#set#exists############'),
(3,209,'result#set#exists############'),
(3,227,'result#set#exists############'),
(3,256,'result#set#exists############'),
(3,263,'result#set#exists############'),
(3,290,'result#set#exists############'),
(3,291,'result#set#exists############'),
(3,301,'result#set#exists############'),
(3,310,'result#set#exists############'),
(3,350,'result#set#exists############'),
(3,353,'result#set#exists############'),
(3,355,'result#set#exists############'),
(3,361,'result#set#exists############'),
(3,366,'result#set#exists############'),
(3,409,'result#set#exists############'),
(3,414,'result#set#exists############'),
(3,419,'result#set#exists############'),
(3,441,'result#set#exists############'),
(3,500,'result#set#exists############'),
(3,515,'result#set#exists############'),
(3,541,'result#set#exists############'),
(3,544,'result#set#exists############'),
(3,547,'result#set#exists############'),
(3,568,'result#set#exists############'),
(3,574,'result#set#exists############'),
(3,605,'result#set#exists############'),
(3,616,'result#set#exists############'),
(3,622,'result#set#exists############'),
(3,646,'result#set#exists############'),
(3,647,'result#set#exists############'),
(3,650,'result#set#exists############'),
(3,664,'result#set#exists############'),
(3,676,'result#set#exists############'),
(3,683,'result#set#exists############'),
(3,689,'result#set#exists############'),
(3,701,'result#set#exists############'),
(3,710,'result#set#exists############'),
(3,717,'result#set#exists############'),
(3,733,'result#set#exists############'),
(3,738,'result#set#exists############'),
(3,758,'result#set#exists############'),
(3,771,'result#set#exists############'),
(3,783,'result#set#exists############'),
(3,800,'result#set#exists############'),
(3,805,'result#set#exists############'),
(3,813,'result#set#exists############'),
(3,816,'result#set#exists############'),
(3,826,'result#set#exists############'),
(3,833,'result#set#exists############'),
(3,857,'result#set#exists############'),
(4,200,'result#set#exists############'),
(4,209,'result#set#exists############'),
(4,227,'result#set#exists############'),
(4,256,'result#set#exists############'),
(4,263,'result#set#exists############'),
(4,290,'result#set#exists############'),
(4,291,'result#set#exists############'),
(4,301,'result#set#exists############'),
(4,310,'result#set#exists############'),
(4,350,'result#set#exists############'),
(4,353,'result#set#exists############'),
(4,355,'result#set#exists############'),
(4,361,'result#set#exists############'),
(4,366,'result#set#exists############'),
(4,409,'result#set#exists############'),
(4,414,'result#set#exists############'),
(4,419,'result#set#exists############'),
(4,441,'result#set#exists############'),
(4,500,'result#set#exists############'),
(4,515,'result#set#exists############'),
(4,541,'result#set#exists############'),
(4,544,'result#set#exists############'),
(4,547,'result#set#exists############'),
(4,568,'result#set#exists############'),
(4,574,'result#set#exists############'),
(4,605,'result#set#exists############'),
(4,616,'result#set#exists############'),
(4,622,'result#set#exists############'),
(4,646,'result#set#exists############'),
(4,647,'result#set#exists############'),
(4,650,'result#set#exists############'),
(4,664,'result#set#exists############'),
(4,676,'result#set#exists############'),
(4,683,'result#set#exists############'),
(4,689,'result#set#exists############'),
(4,701,'result#set#exists############'),
(4,710,'result#set#exists############'),
(4,717,'result#set#exists############'),
(4,733,'result#set#exists############'),
(4,738,'result#set#exists############'),
(4,758,'result#set#exists############'),
(4,771,'result#set#exists############'),
(4,783,'result#set#exists############'),
(4,800,'result#set#exists############'),
(4,805,'result#set#exists############'),
(4,813,'result#set#exists############'),
(4,816,'result#set#exists############'),
(4,826,'result#set#exists############'),
(4,833,'result#set#exists############'),
(4,857,'result#set#exists############'),
(0,200,'2#datastoragemanagement#############'),
(0,200,'2#datavisualization#############'),
(0,200,'30#datastoragemanagement#############'),
(0,200,'30#datavisualization#############'),
(0,209,'anytimeanywherecrypto#houston#619000############'),
(0,209,'#houston#850000############'),
(0,227,'2#datastoragemanagement#############'),
(0,227,'2#datavisualization#############'),
(0,227,'30#datastoragemanagement#############'),
(0,227,'30#datavisualization#############'),
(0,256,'bank2#tempestbank#atlanta#200000###########'),
(0,256,'bank3#creditunionuniversal#newyork#417000###########'),
(0,256,'mgmt1#power,water&copper#dallas############'),
(0,256,'tech2#cumuluscloudcomputing##380000###########'),
(0,256,'tech3##houston#850000###########'),
(0,263,'productz#3#houston#5###########'),
(0,263,'computerization#10#stafford#4###########'),
(0,263,'newbenefits#30#stafford#4###########'),
(0,290,'anytimeanywherecrypto#houston#619000############'),
(0,290,'power,water&copper#dallas#############'),
(0,290,'#houston#850000############'),
(0,291,'666884444#403e:8f59:336e:d11b:0425:ed18:2f34:48a3#rnarayan3############'),
(0,291,'888665555#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1############'),
(0,301,'11#6000#1000############'),
(0,301,'13#9000#2000############'),
(0,301,'23#24000#3000############'),
(0,310,'11#6000#1000############'),
(0,350,'1#intranet#2000############'),
(0,350,'1#open#1200############'),
(0,350,'2#none#2000############'),
(0,350,'2#intranet#2000############'),
(0,350,'2#vpn#3000############'),
(0,350,'10#vpn#1600############'),
(0,350,'10#open#2000############'),
(0,353,'123456789#3#1988-12-30############'),
(0,353,'333445555#3#1986-04-04############'),
(0,353,'987654321#1#1942-02-28############'),
(0,355,'123456789#3#1967-05-05############'),
(0,355,'333445555#3#1958-05-03############'),
(0,361,'#380000#1############'),
(0,361,'atlanta#200000#1############'),
(0,361,'dallas#350000#2############'),
(0,361,'houston#1469000#2############'),
(0,361,'newyork#417000#1############'),
(0,366,'dronepiloting##############'),
(0,366,'real-timeoperatingsystems##############'),
(0,366,'wirelessnetworking##############'),
(0,366,'cloudcomputing##############'),
(0,366,'patternmining##############'),
(0,409,'1#52.5#2############'),
(0,409,'3#50.0#2############'),
(0,414,'123456789#alice#7#1###########'),
(0,414,'123456789#michael#6#2###########'),
(0,414,'333445555#alice#10#0###########'),
(0,419,'2#3#37.5############'),
(0,419,'10#3#55.0############'),
(0,419,'20#3#25.0############'),
(0,419,'30#3#55.0############'),
(0,441,'123456789#alice#8#15###########'),
(0,441,'123456789#michael#8#14###########'),
(0,441,'333445555#alice#10#20###########'),
(0,500,'administration#6#64000############'),
(0,500,'headquarters#10#170000#31000#2000##########'),
(0,500,'research#0#516000#61000#5000##########'),
(0,515,'john#smith#123456789#michael#731fondren,houstontx#m#########'),
(0,515,'franklin#wong#333445555#theodore#638voss,houstontx#m#########'),
(0,541,'productx#10000#1000############'),
(0,541,'producty#27000#1000############'),
(0,541,'producty#31000#2000############'),
(0,541,'productz#16000#1000############'),
(0,541,'computerization#6000#1000############'),
(0,541,'computerization#9000#2000############'),
(0,541,'computerization#61000#5000############'),
(0,541,'reorganization#24000#3000############'),
(0,541,'newbenefits#21000#1000############'),
(0,544,'johnsmith#main#33-c############'),
(0,544,'franklinwong#main#100############'),
(0,544,'joyceenglish#main#33-c############'),
(0,544,'ahmadjabbar#computing#bridge############'),
(0,544,'aliciazelaya#research#############'),
(0,547,'producty#31000#2000############'),
(0,547,'computerization#9000#2000############'),
(0,547,'reorganization#24000#3000############'),
(0,568,'productx#bellaire#10000#1000###########'),
(0,568,'producty#sugarland#27000#1000###########'),
(0,568,'computerization#stafford#6000#1000###########'),
(0,568,'newbenefits#stafford#21000#1000###########'),
(0,574,'computerization#stafford#dronetrafficcontrol############'),
(0,574,'reorganization#houston#cloudconversion############'),
(0,605,'administration#4#############'),
(0,616,'james#borg#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1#15##########'),
(0,616,'jennifer#wallace#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece#jwallace3#11##########'),
(0,616,'jennifer#wallace#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece#jwallace3#23##########'),
(0,622,'5#31000#2000#1#10#170000#########'),
(0,622,'17#61000#5000#5#0#516000#########'),
(0,622,'3#27000#1000############'),
(0,622,'23#24000#3000############'),
(0,622,'29#21000#1000############'),
(0,646,'ramesh#narayan#403e:8f59:336e:d11b:0425:ed18:2f34:48a3#rnarayan3#9##########'),
(0,646,'james#borg#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1#4##########'),
(0,646,'jennifer#wallace#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece#jwallace3#4##########'),
(0,647,'computerization#vpn#4#400###########'),
(0,647,'computerization#open#20#100###########'),
(0,647,'reorganization##############'),
(0,647,'newbenefits##############'),
(0,650,'computerization#10#stafford############'),
(0,650,'reorganization#20#houston############'),
(0,664,'2#producty#stockmarketprediction############'),
(0,676,'producty#2#sugarland#5###########'),
(0,676,'computerization#10#stafford#4###########'),
(0,676,'newbenefits#30#stafford#4###########'),
(0,683,'rameshnarayan#rnarayan3#403e:8f59:336e:d11b:0425:ed18:2f34:48a3############'),
(0,683,'jamesborg#jborg1#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4############'),
(0,683,'jenniferwallace#jwallace3#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece############'),
(0,689,'bank1#secondnationalbank#350000############'),
(0,689,'bank3#creditunionuniversal#417000############'),
(0,689,'tech2#cumuluscloudcomputing#380000############'),
(0,689,'tech3##850000############'),
(0,701,'2#producty#sugarland############'),
(0,701,'10#computerization#stafford############'),
(0,701,'20#reorganization#houston############'),
(0,701,'30#newbenefits#stafford############'),
(0,710,'headquarters#1#888665555############'),
(0,710,'research#5#333445555############'),
(0,717,'administration#4#jenniferwallace############'),
(0,717,'research#5#franklinwong############'),
(0,733,'productx#1#bellaire#5###########'),
(0,733,'computerization#10#stafford#4###########'),
(0,738,'productz#3#houston############'),
(0,758,'producty#2#sugarland############'),
(0,758,'computerization#10#stafford############'),
(0,771,'2#stockmarketprediction#############'),
(0,771,'10#dronetrafficcontrol#############'),
(0,771,'20#cloudconversion#############'),
(0,783,'productx#1#bellaire#5###########'),
(0,783,'computerization#10#stafford#4###########'),
(0,800,'none#1#1############'),
(0,800,'intranet#14#2############'),
(0,800,'vpn#34#2############'),
(0,800,'open#32#2############'),
(0,805,'1#jamesborg#############'),
(0,813,'123456789#alice#f#1988-12-30###########'),
(0,813,'123456789#michael#m#1988-01-04###########'),
(0,813,'987654321#jennifer#f#1941-06-20###########'),
(0,813,'987987987#ahmad#m#1969-03-29###########'),
(0,813,'999887777#alicia#f#1968-01-19###########'),
(0,816,'research#5#############'),
(0,826,'3#productz#16000#1000###########'),
(0,826,'10#computerization#6000#1000#380000##########'),
(0,826,'10#computerization#9000#2000#850000##########'),
(0,826,'10#computerization#61000#5000#516000##########'),
(0,826,'20#reorganization#24000#3000#417000##########'),
(0,833,'1#1#500############'),
(0,833,'2#2#2200############'),
(0,833,'10#1#400############'),
(0,857,'3#productz#houston#research###########'),
(1,200,'2#datastoragemanagement#############'),
(1,200,'2#datavisualization#############'),
(1,227,'2#datastoragemanagement#############'),
(1,227,'2#datavisualization#############'),
(1,256,'bank2#tempestbank#atlanta#200000###########'),
(1,256,'bank3#creditunionuniversal#newyork#417000###########'),
(1,256,'mgmt1#power,water&copper#dallas############'),
(1,263,'productz#3#houston#5###########'),
(1,290,'power,water&copper#dallas#############'),
(1,291,'666884444#403e:8f59:336e:d11b:0425:ed18:2f34:48a3#rnarayan3############'),
(1,291,'888665555#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1############'),
(1,301,'23#24000#3000############'),
(1,350,'1#intranet#2000############'),
(1,350,'1#open#1200############'),
(1,350,'2#none#2000############'),
(1,350,'2#intranet#2000############'),
(1,350,'2#vpn#3000############'),
(1,353,'123456789#3#1988-12-30############'),
(1,353,'333445555#3#1986-04-04############'),
(1,355,'123456789#3#1967-05-05############'),
(1,355,'333445555#3#1958-05-03############'),
(1,361,'atlanta#200000#1############'),
(1,361,'dallas#350000#2############'),
(1,361,'newyork#417000#1############'),
(1,366,'datastoragemanagement##############'),
(1,366,'datavisualization##############'),
(1,366,'financialanalysis##############'),
(1,366,'cloudcomputing##############'),
(1,409,'1#52.5#2############'),
(1,409,'3#50.0#2############'),
(1,409,'20#10.0#2############'),
(1,414,'123456789#alice#7#0###########'),
(1,414,'123456789#michael#8#0###########'),
(1,414,'333445555#alice#10#0###########'),
(1,419,'2#3#37.5############'),
(1,441,'123456789#alice#7#14###########'),
(1,441,'123456789#michael#8#16###########'),
(1,441,'333445555#alice#10#20###########'),
(1,500,'headquarters#10#170000#31000#2000##########'),
(1,515,'john#smith#123456789#michael#731fondren,houstontx#m#########'),
(1,515,'franklin#wong#333445555#theodore#638voss,houstontx#m#########'),
(1,541,'productx#10000#1000############'),
(1,541,'producty#27000#1000############'),
(1,541,'producty#31000#2000############'),
(1,541,'productz#16000#1000############'),
(1,541,'reorganization#24000#3000############'),
(1,544,'johnsmith#main#33-c############'),
(1,544,'franklinwong#main#100############'),
(1,544,'joyceenglish#main#33-c############'),
(1,547,'producty#31000#2000############'),
(1,547,'reorganization#24000#3000############'),
(1,568,'productx#bellaire#10000#1000###########'),
(1,568,'producty#sugarland#27000#1000###########'),
(1,574,'reorganization#houston#cloudconversion############'),
(1,616,'james#borg#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1#15##########'),
(1,622,'5#31000#2000#1#10#170000#########'),
(1,622,'3#27000#1000############'),
(1,622,'23#24000#3000############'),
(1,646,'ramesh#narayan#403e:8f59:336e:d11b:0425:ed18:2f34:48a3#rnarayan3#9##########'),
(1,646,'james#borg#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1#4##########'),
(1,647,'reorganization##############'),
(1,650,'reorganization#20#houston############'),
(1,664,'2#producty#stockmarketprediction############'),
(1,676,'producty#2#sugarland#5###########'),
(1,683,'rameshnarayan#rnarayan3#403e:8f59:336e:d11b:0425:ed18:2f34:48a3############'),
(1,683,'jamesborg#jborg1#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4############'),
(1,689,'bank1#secondnationalbank#350000############'),
(1,689,'bank3#creditunionuniversal#417000############'),
(1,701,'2#producty#sugarland############'),
(1,701,'20#reorganization#houston############'),
(1,710,'headquarters#1#888665555############'),
(1,717,'research#5#franklinwong############'),
(1,733,'productx#1#bellaire#5###########'),
(1,738,'productz#3#houston############'),
(1,758,'producty#2#sugarland############'),
(1,771,'2#stockmarketprediction#############'),
(1,771,'20#cloudconversion#############'),
(1,783,'productx#1#bellaire#5###########'),
(1,800,'none#1#1############'),
(1,800,'intranet#14#2############'),
(1,800,'vpn#30#1############'),
(1,800,'open#12#1############'),
(1,805,'1#jamesborg#############'),
(1,826,'3#productz#16000#1000###########'),
(1,826,'20#reorganization#24000#3000#417000##########'),
(1,833,'1#1#500############'),
(1,833,'2#2#2200############'),
(1,857,'3#productz#houston#research###########'),
(2,200,'30#datastoragemanagement#############'),
(2,200,'30#datavisualization#############'),
(2,209,'anytimeanywherecrypto#houston#619000############'),
(2,209,'#houston#850000############'),
(2,227,'30#datastoragemanagement#############'),
(2,227,'30#datavisualization#############'),
(2,256,'bank3#creditunionuniversal#newyork#417000###########'),
(2,256,'tech2#cumuluscloudcomputing##380000###########'),
(2,256,'tech3##houston#850000###########'),
(2,263,'computerization#10#stafford#4###########'),
(2,263,'newbenefits#30#stafford#4###########'),
(2,290,'anytimeanywherecrypto#houston#619000############'),
(2,290,'#houston#850000############'),
(2,291,'888665555#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1############'),
(2,301,'11#6000#1000############'),
(2,301,'13#9000#2000############'),
(2,301,'23#24000#3000############'),
(2,310,'11#6000#1000############'),
(2,350,'10#vpn#1600############'),
(2,350,'10#open#2000############'),
(2,353,'987654321#1#1942-02-28############'),
(2,361,'#380000#1############'),
(2,361,'houston#1469000#2############'),
(2,361,'newyork#417000#1############'),
(2,366,'dronepiloting##############'),
(2,366,'real-timeoperatingsystems##############'),
(2,366,'wirelessnetworking##############'),
(2,366,'cloudcomputing##############'),
(2,366,'datastoragemanagement##############'),
(2,366,'datavisualization##############'),
(2,366,'financialanalysis##############'),
(2,366,'patternmining##############'),
(2,409,'20#15.0#2############'),
(2,409,'10#45.0#2############'),
(2,419,'30#3#55.0############'),
(2,500,'administration#6#64000############'),
(2,541,'computerization#6000#1000############'),
(2,541,'computerization#9000#2000############'),
(2,541,'computerization#61000#5000############'),
(2,541,'reorganization#24000#3000############'),
(2,541,'newbenefits#21000#1000############'),
(2,544,'ahmadjabbar#computing#bridge############'),
(2,544,'aliciazelaya#research#############'),
(2,547,'computerization#9000#2000############'),
(2,547,'reorganization#24000#3000############'),
(2,568,'computerization#stafford#6000#1000###########'),
(2,568,'newbenefits#stafford#21000#1000###########'),
(2,574,'computerization#stafford#dronetrafficcontrol############'),
(2,574,'reorganization#houston#cloudconversion############'),
(2,605,'administration#4#############'),
(2,616,'james#borg#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1#15##########'),
(2,616,'jennifer#wallace#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece#jwallace3#11##########'),
(2,616,'jennifer#wallace#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece#jwallace3#23##########'),
(2,622,'17#61000#5000############'),
(2,622,'23#24000#3000############'),
(2,622,'29#21000#1000############'),
(2,646,'james#borg#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1#4##########'),
(2,646,'jennifer#wallace#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece#jwallace3#4##########'),
(2,647,'computerization#vpn#4#400###########'),
(2,647,'computerization#open#20#100###########'),
(2,647,'reorganization##############'),
(2,647,'newbenefits##############'),
(2,650,'computerization#10#stafford############'),
(2,650,'reorganization#20#houston############'),
(2,676,'computerization#10#stafford#4###########'),
(2,676,'newbenefits#30#stafford#4###########'),
(2,683,'jamesborg#jborg1#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4############'),
(2,683,'jenniferwallace#jwallace3#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece############'),
(2,689,'bank3#creditunionuniversal#417000############'),
(2,689,'tech2#cumuluscloudcomputing#380000############'),
(2,689,'tech3##850000############'),
(2,701,'10#computerization#stafford############'),
(2,701,'20#reorganization#houston############'),
(2,701,'30#newbenefits#stafford############'),
(2,733,'computerization#10#stafford#4###########'),
(2,758,'computerization#10#stafford############'),
(2,771,'10#dronetrafficcontrol#############'),
(2,771,'20#cloudconversion#############'),
(2,783,'computerization#10#stafford#4###########'),
(2,800,'vpn#4#1############'),
(2,800,'open#20#1############'),
(2,805,'1#jamesborg#############'),
(2,805,'4#jenniferwallace#############'),
(2,813,'987654321#jennifer#f#1941-06-20###########'),
(2,813,'987987987#ahmad#m#1969-03-29###########'),
(2,813,'999887777#alicia#f#1968-01-19###########'),
(2,826,'10#computerization#6000#1000#380000##########'),
(2,826,'10#computerization#9000#2000#850000##########'),
(2,826,'20#reorganization#24000#3000#417000##########'),
(2,833,'10#1#400############'),
(3,200,'2#datastoragemanagement#############'),
(3,200,'2#datavisualization#############'),
(3,200,'30#datastoragemanagement#############'),
(3,200,'30#datavisualization#############'),
(3,200,'55#dataflowgraphanalysis#############'),
(3,209,'anytimeanywherecrypto#houston#619000############'),
(3,209,'#houston#850000############'),
(3,227,'2#datastoragemanagement#############'),
(3,227,'2#datavisualization#############'),
(3,227,'30#datastoragemanagement#############'),
(3,227,'30#datavisualization#############'),
(3,256,'bank2#tempestbank#atlanta#200000###########'),
(3,256,'bank3#creditunionuniversal#newyork#417000###########'),
(3,256,'mgmt1#power,water&copper#dallas############'),
(3,256,'mgmt2#shelloil&gas#lubbock#415000###########'),
(3,256,'tech2#cumuluscloudcomputing##380000###########'),
(3,256,'tech3##houston#850000###########'),
(3,263,'productz#3#houston#5###########'),
(3,263,'computerization#10#stafford#4###########'),
(3,263,'newbenefits#30#stafford#4###########'),
(3,263,'hindsight#55#dallas#9###########'),
(3,290,'anytimeanywherecrypto#houston#619000############'),
(3,290,'power,water&copper#dallas#############'),
(3,290,'#houston#850000############'),
(3,291,'378990405#27ad:3301:bc3f:0002:0004:0015:41fe:3e3a#hweiss10############'),
(3,291,'666884444#403e:8f59:336e:d11b:0425:ed18:2f34:48a3#rnarayan3############'),
(3,291,'888665555#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1############'),
(3,301,'11#6000#1000############'),
(3,301,'13#9000#2000############'),
(3,301,'23#24000#3000############'),
(3,310,'11#6000#1000############'),
(3,350,'1#intranet#2000############'),
(3,350,'1#open#1200############'),
(3,350,'2#none#2000############'),
(3,350,'2#intranet#2000############'),
(3,350,'2#vpn#3000############'),
(3,350,'10#vpn#1600############'),
(3,350,'10#open#2000############'),
(3,350,'55#intranet#9000############'),
(3,350,'55#vpn#4000############'),
(3,353,'123456789#3#1988-12-30############'),
(3,353,'333445555#3#1986-04-04############'),
(3,353,'378990405#2#1989-05-25############'),
(3,353,'987654321#1#1942-02-28############'),
(3,355,'123456789#3#1967-05-05############'),
(3,355,'333445555#3#1958-05-03############'),
(3,355,'378990405#2#1966-01-25############'),
(3,361,'#380000#1############'),
(3,361,'atlanta#200000#1############'),
(3,361,'dallas#350000#2############'),
(3,361,'houston#1469000#2############'),
(3,361,'lubbock#415000#1############'),
(3,361,'newyork#417000#1############'),
(3,366,'dronepiloting##############'),
(3,366,'real-timeoperatingsystems##############'),
(3,366,'wirelessnetworking##############'),
(3,366,'cloudcomputing##############'),
(3,366,'patternmining##############'),
(3,366,'dataflowgraphanalysis##############'),
(3,409,'1#52.5#2############'),
(3,409,'3#50.0#2############'),
(3,414,'123456789#alice#7#1###########'),
(3,414,'123456789#michael#6#2###########'),
(3,414,'333445555#alice#10#0###########'),
(3,414,'378990405#ariel#8#0###########'),
(3,419,'2#3#37.5############'),
(3,419,'55#3#65.0############'),
(3,419,'10#3#55.0############'),
(3,419,'20#3#25.0############'),
(3,419,'30#3#55.0############'),
(3,441,'123456789#alice#8#15###########'),
(3,441,'123456789#michael#8#14###########'),
(3,441,'333445555#alice#10#20###########'),
(3,441,'378990405#ariel#8#16###########'),
(3,500,'administration#6#64000############'),
(3,500,'headquarters#10#170000#31000#2000##########'),
(3,500,'research#0#516000#61000#5000##########'),
(3,500,'reverseengineering#5#100000#66000#3000##########'),
(3,515,'john#smith#123456789#michael#731fondren,houstontx#m#########'),
(3,515,'franklin#wong#333445555#theodore#638voss,houstontx#m#########'),
(3,515,'heike#weiss#378990405#florence#219zoopalast,normanok#f#########'),
(3,541,'productx#10000#1000############'),
(3,541,'producty#27000#1000############'),
(3,541,'producty#31000#2000############'),
(3,541,'productz#16000#1000############'),
(3,541,'computerization#6000#1000############'),
(3,541,'computerization#9000#2000############'),
(3,541,'computerization#61000#5000############'),
(3,541,'reorganization#24000#3000############'),
(3,541,'newbenefits#21000#1000############'),
(3,541,'hindsight#66000#3000############'),
(3,541,'hindsight#29000#1000############'),
(3,544,'johnsmith#main#33-c############'),
(3,544,'hectorcuevas#main#100############'),
(3,544,'franklinwong#main#100############'),
(3,544,'joyceenglish#main#33-c############'),
(3,544,'ahmadjabbar#computing#bridge############'),
(3,544,'aliciazelaya#research#############'),
(3,547,'producty#31000#2000############'),
(3,547,'computerization#9000#2000############'),
(3,547,'reorganization#24000#3000############'),
(3,547,'hindsight#66000#3000############'),
(3,568,'productx#bellaire#10000#1000###########'),
(3,568,'producty#sugarland#27000#1000###########'),
(3,568,'computerization#stafford#6000#1000###########'),
(3,568,'newbenefits#stafford#21000#1000###########'),
(3,568,'hindsight#dallas#29000#1000###########'),
(3,574,'computerization#stafford#dronetrafficcontrol############'),
(3,574,'reorganization#houston#cloudconversion############'),
(3,574,'hindsight#dallas#dataflowgraphanalysis############'),
(3,605,'administration#4#############'),
(3,605,'reverseengineering#9#############'),
(3,616,'heike#weiss#27ad:3301:bc3f:0002:0004:0015:41fe:3e3a#hweiss10#20##########'),
(3,616,'alicia#smith#403e:4186:578b:0002:0425:4b03:6e41:3e3a#asmith26#23##########'),
(3,616,'james#borg#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1#15##########'),
(3,616,'jennifer#wallace#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece#jwallace3#11##########'),
(3,616,'jennifer#wallace#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece#jwallace3#23##########'),
(3,622,'5#31000#2000#1#10#170000#########'),
(3,622,'17#61000#5000#5#0#516000#########'),
(3,622,'31#66000#3000#9#5#100000#########'),
(3,622,'3#27000#1000############'),
(3,622,'23#24000#3000############'),
(3,622,'29#21000#1000############'),
(3,622,'37#29000#1000############'),
(3,646,'ramesh#narayan#403e:8f59:336e:d11b:0425:ed18:2f34:48a3#rnarayan3#9##########'),
(3,646,'alicia#smith#403e:4186:578b:0002:0425:4b03:6e41:3e3a#asmith26#10##########'),
(3,646,'james#borg#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1#4##########'),
(3,646,'jennifer#wallace#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece#jwallace3#4##########'),
(3,647,'computerization#vpn#4#400###########'),
(3,647,'computerization#open#20#100###########'),
(3,647,'reorganization##############'),
(3,647,'newbenefits##############'),
(3,647,'hindsight#intranet#15#600###########'),
(3,647,'hindsight#vpn#2#2000###########'),
(3,650,'computerization#10#stafford############'),
(3,650,'reorganization#20#houston############'),
(3,650,'hindsight#55#dallas############'),
(3,664,'2#producty#stockmarketprediction############'),
(3,676,'producty#2#sugarland#5###########'),
(3,676,'computerization#10#stafford#4###########'),
(3,676,'newbenefits#30#stafford#4###########'),
(3,683,'heikeweiss#hweiss10#27ad:3301:bc3f:0002:0004:0015:41fe:3e3a############'),
(3,683,'rameshnarayan#rnarayan3#403e:8f59:336e:d11b:0425:ed18:2f34:48a3############'),
(3,683,'aliciasmith#asmith26#403e:4186:578b:0002:0425:4b03:6e41:3e3a############'),
(3,683,'jamesborg#jborg1#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4############'),
(3,683,'jenniferwallace#jwallace3#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece############'),
(3,689,'bank1#secondnationalbank#350000############'),
(3,689,'bank3#creditunionuniversal#417000############'),
(3,689,'tech2#cumuluscloudcomputing#380000############'),
(3,689,'tech3##850000############'),
(3,701,'2#producty#sugarland############'),
(3,701,'10#computerization#stafford############'),
(3,701,'20#reorganization#houston############'),
(3,701,'30#newbenefits#stafford############'),
(3,701,'55#hindsight#dallas############'),
(3,710,'headquarters#1#888665555############'),
(3,710,'research#5#333445555############'),
(3,717,'administration#4#jenniferwallace############'),
(3,717,'research#5#franklinwong############'),
(3,733,'productx#1#bellaire#5###########'),
(3,733,'computerization#10#stafford#4###########'),
(3,733,'hindsight#55#dallas#9###########'),
(3,738,'productz#3#houston############'),
(3,758,'producty#2#sugarland############'),
(3,758,'computerization#10#stafford############'),
(3,758,'hindsight#55#dallas############'),
(3,771,'2#stockmarketprediction#############'),
(3,771,'10#dronetrafficcontrol#############'),
(3,771,'20#cloudconversion#############'),
(3,771,'55#dataflowgraphanalysis#############'),
(3,783,'productx#1#bellaire#5###########'),
(3,783,'computerization#10#stafford#4###########'),
(3,800,'none#1#1############'),
(3,800,'intranet#29#3############'),
(3,800,'vpn#36#3############'),
(3,800,'open#32#2############'),
(3,805,'1#jamesborg#############'),
(3,805,'9#hectorcuevas#############'),
(3,813,'123456789#alice#f#1988-12-30###########'),
(3,813,'123456789#michael#m#1988-01-04###########'),
(3,813,'987654321#jennifer#f#1941-06-20###########'),
(3,813,'987987987#ahmad#m#1969-03-29###########'),
(3,813,'999887777#alicia#f#1968-01-19###########'),
(3,816,'research#5#############'),
(3,826,'3#productz#16000#1000###########'),
(3,826,'10#computerization#6000#1000#380000##########'),
(3,826,'10#computerization#9000#2000#850000##########'),
(3,826,'10#computerization#61000#5000#516000##########'),
(3,826,'20#reorganization#24000#3000#417000##########'),
(3,833,'1#1#500############'),
(3,833,'2#2#2200############'),
(3,833,'10#1#400############'),
(3,833,'55#2#2600############'),
(3,857,'3#productz#houston#research###########'),
(4,200,'2#datastoragemanagement#############'),
(4,200,'2#datavisualization#############'),
(4,200,'30#datastoragemanagement#############'),
(4,200,'30#datavisualization#############'),
(4,209,'anytimeanywherecrypto#houston#649000############'),
(4,209,'#houston#840000############'),
(4,227,'2#datastoragemanagement#############'),
(4,227,'2#datavisualization#############'),
(4,227,'30#datastoragemanagement#############'),
(4,227,'30#datavisualization#############'),
(4,256,'bank2#tempestbank#atlanta#220000###########'),
(4,256,'bank3#creditunionuniversal#newyork#417000###########'),
(4,256,'mgmt1#power,water&copper#dallas############'),
(4,256,'tech2#cumuluscloudcomputing##370000###########'),
(4,256,'tech3##houston#840000###########'),
(4,263,'productz#3#houston#5###########'),
(4,263,'computerization#10#stafford#4###########'),
(4,263,'newbenefits#30#stafford#4###########'),
(4,290,'anytimeanywherecrypto#houston#649000############'),
(4,290,'power,water&copper#dallas#############'),
(4,290,'#houston#840000############'),
(4,291,'666884444#403e:8f59:336e:d11b:0425:ed18:2f34:48a3#rnarayan3############'),
(4,291,'888665555#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1############'),
(4,301,'2#6000#1000############'),
(4,301,'11#0#1000############'),
(4,301,'13#3000#2000############'),
(4,301,'23#25000#3000############'),
(4,310,'2#6000#1000############'),
(4,350,'1#intranet#2800############'),
(4,350,'1#open#2400############'),
(4,350,'2#none#2000############'),
(4,350,'2#intranet#3000############'),
(4,350,'2#vpn#6000############'),
(4,350,'10#vpn#1600############'),
(4,350,'10#open#6000############'),
(4,353,'123456789#3#1988-12-30############'),
(4,353,'333445555#3#1986-04-04############'),
(4,353,'987654321#1#1942-02-28############'),
(4,355,'123456789#3#1967-05-05############'),
(4,355,'333445555#3#1958-05-03############'),
(4,361,'#370000#1############'),
(4,361,'atlanta#220000#1############'),
(4,361,'dallas#360000#2############'),
(4,361,'houston#1489000#2############'),
(4,361,'newyork#417000#1############'),
(4,366,'dronepiloting##############'),
(4,366,'real-timeoperatingsystems##############'),
(4,366,'wirelessnetworking##############'),
(4,366,'cloudcomputing##############'),
(4,366,'patternmining##############'),
(4,409,'1#75.0#2############'),
(4,409,'3#63.5#2############'),
(4,414,'123456789#alice#6#2###########'),
(4,414,'123456789#michael#5#3###########'),
(4,414,'333445555#alice#8#0###########'),
(4,419,'2#3#48.0############'),
(4,419,'10#3#64.0############'),
(4,419,'20#3#37.0############'),
(4,419,'30#3#61.0############'),
(4,441,'123456789#alice#8#14###########'),
(4,441,'123456789#michael#8#13###########'),
(4,441,'333445555#alice#8#16###########'),
(4,500,'administration#6#74000############'),
(4,500,'headquarters#10#160000#29000#2000##########'),
(4,500,'research#0#506000#59000#5000##########'),
(4,515,'john#smith#123456789#michael#731fondren,houstontx#m#########'),
(4,515,'franklin#wong#333445555#theodore#638voss,houstontx#m#########'),
(4,541,'productx#6000#1000############'),
(4,541,'producty#19000#1000############'),
(4,541,'producty#29000#2000############'),
(4,541,'productz#12000#1000############'),
(4,541,'computerization#0#1000############'),
(4,541,'computerization#3000#2000############'),
(4,541,'computerization#59000#5000############'),
(4,541,'reorganization#25000#3000############'),
(4,541,'newbenefits#20000#1000############'),
(4,544,'johnsmith#main#33-c############'),
(4,544,'franklinwong#main#100############'),
(4,544,'joyceenglish#main#33-c############'),
(4,544,'ahmadjabbar#computing#bridge############'),
(4,544,'aliciazelaya#research#############'),
(4,547,'producty#29000#2000############'),
(4,547,'computerization#3000#2000############'),
(4,547,'reorganization#25000#3000############'),
(4,568,'productx#bellaire#6000#1000###########'),
(4,568,'producty#sugarland#19000#1000###########'),
(4,568,'computerization#stafford#0#1000###########'),
(4,568,'newbenefits#stafford#20000#1000###########'),
(4,574,'computerization#stafford#dronetrafficcontrol############'),
(4,574,'reorganization#houston#cloudconversion############'),
(4,605,'administration#4#############'),
(4,616,'james#borg#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1#15##########'),
(4,616,'jennifer#wallace#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece#jwallace3#11##########'),
(4,616,'jennifer#wallace#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece#jwallace3#23##########'),
(4,622,'5#29000#2000#1#10#160000#########'),
(4,622,'17#59000#5000#5#0#506000#########'),
(4,622,'23#25000#3000############'),
(4,646,'ramesh#narayan#403e:8f59:336e:d11b:0425:ed18:2f34:48a3#rnarayan3#9##########'),
(4,646,'james#borg#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4#jborg1#4##########'),
(4,646,'jennifer#wallace#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece#jwallace3#4##########'),
(4,647,'computerization#vpn#4#400###########'),
(4,647,'computerization#open#20#300###########'),
(4,647,'reorganization##############'),
(4,647,'newbenefits##############'),
(4,650,'computerization#10#stafford############'),
(4,650,'reorganization#20#houston############'),
(4,664,'2#producty#stockmarketprediction############'),
(4,676,'producty#2#sugarland#5###########'),
(4,676,'computerization#10#stafford#4###########'),
(4,676,'newbenefits#30#stafford#4###########'),
(4,683,'rameshnarayan#rnarayan3#403e:8f59:336e:d11b:0425:ed18:2f34:48a3############'),
(4,683,'jamesborg#jborg1#26c8:4186:2105:cf66:7b3f:4b03:5dd7:3eb4############'),
(4,683,'jenniferwallace#jwallace3#3208:78e4:578b:034b:c7ff:1b55:6e41:8ece############'),
(4,689,'bank1#secondnationalbank#360000############'),
(4,689,'bank3#creditunionuniversal#417000############'),
(4,689,'tech2#cumuluscloudcomputing#370000############'),
(4,689,'tech3##840000############'),
(4,701,'2#producty#sugarland############'),
(4,701,'10#computerization#stafford############'),
(4,701,'20#reorganization#houston############'),
(4,701,'30#newbenefits#stafford############'),
(4,710,'headquarters#1#888665555############'),
(4,710,'research#5#333445555############'),
(4,717,'administration#4#jenniferwallace############'),
(4,717,'research#5#franklinwong############'),
(4,733,'productx#1#bellaire#5###########'),
(4,733,'computerization#10#stafford#4###########'),
(4,738,'productz#3#houston############'),
(4,758,'producty#2#sugarland############'),
(4,758,'computerization#10#stafford############'),
(4,771,'2#stockmarketprediction#############'),
(4,771,'10#dronetrafficcontrol#############'),
(4,771,'20#cloudconversion#############'),
(4,800,'none#1#1############'),
(4,800,'intranet#14#2############'),
(4,800,'vpn#34#2############'),
(4,800,'open#32#2############'),
(4,805,'1#jamesborg#############'),
(4,813,'123456789#alice#f#1988-12-30###########'),
(4,813,'123456789#michael#m#1988-01-04###########'),
(4,813,'987654321#jennifer#f#1941-06-20###########'),
(4,813,'987987987#ahmad#m#1969-03-29###########'),
(4,813,'999887777#alicia#f#1968-01-19###########'),
(4,816,'research#5#############'),
(4,826,'3#productz#12000#1000###########'),
(4,826,'10#computerization#0#1000#370000##########'),
(4,826,'10#computerization#3000#2000#840000##########'),
(4,826,'10#computerization#59000#5000#506000##########'),
(4,826,'20#reorganization#25000#3000#417000##########'),
(4,833,'1#1#700############'),
(4,833,'2#2#2300############'),
(4,833,'10#2#700############'),
(4,857,'3#productz#houston#research###########');

-- -------------------------------------------------
-- autograding system
-- -------------------------------------------------
-- The magic44_data_capture table is used to store the data created by the student's queries
-- The table is populated by the magic44_evaluate_queries stored procedure
-- The data in the table is used to populate the magic44_test_results table for analysis

drop table if exists magic44_data_capture;
create table magic44_data_capture (
	stateID integer, queryID integer,
    columnDump0 varchar(1000), columnDump1 varchar(1000), columnDump2 varchar(1000), columnDump3 varchar(1000), columnDump4 varchar(1000),
    columnDump5 varchar(1000), columnDump6 varchar(1000), columnDump7 varchar(1000), columnDump8 varchar(1000), columnDump9 varchar(1000),
	columnDump10 varchar(1000), columnDump11 varchar(1000), columnDump12 varchar(1000), columnDump13 varchar(1000), columnDump14 varchar(1000)
);

-- The magic44_column_listing table is used to help prepare the insert statements for the magic44_data_capture
-- table for the student's queries which may have variable numbers of columns (the table is prepopulated)

drop table if exists magic44_column_listing;
create table magic44_column_listing (
	columnPosition integer,
    simpleColumnName varchar(50),
    nullColumnName varchar(50)
);

insert into magic44_column_listing (columnPosition, simpleColumnName) values
(0, 'columnDump0'), (1, 'columnDump1'), (2, 'columnDump2'), (3, 'columnDump3'), (4, 'columnDump4'),
(5, 'columnDump5'), (6, 'columnDump6'), (7, 'columnDump7'), (8, 'columnDump8'), (9, 'columnDump9'),
(10, 'columnDump10'), (11, 'columnDump11'), (12, 'columnDump12'), (13, 'columnDump13'), (14, 'columnDump14');

drop function if exists magic44_gen_simple_template;
delimiter //
create function magic44_gen_simple_template(numberOfColumns integer)
	returns varchar(1000) deterministic
begin
return (select group_concat(simpleColumnName separator ', ') from magic44_column_listing
	where columnPosition < numberOfColumns);
end //
delimiter ;

drop function if exists magic44_query_exists;
delimiter //
create function magic44_query_exists(thisQuery integer)
	returns integer deterministic
begin
	return (select exists (select * from information_schema.views
		where table_schema = @thisDatabase
        and table_name like concat('practiceQuery', thisQuery)));
end //
delimiter ;

-- Exception checking has been implemented to prevent (as much as reasonably possible) errors
-- in the queries being evaluated from interrupting the testing process
-- The magic44_log_query_errors table capture these errors for later review

drop table if exists magic44_log_query_errors;
create table magic44_log_query_errors (
	state_id integer,
    query_id integer,
    error_code char(5),
    error_message text	
);

drop function if exists magic44_query_capture;
delimiter //
create function magic44_query_capture(thisQuery integer, thisState integer)
	returns varchar(1000) reads sql data
begin
	set @numberOfColumns = (select count(*) from information_schema.columns
		where table_schema = @thisDatabase
        and table_name = concat('practiceQuery', thisQuery));

	set @buildQuery = 'insert into magic44_data_capture (stateID, queryID, ';
    set @buildQuery = concat(@buildQuery, magic44_gen_simple_template(@numberOfColumns));
    set @buildQuery = concat(@buildQuery, ') select ');
    set @buildQuery = concat(@buildQuery, thisState, ', ');
    set @buildQuery = concat(@buildQuery, thisQuery, ', practiceQuery');
    set @buildQuery = concat(@buildQuery, thisQuery, '.* from practiceQuery');
    set @buildQuery = concat(@buildQuery, thisQuery, ';');
    
return @buildQuery;
end //
delimiter ;

-- This null result set marker is used to avoid some edge cases (e.g., empty
-- test cases) when capturing the results.  This value is also used when
-- analyzing the submitted queries.
set @null_result_set_marker = 'result#set#exists############';
drop procedure if exists magic44_evaluate_query;
delimiter //
create procedure magic44_evaluate_query(in thisQuery integer, in thisState integer)
begin
	declare err_code char(5) default '00000';
    declare err_msg text;
    
	declare continue handler for SQLEXCEPTION
    begin
		get diagnostics condition 1
			err_code = RETURNED_SQLSTATE, err_msg = MESSAGE_TEXT;
	end;

	if magic44_query_exists(thisQuery) then
		-- data capture tombstone added to alleviate empty result set anomalies
		insert into magic44_test_results values (thisState, thisQuery, @null_result_set_marker);
        
		-- prepare and evaluate query contents
		set @sql_text = magic44_query_capture(thisQuery, thisState);
		prepare statement from @sql_text;
        execute statement;
        if err_code <> '00000' then
			insert into magic44_log_query_errors values (thisState, thisQuery, err_code, err_msg);
		end if;
        deallocate prepare statement;
	end if;
end //
delimiter ;

drop procedure if exists magic44_evaluate_solutions;
delimiter //
create procedure magic44_evaluate_solutions()
sp_main: begin
	-- ensure that the state and query target tables exist
	if not exists (select * from magic44_state_holds_rows) then leave sp_main; end if;
	if not exists (select * from magic44_expected_results) then leave sp_main; end if;
    
	set @startingState = (select min(state_id) from magic44_state_holds_rows); 
	set @endingState = (select max(state_id) from magic44_state_holds_rows); 
	set @startingQuery = (select min(query_id) from magic44_expected_results); 
	set @endingQuery = (select max(query_id) from magic44_expected_results); 

    -- check all queries for each database state
    set @stateCounter = @startingState;
    check_next_state: while (@stateCounter <= @endingState) do
		if @stateCounter not in (select state_id from magic44_state_holds_rows) then
			set @stateCounter = @stateCounter + 1;
			iterate check_next_state;
		end if;
        call magic44_set_database_state(@stateCounter);
        
		set @queryCounter = @startingQuery;
        check_next_query: while (@queryCounter <= @endingQuery) do
			if not magic44_query_exists(@queryCounter) then
				set @queryCounter = @queryCounter + 1;
				iterate check_next_query;
			end if;
        
			call magic44_evaluate_query(@queryCounter, @stateCounter);
			set @queryCounter = @queryCounter + 1;
		end while;
        
		set @stateCounter = @stateCounter + 1;
	end while;
end //
delimiter ;

-- -------------------------------------------------
-- evaluate all queries against the different states
-- -------------------------------------------------

call magic44_evaluate_solutions();
-- Added [Mon, 12 Sep 2022] to return the database to its original state after testing
call magic44_set_database_state(0);

insert into magic44_test_results
select stateID, queryID, concat_ws('#', ifnull(columndump0, ''), ifnull(columndump1, ''), ifnull(columndump2, ''), ifnull(columndump3, ''),
ifnull(columndump4, ''), ifnull(columndump5, ''), ifnull(columndump6, ''), ifnull(columndump7, ''), ifnull(columndump8, ''), ifnull(columndump9, ''),
ifnull(columndump10, ''), ifnull(columndump11, ''), ifnull(columndump12, ''), ifnull(columndump13, ''), ifnull(columndump14, ''))
from magic44_data_capture;

-- Delete the unneeded rows from the answers table to simplify later analysis
delete from magic44_expected_results where not magic44_query_exists(query_id);

-- Modify the row hash results for the results table to eliminate spaces and convert all characters to lowercase
update magic44_test_results set row_hash = lower(replace(row_hash, ' ', ''));

/*
The magic44_content_differences view displays the differences between the answers and test results in terms of the
row attributes and values.  The error_category column contains missing for rows that are not included in the test
results but should be, while extra represents the rows that should not be included in the test results.  The row_hash
column contains the values of the row in a single string with the attribute values separated by a selected delimeter
(i.e., the pound sign/#).
*/

create or replace view magic44_scoring_content_differences as
select query_id, state_id, 'missing' as category, row_hash
from magic44_expected_results where row(state_id, query_id, row_hash) not in
	(select state_id, query_id, row_hash from magic44_test_results)
union
select query_id, state_id, 'extra' as category, row_hash
from magic44_test_results where row(state_id, query_id, row_hash) not in
	(select state_id, query_id, row_hash from magic44_expected_results)
order by query_id, state_id, row_hash;

drop table if exists magic44_autograding_content_errors;
create table magic44_autograding_content_errors (
	query_id integer,
    state_id integer,
    extra_or_missing char(20),
    row_hash varchar(15000)
);

insert into magic44_autograding_content_errors
select * from magic44_scoring_content_differences order by query_id, state_id, row_hash;

create or replace view magic44_tally_row_count as
select * from (select state_id, query_id, count(*) - 1 as actual_row_count from magic44_test_results
	group by state_id, query_id) as actual_dump
natural join
(select state_id, query_id, count(*) - 1 as expected_row_count from magic44_expected_results
	group by state_id, query_id) as expected_dump;

drop function if exists magic44_valid_row;
delimiter //
create function magic44_valid_row(ip_row_hash varchar(15000))
	returns boolean reads sql data
begin
	return (ip_row_hash <> @null_result_set_marker);
end //
delimiter ;

create or replace view magic44_tally_correct as
select state_id, query_id, count(*) as match_total
from magic44_test_results where row(state_id, query_id, row_hash)
	in (select state_id, query_id, row_hash from magic44_expected_results)
    and magic44_valid_row(row_hash) group by state_id, query_id;

create or replace view magic44_tally_missing as
select state_id, query_id, count(*) as missing_total
from magic44_expected_results where row(state_id, query_id, row_hash)
    not in (select state_id, query_id, row_hash from magic44_test_results)
    and magic44_valid_row(row_hash) group by state_id, query_id;

create or replace view magic44_tally_excess as
select state_id, query_id, count(*) as excess_total
from magic44_test_results where row(state_id, query_id, row_hash)
    not in (select state_id, query_id, row_hash from magic44_expected_results)
    and magic44_valid_row(row_hash) group by state_id, query_id;

drop function if exists magic44_category_logic;
delimiter //
create function magic44_category_logic(actual integer, expected integer, matching integer,
	missing integer, excess integer) returns varchar(50) deterministic
begin
	if (actual = expected and expected = matching) then return 'all_correct';
    elseif (actual <> expected and excess = 0) then return 'likely_duplicate_rows';
	elseif (actual = expected) then return 'columns_values_incorrect';
	elseif (missing > 0 and excess > 0) then return 'missing_and_excess_rows';
	elseif (missing > 0) then return 'missing_rows';
	elseif (excess > 0) then return 'excess_rows';
	else return 'undefined_status';
    end if;
end //
delimiter ;

drop function if exists magic44_scoring_logic;
delimiter //
create function magic44_scoring_logic(actual integer, expected integer, matching integer,
	missing integer, excess integer) returns decimal(5, 2) deterministic
begin
	set @line_score = 0.00;
	if (actual = expected and expected = matching and missing = 0 and excess = 0) then
		set @line_score = @line_score + 1.00; end if;
    return @line_score + least(1.00, round((matching + 1.00) / (expected + 1.00), 2));
end //
delimiter ;

create or replace view magic44_scoring_details as
select query_id, state_id, actual_row_count, expected_row_count, ifnull(match_total, 0) as match_count,
	ifnull(missing_total, 0) as missing_count, ifnull(excess_total, 0) as excess_count,
    magic44_category_logic(actual_row_count, expected_row_count, ifnull(match_total, 0),
		ifnull(missing_total, 0), ifnull(excess_total, 0)) as category,
    magic44_scoring_logic(actual_row_count, expected_row_count, ifnull(match_total, 0),
		ifnull(missing_total, 0), ifnull(excess_total, 0)) as score
from ((magic44_tally_row_count natural left outer join magic44_tally_correct)
    natural left outer join magic44_tally_missing) natural left outer join magic44_tally_excess
order by query_id, state_id, category;

drop table if exists magic44_autograding_scoring_details;
create table magic44_autograding_scoring_details (
	query_id integer,
    state_id integer,
    actual_row_count integer,
    expected_row_count integer,
    match_total integer,
	missing_total integer,
    excess_total integer,
    category varchar(50),
    score decimal(5, 2)
);

insert into magic44_autograding_scoring_details
select * from magic44_scoring_details order by query_id, state_id, category;

create or replace view magic44_scoring_summary as
(select query_id, category, group_concat(state_id) as states_affected,
	sum(score) as score_subtotals from magic44_scoring_details
	group by query_id, category
union
select null, '{overall_score}', null, sum(score) from magic44_scoring_details);

drop table if exists magic44_autograding_scoring_summary;
create table magic44_autograding_scoring_summary (
	query_id integer,
    category varchar(50),
    state_listing varchar(50),
    score decimal(5, 2)
);

insert into magic44_autograding_scoring_summary
select * from magic44_scoring_summary;

-- Remove all unneeded tables, views, stored procedures and functions.
-- Keep only those structures needed to provide student feedback.
drop view if exists magic44_scoring_content_differences;
drop view if exists magic44_scoring_details;
drop view if exists magic44_scoring_summary;
drop view if exists magic44_tally_correct;
drop view if exists magic44_tally_excess;
drop view if exists magic44_tally_missing;
drop view if exists magic44_tally_row_count;
drop procedure if exists magic44_evaluate_query;
drop procedure if exists magic44_evaluate_solutions;
drop function if exists magic44_category_logic;
drop function if exists magic44_gen_simple_template;
drop function if exists magic44_query_capture;
drop function if exists magic44_query_exists;
drop function if exists magic44_scoring_logic;
drop function if exists magic44_valid_row;
drop table if exists magic44_column_listing;
drop table if exists magic44_data_capture;

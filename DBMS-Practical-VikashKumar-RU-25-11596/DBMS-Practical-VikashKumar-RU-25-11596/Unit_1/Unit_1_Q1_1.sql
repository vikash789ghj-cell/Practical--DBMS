-- Name: Vikash Kumar
-- Roll Number: RU-25-11596
-- Unit: 1
-- Question: 1.1
-- Practical: University Database Blueprint

DROP SCHEMA IF EXISTS s1_1 CASCADE;
CREATE SCHEMA s1_1;
SET search_path TO s1_1;

-- Users, responsibilities, data and three-schema diagram: see Unit_1_Q1_1_design.md
CREATE TABLE department(dept_id SERIAL PRIMARY KEY, dept_name VARCHAR(60) NOT NULL UNIQUE);
CREATE TABLE student(student_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL, email VARCHAR(80) UNIQUE, dept_id INT NOT NULL REFERENCES department);
CREATE TABLE course(course_id VARCHAR(8) PRIMARY KEY, title VARCHAR(80) NOT NULL, credits INT CHECK(credits BETWEEN 1 AND 6), dept_id INT NOT NULL REFERENCES department);
CREATE TABLE enrollment(student_id INT REFERENCES student, course_id VARCHAR(8) REFERENCES course, semester INT, grade CHAR(2), PRIMARY KEY(student_id,course_id,semester));
INSERT INTO department(dept_name) VALUES ('Computer Science'),('Mathematics');
INSERT INTO student VALUES (1,'Asha','asha@uni.edu',1),(2,'Ravi','ravi@uni.edu',2);
INSERT INTO course VALUES ('CS101','DBMS',4,1),('MA101','Calculus',3,2);
INSERT INTO enrollment VALUES (1,'CS101',3,'A'),(2,'MA101',3,'B');
-- External level: a faculty view that hides email
CREATE VIEW faculty_view AS SELECT s.name, c.title, e.grade FROM enrollment e JOIN student s USING(student_id) JOIN course c USING(course_id);
SELECT * FROM faculty_view;
-- Logical independence: a new column does not break the view
ALTER TABLE student ADD COLUMN phone VARCHAR(15);
SELECT * FROM faculty_view;
-- Physical independence: a new index does not change the query
CREATE INDEX idx_student_name ON student(name);
SELECT * FROM faculty_view;

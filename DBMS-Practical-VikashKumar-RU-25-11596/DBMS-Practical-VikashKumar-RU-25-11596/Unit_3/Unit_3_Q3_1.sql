-- Name: Vikash Kumar
-- Roll Number: RU-25-11596
-- Unit: 3
-- Question: 3.1
-- Practical: Academic Records: DDL, DML and Constraints

DROP SCHEMA IF EXISTS s3_1 CASCADE;
CREATE SCHEMA s3_1;
SET search_path TO s3_1;

CREATE TABLE department(dept_id INT PRIMARY KEY, dept_name VARCHAR(40) NOT NULL UNIQUE);
CREATE TABLE student(student_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL, email VARCHAR(80) UNIQUE, age INT CHECK(age>=16), dept_id INT REFERENCES department);
CREATE TABLE faculty(faculty_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL, dept_id INT REFERENCES department);
CREATE TABLE course(course_id INT PRIMARY KEY, title VARCHAR(60) NOT NULL UNIQUE, credits INT CHECK(credits BETWEEN 1 AND 6), faculty_id INT REFERENCES faculty);
CREATE TABLE enrollment(student_id INT REFERENCES student, course_id INT REFERENCES course, marks INT CHECK(marks BETWEEN 0 AND 100), PRIMARY KEY(student_id,course_id));
CREATE TABLE temp_notes(id INT);
DROP TABLE temp_notes;
INSERT INTO department VALUES (1,'CS'),(2,'Maths'),(3,'Physics');
INSERT INTO student SELECT i, 'Student_'||i, 's'||i||'@uni.edu', 18+i%4, 1+i%3 FROM generate_series(1,8) i;
INSERT INTO faculty VALUES (1,'Dr. Sharma',1),(2,'Dr. Ali',1),(3,'Dr. Das',2),(4,'Dr. Roy',3);
INSERT INTO course VALUES (1,'DBMS',4,1),(2,'OS',4,2),(3,'Algebra',3,3),(4,'Calculus',3,3),(5,'Mechanics',4,4),(6,'Networks',3,2);
INSERT INTO enrollment VALUES (1,1,80),(1,2,75),(2,3,66),(2,4,70),(3,5,88),(4,1,91),(4,6,59),(5,3,45),(6,5,72),(7,2,83),(8,4,64),(8,6,77);
ALTER TABLE student ADD COLUMN phone VARCHAR(15);
ALTER TABLE student ALTER COLUMN name TYPE VARCHAR(100);
UPDATE enrollment SET marks=marks+5 WHERE course_id=3;
BEGIN;
DELETE FROM enrollment WHERE student_id=8 AND course_id=6;
COMMIT;
SELECT * FROM student;
SELECT * FROM enrollment ORDER BY 1,2;
-- The statements below MUST fail
INSERT INTO student VALUES (20,'Young','y@uni.edu',10,1);
INSERT INTO student VALUES (21,'Dup','s1@uni.edu',20,1);
INSERT INTO enrollment VALUES (1,3,150);
DELETE FROM department WHERE dept_id=1;

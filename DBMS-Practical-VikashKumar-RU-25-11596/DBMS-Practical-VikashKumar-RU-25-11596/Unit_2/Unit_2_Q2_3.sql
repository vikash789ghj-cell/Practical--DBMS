-- Name: Vikash Kumar
-- Roll Number: RU-25-11596
-- Unit: 2
-- Question: 2.3
-- Practical: Relational Algebra Query Workbench

DROP SCHEMA IF EXISTS s2_3 CASCADE;
CREATE SCHEMA s2_3;
SET search_path TO s2_3;

CREATE TABLE department(dept_id INT PRIMARY KEY, dept_name TEXT);
CREATE TABLE student(student_id INT PRIMARY KEY, name TEXT, dept_id INT REFERENCES department);
CREATE TABLE course(course_id TEXT PRIMARY KEY, title TEXT, dept_id INT REFERENCES department);
CREATE TABLE enrollment(student_id INT REFERENCES student, course_id TEXT REFERENCES course, grade CHAR(1), PRIMARY KEY(student_id,course_id));
INSERT INTO department VALUES (1,'CS'),(2,'Maths');
INSERT INTO student VALUES (1,'Asha',1),(2,'Ravi',1),(3,'Neha',2);
INSERT INTO course VALUES ('C1','DBMS',1),('C2','OS',1),('C3','Algebra',2),('C4','Statistics',2);
INSERT INTO enrollment VALUES (1,'C1','A'),(1,'C2','B'),(2,'C1','B'),(3,'C3','A');

-- 1) Students of CS:  pi name (sigma dept_name='CS' (STUDENT |x| DEPARTMENT))
SELECT * FROM department WHERE dept_name='CS';                              -- intermediate
SELECT name FROM student NATURAL JOIN department WHERE dept_name='CS';
-- 2) Enrolled in C1:  pi name (STUDENT |x| sigma course_id='C1' (ENROLLMENT))
SELECT * FROM enrollment WHERE course_id='C1';                              -- intermediate
SELECT name FROM student NATURAL JOIN enrollment WHERE course_id='C1';
-- 3) No enrolments:  pi course_id (COURSE) - pi course_id (ENROLLMENT)
SELECT course_id FROM course;                                               -- intermediate
SELECT DISTINCT course_id FROM enrollment;                                  -- intermediate
SELECT course_id FROM course EXCEPT SELECT course_id FROM enrollment;
-- 4) Every CS course:  pi student_id,course_id (ENROLLMENT) / pi course_id (sigma dept_id=1 (COURSE))
SELECT course_id FROM course WHERE dept_id=1;                               -- intermediate (divisor)
SELECT s.name FROM student s WHERE NOT EXISTS (
  SELECT course_id FROM course WHERE dept_id=1
  EXCEPT SELECT course_id FROM enrollment e WHERE e.student_id=s.student_id);
-- 5) C1 or C3:  pi student_id (sigma course_id='C1' (ENROLLMENT)) U pi student_id (sigma course_id='C3' (ENROLLMENT))
SELECT student_id FROM enrollment WHERE course_id='C1'
UNION SELECT student_id FROM enrollment WHERE course_id='C3';

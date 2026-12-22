-- Name: Vikash Kumar
-- Roll Number: RU-25-11596
-- Unit: 2
-- Question: 2.2
-- Practical: Relational Model, Keys and Integrity Constraints

DROP SCHEMA IF EXISTS s2_2 CASCADE;
CREATE SCHEMA s2_2;
SET search_path TO s2_2;

-- Candidate keys: student {student_id},{email}; subject {subject_id},{code}; exam {exam_id},{subject_id,exam_date};
-- question {question_id},{exam_id,q_no}; student_response {student_id,question_id}. The first listed is the primary key.
CREATE TABLE student(student_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL, email VARCHAR(80) NOT NULL UNIQUE);
CREATE TABLE subject(subject_id INT PRIMARY KEY, code VARCHAR(10) NOT NULL UNIQUE, title VARCHAR(60) NOT NULL);
CREATE TABLE exam(exam_id INT PRIMARY KEY, subject_id INT NOT NULL REFERENCES subject, exam_date DATE NOT NULL, UNIQUE(subject_id,exam_date));
CREATE TABLE question(question_id INT PRIMARY KEY, exam_id INT NOT NULL REFERENCES exam, q_no INT NOT NULL, text TEXT NOT NULL, correct_option CHAR(1) CHECK(correct_option IN ('A','B','C','D')), marks INT CHECK(marks>0), UNIQUE(exam_id,q_no));
CREATE TABLE student_response(student_id INT REFERENCES student, question_id INT REFERENCES question, chosen CHAR(1) CHECK(chosen IN ('A','B','C','D')), PRIMARY KEY(student_id,question_id));
INSERT INTO student VALUES (1,'Asha','asha@x.com'),(2,'Ravi','ravi@x.com');
INSERT INTO subject VALUES (1,'DB101','DBMS');
INSERT INTO exam VALUES (1,1,'2026-12-01');
INSERT INTO question VALUES (1,1,1,'Which key uniquely identifies a row?','A',2);
INSERT INTO student_response VALUES (1,1,'A'),(2,1,'B');
SELECT * FROM student_response;
-- The statements below MUST fail
INSERT INTO student VALUES (1,'Copy','copy@x.com');        -- entity integrity: duplicate primary key
INSERT INTO student_response VALUES (99,1,'A');            -- referential integrity: no student 99
UPDATE student_response SET chosen='Z' WHERE student_id=1; -- domain: only A-D allowed

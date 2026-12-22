-- Name: Vikash Kumar
-- Roll Number: RU-25-11596
-- Unit: 4
-- Question: 4.1
-- Practical: Functional Dependency and Candidate-Key Analyzer

DROP SCHEMA IF EXISTS s4_1 CASCADE;
CREATE SCHEMA s4_1;
SET search_path TO s4_1;

/* R(Student_ID, Student_Name, Dept_ID, Dept_Name, Course_ID, Course_Name, Faculty_ID, Faculty_Name, Grade)
FDs: Student_ID -> Student_Name, Dept_ID;  Dept_ID -> Dept_Name;  Course_ID -> Course_Name, Faculty_ID;
     Faculty_ID -> Faculty_Name;  Student_ID, Course_ID -> Grade
(Assumes one faculty member per course.)
{Student_ID}+ = {Student_ID, Student_Name, Dept_ID, Dept_Name}
{Course_ID}+  = {Course_ID, Course_Name, Faculty_ID, Faculty_Name}
{Student_ID, Course_ID}+ = all attributes
Candidate key: (Student_ID, Course_ID). It is the only one, since neither attribute appears on any right side.
It is chosen as primary key. A super key is any superset, e.g. (Student_ID, Course_ID, Grade).
Partial: Student_ID -> Student_Name, Dept_ID; Course_ID -> Course_Name, Faculty_ID.
Transitive: Student_ID -> Dept_ID -> Dept_Name; Course_ID -> Faculty_ID -> Faculty_Name. */
CREATE TABLE fd(lhs TEXT[], rhs TEXT[]);
INSERT INTO fd VALUES ('{student_id}','{student_name,dept_id}'),('{dept_id}','{dept_name}'),('{course_id}','{course_name,faculty_id}'),('{faculty_id}','{faculty_name}'),('{student_id,course_id}','{grade}');
CREATE FUNCTION closure(attrs TEXT[]) RETURNS TEXT[] LANGUAGE plpgsql AS $$
DECLARE result TEXT[] := attrs; f RECORD; changed BOOLEAN := TRUE;
BEGIN
  WHILE changed LOOP
    changed := FALSE;
    FOR f IN SELECT * FROM fd LOOP
      IF f.lhs <@ result AND NOT f.rhs <@ result THEN
        result := ARRAY(SELECT DISTINCT unnest(result || f.rhs)); changed := TRUE;
      END IF;
    END LOOP;
  END LOOP;
  RETURN result;
END $$;
SELECT closure('{student_id}');
SELECT closure('{course_id}');
SELECT closure('{student_id,course_id}');
SELECT cardinality(closure('{student_id,course_id}'))=9 AS is_super_key;

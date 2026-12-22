-- Name: Vikash Kumar
-- Roll Number: RU-25-11596
-- Unit: 5
-- Question: 5.1
-- Practical: PL/pgSQL Stored Procedure and Function Toolkit

DROP SCHEMA IF EXISTS s5_1 CASCADE;
CREATE SCHEMA s5_1;
SET search_path TO s5_1;

CREATE TABLE employee(emp_id INT PRIMARY KEY, name TEXT, dept TEXT, basic NUMERIC, allowance NUMERIC, deduction NUMERIC);
CREATE TABLE salary_transaction(txn_id SERIAL PRIMARY KEY, emp_id INT REFERENCES employee, pay_month DATE, net NUMERIC, UNIQUE(emp_id,pay_month));
INSERT INTO employee VALUES (1,'Asha','IT',50000,8000,3000),(2,'Ravi','IT',40000,5000,2000),(3,'Neha','HR',35000,4000,1500),(4,'Bad','IT',1000,0,5000);
CREATE FUNCTION net_salary(basic NUMERIC, allowance NUMERIC, deduction NUMERIC) RETURNS NUMERIC LANGUAGE plpgsql AS $$
BEGIN
  IF basic+allowance-deduction < 0 THEN RAISE EXCEPTION 'Net salary cannot be negative'; END IF;
  RETURN basic+allowance-deduction;
END $$;
CREATE PROCEDURE process_payroll(p_dept TEXT, p_month DATE) LANGUAGE plpgsql AS $$
DECLARE cur CURSOR FOR SELECT * FROM employee WHERE dept=p_dept ORDER BY emp_id; e employee%ROWTYPE; done INT := 0;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM employee WHERE dept=p_dept) THEN RAISE EXCEPTION 'Unknown department %', p_dept; END IF;
  OPEN cur;
  LOOP
    FETCH cur INTO e; EXIT WHEN NOT FOUND;
    BEGIN
      INSERT INTO salary_transaction(emp_id,pay_month,net) VALUES (e.emp_id,p_month,net_salary(e.basic,e.allowance,e.deduction));
      done := done+1;
    EXCEPTION
      WHEN unique_violation THEN RAISE NOTICE '% already paid', e.name;
      WHEN raise_exception THEN RAISE NOTICE 'Skipped %: %', e.name, SQLERRM;
    END;
  END LOOP;
  CLOSE cur;
  RAISE NOTICE '% employees paid', done;
END $$;
SELECT net_salary(1000,200,100);
CALL process_payroll('IT','2026-12-01');   -- valid, one bad record skipped
CALL process_payroll('IT','2026-12-01');   -- duplicates handled
CALL process_payroll('Sales','2026-12-01');-- MUST fail
SELECT * FROM salary_transaction;

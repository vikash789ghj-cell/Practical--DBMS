-- Name: Vikash Kumar
-- Roll Number: RU-25-11596
-- Unit: 1
-- Question: 1.2
-- Practical: Relational Database Design for a Clinic

DROP SCHEMA IF EXISTS s1_2 CASCADE;
CREATE SCHEMA s1_2;
SET search_path TO s1_2;

CREATE TABLE patient(patient_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL, dob DATE, phone VARCHAR(15) UNIQUE);
CREATE TABLE doctor(doctor_id INT PRIMARY KEY, name VARCHAR(60) NOT NULL, speciality VARCHAR(40));
CREATE TABLE appointment(appt_id INT PRIMARY KEY, patient_id INT NOT NULL REFERENCES patient, doctor_id INT NOT NULL REFERENCES doctor, appt_time TIMESTAMP NOT NULL, UNIQUE(doctor_id,appt_time));
CREATE TABLE prescription(presc_id INT PRIMARY KEY, appt_id INT NOT NULL REFERENCES appointment, medicine VARCHAR(60), dosage VARCHAR(40));
CREATE TABLE bill(bill_id INT PRIMARY KEY, appt_id INT UNIQUE NOT NULL REFERENCES appointment, amount NUMERIC(8,2) CHECK(amount>=0), paid BOOLEAN DEFAULT FALSE);
-- Sample rows are the database INSTANCE; the definitions above are the SCHEMA
INSERT INTO patient VALUES (1,'Meena','1990-04-12','9000000001'),(2,'Imran','1985-09-30','9000000002');
INSERT INTO doctor VALUES (10,'Dr. Rao','General'),(11,'Dr. Khan','Dermatology');
INSERT INTO appointment VALUES (100,1,10,'2026-01-10 10:00'),(101,2,11,'2026-01-10 11:00');
INSERT INTO prescription VALUES (1,100,'Paracetamol','As directed');
INSERT INTO bill VALUES (1,100,500,TRUE),(2,101,800,FALSE);
SELECT * FROM patient;
SELECT p.name patient, d.name doctor, a.appt_time, b.amount, b.paid FROM appointment a JOIN patient p USING(patient_id) JOIN doctor d USING(doctor_id) JOIN bill b USING(appt_id);
-- Data dictionary generated from the catalogue
SELECT table_name, column_name, data_type, is_nullable FROM information_schema.columns WHERE table_schema='s1_2' ORDER BY table_name, ordinal_position;

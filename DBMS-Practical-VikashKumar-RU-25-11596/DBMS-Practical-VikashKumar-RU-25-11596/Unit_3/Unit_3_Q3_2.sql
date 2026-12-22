-- Name: Vikash Kumar
-- Roll Number: RU-25-11596
-- Unit: 3
-- Question: 3.2
-- Practical: Retail Analytics Using Joins, Subqueries and Aggregates

DROP SCHEMA IF EXISTS s3_2 CASCADE;
CREATE SCHEMA s3_2;
SET search_path TO s3_2;

CREATE TABLE customer(customer_id INT PRIMARY KEY, name TEXT NOT NULL);
CREATE TABLE product(product_id INT PRIMARY KEY, name TEXT, category TEXT, price NUMERIC(8,2) CHECK(price>0));
CREATE TABLE orders(order_id INT PRIMARY KEY, customer_id INT REFERENCES customer, order_date DATE);
CREATE TABLE order_item(order_id INT REFERENCES orders, product_id INT REFERENCES product, quantity INT CHECK(quantity>0), PRIMARY KEY(order_id,product_id));
INSERT INTO customer VALUES (1,'Asha'),(2,'Ravi'),(3,'Neha'),(4,'Imran');
INSERT INTO product VALUES (1,'Laptop','Electronics',50000),(2,'Mouse','Electronics',500),(3,'Desk','Furniture',4000),(4,'Chair','Furniture',2500),(5,'Pen','Stationery',20);
INSERT INTO orders VALUES (1,1,'2026-01-05'),(2,2,'2026-01-20'),(3,1,'2026-02-11'),(4,3,'2026-03-02');
INSERT INTO order_item VALUES (1,1,1),(1,2,2),(2,3,1),(3,4,2),(4,2,3);
CREATE VIEW order_total AS SELECT o.order_id, o.customer_id, o.order_date, SUM(i.quantity*p.price) total FROM orders o JOIN order_item i USING(order_id) JOIN product p USING(product_id) GROUP BY o.order_id;
-- Customer-wise totals
SELECT c.name, COALESCE(SUM(t.total),0) total FROM customer c LEFT JOIN order_total t USING(customer_id) GROUP BY c.customer_id ORDER BY total DESC;
-- Products never ordered (correlated subquery)
SELECT name FROM product p WHERE NOT EXISTS (SELECT 1 FROM order_item i WHERE i.product_id=p.product_id);
-- Highest-value order (subquery)
SELECT * FROM order_total WHERE total=(SELECT MAX(total) FROM order_total);
-- Monthly revenue
SELECT TO_CHAR(order_date,'YYYY-MM') AS month, SUM(total) revenue FROM order_total GROUP BY 1 ORDER BY 1;
-- Category-wise sales above 1000
SELECT p.category, SUM(i.quantity*p.price) sales FROM order_item i JOIN product p USING(product_id) GROUP BY p.category HAVING SUM(i.quantity*p.price)>1000;
-- Customers spending above average
SELECT c.name, SUM(t.total) total FROM customer c JOIN order_total t USING(customer_id) GROUP BY c.customer_id
HAVING SUM(t.total) > (SELECT AVG(s) FROM (SELECT SUM(total) s FROM order_total GROUP BY customer_id) x);

-- Name: Vikash Kumar
-- Roll Number: RU-25-11596
-- Unit: 4
-- Question: 4.2
-- Practical: Normalization Case Study: 1NF to BCNF

DROP SCHEMA IF EXISTS s4_2 CASCADE;
CREATE SCHEMA s4_2;
SET search_path TO s4_2;

/* Flat table: (Order_ID, Order_Date, Customer_ID, Customer_Name, Customer_City, Product_ID, Product_Name, Unit_Price, Quantity)
Anomalies: insertion - a product cannot be added without an order; deletion - removing the only order loses the customer;
           update - a city change must be repeated on many rows.
FDs: Order_ID -> Order_Date, Customer_ID;  Customer_ID -> Customer_Name, Customer_City;
     Product_ID -> Product_Name, Unit_Price;  Order_ID, Product_ID -> Quantity
Candidate key: (Order_ID, Product_ID)
1NF: all values atomic, one product per row.
2NF: remove partial dependencies -> Orders(Order_ID, date, customer details), Product, Order_Item.
3NF: remove transitive dependency -> Customer split out of Orders.
BCNF: every determinant is a key in its table, so no further split is needed.
Lossless: each join is on the key of one side. Dependencies: every FD sits inside one table, so all are preserved.
Assumes unit price is fixed per product. */
CREATE TABLE flat(order_id INT, order_date DATE, customer_id INT, customer_name TEXT, customer_city TEXT, product_id INT, product_name TEXT, unit_price NUMERIC, quantity INT, PRIMARY KEY(order_id,product_id));
INSERT INTO flat VALUES (1,'2026-01-05',1,'Asha','Pune',10,'Pen',20,5),(1,'2026-01-05',1,'Asha','Pune',11,'Book',150,1),(2,'2026-01-09',2,'Ravi','Delhi',10,'Pen',20,2);
CREATE TABLE customer AS SELECT DISTINCT customer_id, customer_name, customer_city FROM flat;
ALTER TABLE customer ADD PRIMARY KEY(customer_id);
CREATE TABLE product AS SELECT DISTINCT product_id, product_name, unit_price FROM flat;
ALTER TABLE product ADD PRIMARY KEY(product_id);
CREATE TABLE orders AS SELECT DISTINCT order_id, order_date, customer_id FROM flat;
ALTER TABLE orders ADD PRIMARY KEY(order_id), ADD FOREIGN KEY(customer_id) REFERENCES customer;
CREATE TABLE order_item AS SELECT order_id, product_id, quantity FROM flat;
ALTER TABLE order_item ADD PRIMARY KEY(order_id,product_id), ADD FOREIGN KEY(order_id) REFERENCES orders, ADD FOREIGN KEY(product_id) REFERENCES product;
CREATE VIEW rebuilt AS SELECT order_id,order_date,customer_id,customer_name,customer_city,product_id,product_name,unit_price,quantity
  FROM order_item JOIN orders USING(order_id) JOIN customer USING(customer_id) JOIN product USING(product_id);
SELECT * FROM rebuilt ORDER BY 1,6;
-- Lossless check: both must return zero rows
SELECT * FROM flat EXCEPT SELECT * FROM rebuilt;
SELECT * FROM rebuilt EXCEPT SELECT * FROM flat;

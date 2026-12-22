-- Name: Vikash Kumar
-- Roll Number: RU-25-11596
-- Unit: 5
-- Question: 5.2
-- Practical: Automated Audit Trail Using Triggers

DROP SCHEMA IF EXISTS s5_2 CASCADE;
CREATE SCHEMA s5_2;
SET search_path TO s5_2;

CREATE TABLE product(product_id INT PRIMARY KEY, name TEXT, price NUMERIC CHECK(price>=0), stock INT CHECK(stock>=0));
CREATE TABLE product_audit(audit_id SERIAL PRIMARY KEY, product_id INT, operation TEXT, old_value JSONB, new_value JSONB, changed_at TIMESTAMPTZ DEFAULT now(), db_user TEXT);
CREATE FUNCTION audit_product() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = s5_2 AS $$
BEGIN
  INSERT INTO product_audit(product_id,operation,old_value,new_value,db_user)
  VALUES (OLD.product_id, TG_OP, to_jsonb(OLD), CASE WHEN TG_OP='UPDATE' THEN to_jsonb(NEW) END,
          COALESCE(NULLIF(current_setting('role'),'none'), session_user));
  RETURN NULL;
END $$;
CREATE TRIGGER trg_product_audit AFTER UPDATE OF price, stock OR DELETE ON product FOR EACH ROW EXECUTE FUNCTION audit_product();
INSERT INTO product VALUES (1,'Keyboard',900,20),(2,'Monitor',9000,5);
DO $$ DECLARE r TEXT; BEGIN
  FOREACH r IN ARRAY ARRAY['shop_admin','inventory_manager','readonly_auditor'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname=r) THEN EXECUTE format('CREATE ROLE %I', r); END IF;
  END LOOP;
END $$;
GRANT USAGE ON SCHEMA s5_2 TO shop_admin, inventory_manager, readonly_auditor;
GRANT ALL ON product TO shop_admin;
GRANT SELECT ON product_audit TO shop_admin, readonly_auditor;
GRANT SELECT, UPDATE(price,stock) ON product TO inventory_manager;
GRANT SELECT ON product TO readonly_auditor;
SET ROLE inventory_manager;
UPDATE product SET stock=18 WHERE product_id=1;   -- permitted
DELETE FROM product WHERE product_id=1;           -- MUST fail
RESET ROLE;
SET ROLE readonly_auditor;
SELECT * FROM product_audit;                      -- permitted
UPDATE product SET price=1 WHERE product_id=1;    -- MUST fail
RESET ROLE;
SET ROLE shop_admin;
DELETE FROM product WHERE product_id=2;           -- permitted
RESET ROLE;
SELECT * FROM product_audit ORDER BY audit_id;

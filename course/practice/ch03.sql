-- Step 1　空の帳簿を用意する
CREATE TABLE orders (id INT, amount INT) USING DELTA;
SELECT count(*) AS orders_received FROM orders;

-- Step 2　最初の注文を記録する
INSERT INTO orders VALUES (101, 1200);
INSERT INTO orders VALUES (102, 800);
SELECT count(*) AS n FROM orders;
SELECT id, amount FROM orders;

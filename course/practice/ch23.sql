-- Step 1　別々のコミットで追記する
INSERT INTO orders VALUES (104,'Ueno',500);
INSERT INTO orders VALUES (105,'Ueno',900);
DESCRIBE DETAIL orders;

-- Step 2　まとめた後の状態を測る
INSERT INTO orders VALUES (106,'Kanda',100);
OPTIMIZE orders;
DESCRIBE DETAIL orders;
SELECT count(*) AS n, sum(amount) AS yen FROM orders;

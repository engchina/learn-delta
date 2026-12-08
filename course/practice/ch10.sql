-- Step 1　出発点の版を調べる
DESCRIBE HISTORY orders;

-- Step 2　金額訂正の記録を探す
UPDATE orders SET amount = 850 WHERE id = 102;
DESCRIBE HISTORY orders;

INSERT INTO orders VALUES (104,'Ueno',500);
DESCRIBE HISTORY orders;

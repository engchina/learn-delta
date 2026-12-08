-- Step 1　誤更新を観察する
UPDATE orders SET amount = 0;
SELECT count(*) AS n, sum(amount) AS yen FROM orders;

-- Step 2　初期データの版を復元する
RESTORE TABLE orders TO VERSION AS OF 1;
SELECT sum(amount) AS yen FROM orders;
DESCRIBE HISTORY orders;

SELECT sum(amount) AS mistaken_total FROM orders VERSION AS OF 2;

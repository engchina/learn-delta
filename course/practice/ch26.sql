-- Step 1　版を固定して件数を取る
SELECT count(*) AS report_rows FROM orders VERSION AS OF 1;

-- Step 2　到着後に二つの集計を比較する
INSERT INTO orders VALUES (104,'Ueno',500);
SELECT 'closing' AS basis, sum(amount) AS yen
FROM orders VERSION AS OF 1
UNION ALL
SELECT 'current', sum(amount) FROM orders ORDER BY basis;

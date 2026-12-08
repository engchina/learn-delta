-- Step 1　更新に順位をつける
CREATE TEMP VIEW ranked AS
SELECT *, row_number() OVER
 (PARTITION BY id ORDER BY seq DESC) AS pos
FROM VALUES (102,1,830),(102,2,850),(102,3,870) AS e(id,seq,amount);
SELECT * FROM ranked ORDER BY pos;

-- Step 2　最新版だけを反映する
MERGE INTO orders t USING
 (SELECT * FROM ranked WHERE pos = 1) s ON t.id = s.id
WHEN MATCHED THEN UPDATE SET amount = s.amount;
SELECT id, amount FROM orders WHERE id = 102;

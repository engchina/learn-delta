-- Step 1　受信した明細を準備する
CREATE TEMP VIEW incoming AS
SELECT * FROM VALUES (102,'Ueno',850),(104,'Ueno',500)
AS t(id,shop,amount);
SELECT * FROM incoming ORDER BY id;

-- Step 2　照合して取り込む
MERGE INTO orders t USING incoming s ON t.id = s.id
WHEN MATCHED THEN UPDATE SET amount = s.amount
WHEN NOT MATCHED THEN INSERT *;
SELECT id, amount FROM orders ORDER BY id;

DESCRIBE HISTORY orders;

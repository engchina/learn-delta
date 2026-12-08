-- Step 1　保存先に更新番号を持たせる
CREATE TABLE ledger USING DELTA AS
SELECT 102 AS id, 850 AS amount, 2 AS rev;
SELECT * FROM ledger;

-- Step 2　古い訂正と新しい訂正を試す
MERGE INTO ledger t USING (SELECT 102 id, 830 amount, 1 rev) s
ON t.id = s.id WHEN MATCHED AND s.rev > t.rev
THEN UPDATE SET *;
SELECT * FROM ledger;
MERGE INTO ledger t USING (SELECT 102 id, 870 amount, 3 rev) s
ON t.id = s.id WHEN MATCHED AND s.rev > t.rev
THEN UPDATE SET *;
SELECT * FROM ledger;

MERGE INTO ledger t USING (SELECT 102 id, 850 amount, 2 rev) s
ON t.id = s.id WHEN MATCHED AND s.rev > t.rev
THEN UPDATE SET *;
SELECT * FROM ledger;

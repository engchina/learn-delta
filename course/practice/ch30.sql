-- Step 1　締め対象の伝票を取り込む
MERGE INTO orders t USING
 (SELECT * FROM VALUES (101,'Kanda',1300),(104,'Ueno',500)
  AS v(id,shop,amount)) s ON t.id = s.id
WHEN MATCHED THEN UPDATE SET amount = s.amount
WHEN NOT MATCHED THEN INSERT *;
DESCRIBE HISTORY orders;

-- Step 2　締め報告と検算を残す
SELECT shop, count(*) AS n, sum(amount) AS yen
FROM orders VERSION AS OF 2 GROUP BY shop ORDER BY shop;
SELECT count(*) AS slips, sum(amount) AS total_yen
FROM orders VERSION AS OF 2;

INSERT INTO orders VALUES (105,'Kanda',700);
SELECT sum(amount) AS closing FROM orders VERSION AS OF 2;
SELECT sum(amount) AS current_yen FROM orders;

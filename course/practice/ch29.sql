-- Step 1　受信原本を保管する
CREATE TABLE bronze USING DELTA AS
SELECT * FROM orders UNION ALL SELECT 104,'Ueno',NULL
UNION ALL SELECT 105,'Kanda',-1;
SELECT count(*) AS received, count(amount) AS priced FROM bronze;

-- Step 2　検査済みの明細から売上を作る
CREATE TABLE silver USING DELTA AS
SELECT * FROM bronze WHERE amount IS NOT NULL AND amount >= 0;
CREATE TABLE gold USING DELTA AS
SELECT shop, sum(amount) AS yen FROM silver GROUP BY shop;
SELECT * FROM gold ORDER BY shop;
SELECT id, shop FROM bronze WHERE amount IS NULL OR amount < 0;

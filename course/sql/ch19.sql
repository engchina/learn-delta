-- Step 1　集計用の表を作る
CREATE TABLE daily (shop STRING, yen BIGINT) USING DELTA;
INSERT OVERWRITE daily
SELECT shop, sum(amount) FROM orders GROUP BY shop;
SELECT * FROM daily ORDER BY shop;

-- Step 2　同じ入力で締め直す
INSERT OVERWRITE daily
SELECT shop, sum(amount) FROM orders GROUP BY shop;
SELECT count(*) AS shops, sum(yen) AS total FROM daily;

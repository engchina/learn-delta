-- Step 1　金額を計算する
SELECT (1200 * 2) + 300 AS yen;

-- Step 2　表に名前をつける
SELECT shop, yen
FROM VALUES ('Kanda', 2400) AS sales(shop, yen);

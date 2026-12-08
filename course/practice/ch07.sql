-- Step 1　店ごとにまとめる
SELECT shop, count(*) AS n, sum(amount) AS yen
FROM orders GROUP BY shop HAVING sum(amount) >= 1000 ORDER BY shop;

-- Step 2　全店の売上と突き合わせる
SELECT sum(amount) AS total_yen FROM orders;

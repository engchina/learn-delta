-- Step 1　入れ替え前の小計を控える
SELECT shop, sum(amount) AS yen
FROM orders GROUP BY shop ORDER BY shop;

-- Step 2　上野店を確定版に差し替える
INSERT INTO orders REPLACE WHERE shop = 'Ueno'
SELECT * FROM VALUES (105,'Ueno',900) AS v(id,shop,amount);
SELECT id, shop, amount FROM orders ORDER BY id;

SELECT shop, sum(amount) AS yen FROM orders GROUP BY shop ORDER BY shop;

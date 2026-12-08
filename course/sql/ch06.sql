-- Step 1　到着前の数字を控える
SELECT count(*) AS n, sum(amount) AS yen FROM orders;

-- Step 2　注文を 1 件足す
INSERT INTO orders (id, shop, amount)
VALUES (104, 'Ueno', 500);
SELECT count(*) AS n, sum(amount) AS yen FROM orders;

-- Step 1　新しい列の初期状態を見る
ALTER TABLE orders ADD COLUMNS (delivery STRING);
SELECT id, delivery FROM orders ORDER BY id;

-- Step 2　受け取り方法が判明した行を埋める
UPDATE orders SET delivery = 'pickup' WHERE id = 101;
SELECT id FROM orders WHERE delivery IS NOT NULL ORDER BY id;

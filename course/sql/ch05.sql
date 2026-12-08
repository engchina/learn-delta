-- Step 1　店名で絞る
SELECT id, amount FROM orders
WHERE shop = 'Kanda' ORDER BY id;

-- Step 2　境界の金額を含める
SELECT id, amount FROM orders
WHERE shop = 'Kanda' AND amount >= 2000;

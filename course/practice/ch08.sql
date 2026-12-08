-- Step 1　対象を 1 件に絞る
SELECT id, amount FROM orders WHERE id = 102;

-- Step 2　訂正して全件を照合する
UPDATE orders SET amount = 850 WHERE id = 102 AND amount = 800;
SELECT id, amount FROM orders ORDER BY id;

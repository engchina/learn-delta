-- Step 1　変更の記録を始める
ALTER TABLE orders SET TBLPROPERTIES
('delta.enableChangeDataFeed' = 'true');
UPDATE orders SET amount = 850 WHERE id = 102;
DESCRIBE HISTORY orders;

-- Step 2　訂正前と訂正後を並べる
SELECT id, amount, _change_type, _commit_version
FROM table_changes('orders', 3, 3)
WHERE _change_type = 'update_postimage' ORDER BY amount;

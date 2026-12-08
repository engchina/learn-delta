-- Step 1　二つの到着を別々の版にする
ALTER TABLE orders SET TBLPROPERTIES
('delta.enableChangeDataFeed' = 'true');
INSERT INTO orders VALUES (104,'Ueno',500);
INSERT INTO orders VALUES (105,'Kanda',900);
SELECT id, _commit_version FROM table_changes('orders',3,3);

-- Step 2　処理済みの次の版から読む
SELECT id, _commit_version FROM table_changes('orders',3,4);

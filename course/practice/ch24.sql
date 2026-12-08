-- Step 1　取り消し前の注文を読む
DELETE FROM orders WHERE id = 102;
SELECT id, amount FROM orders VERSION AS OF 1 WHERE id = 102;

-- Step 2　削除候補だけを調べる
ALTER TABLE orders SET TBLPROPERTIES
('delta.deletedFileRetentionDuration' = 'interval 7 days');
VACUUM orders DRY RUN;
SELECT count(*) AS current_orders FROM orders;

SELECT count(*) AS previous_orders FROM orders VERSION AS OF 1;

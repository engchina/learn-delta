-- Step 1　小さな更新をコミットする
UPDATE orders SET amount = 850 WHERE id = 102;
DESCRIBE HISTORY orders;

-- Step 2　版 2 の JSON を読む
CREATE TEMP VIEW actions USING json OPTIONS
(path '${lab.orders}/_delta_log/00000000000000000002.json');
SELECT count(add.path) AS added_files,
       count(remove.path) AS removed_files FROM actions;

SELECT count(*) AS corrected_orders FROM orders WHERE id = 102;

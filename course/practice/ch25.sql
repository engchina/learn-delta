-- Step 1　現在の要件を控える
DESCRIBE DETAIL orders;

-- Step 2　制約を追加して比較する
ALTER TABLE orders ADD CONSTRAINT nonnegative
CHECK (amount >= 0);
DESCRIBE DETAIL orders;

SHOW TBLPROPERTIES orders;

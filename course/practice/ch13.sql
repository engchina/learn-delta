-- Step 1　既存の違反を数える
SELECT count(*) AS violations FROM orders
WHERE amount IS NULL OR amount < 0;

-- Step 2　金額を検査する制約を登録する
ALTER TABLE orders ADD CONSTRAINT amount_valid
CHECK (amount IS NOT NULL AND amount >= 0);
-- expect-check amount_valid
INSERT INTO orders VALUES (104, 'Ueno', -1);
SELECT id, amount FROM orders WHERE id = 104;
SELECT count(*) AS n, sum(amount) AS yen FROM orders;

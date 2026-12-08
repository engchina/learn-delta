-- Step 1　金額を訂正する
UPDATE orders SET amount = 850 WHERE id = 102;
SELECT amount FROM orders WHERE id = 102;

-- Step 2　版を指定して照会する
SELECT amount FROM orders VERSION AS OF 1
WHERE id = 102;

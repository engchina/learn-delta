-- Step 1　注文を番号順に並べる
SELECT id, shop, amount FROM orders ORDER BY id;

-- Step 2　番号だけを取り出す
SELECT id, shop FROM orders ORDER BY id;

-- Step 1　取り消しの対象を読む
SELECT * FROM orders WHERE id = 102;

-- Step 2　取り消し後の帳簿を調べる
DELETE FROM orders WHERE id = 102;
SELECT count(*) AS n, sum(amount) AS yen FROM orders;

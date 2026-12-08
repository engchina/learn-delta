-- Step 1　店舗で分割して書く
CREATE TABLE by_shop USING DELTA PARTITIONED BY (shop)
AS SELECT * FROM orders;
SELECT DISTINCT regexp_extract(input_file_name(),
 'shop=([^/]+)', 1) AS directory FROM by_shop ORDER BY directory;

-- Step 2　一つの店を読む
SELECT id, amount FROM by_shop
WHERE shop = 'Kanda' ORDER BY id;

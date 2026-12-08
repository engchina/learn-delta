-- Step 1　店舗マスターを作る
CREATE TEMP VIEW shops AS
SELECT * FROM VALUES ('Kanda','神田店'),('Ueno','上野店') AS m(shop,label);
SELECT * FROM shops;

-- Step 2　未登録の店を残したまま結合する
SELECT o.id, coalesce(m.label,'未登録') AS store
FROM orders o LEFT JOIN shops m ON o.shop = m.shop
ORDER BY o.id;

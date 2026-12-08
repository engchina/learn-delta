# 全 30 章の実行記録

WSL 2 の Ubuntu で PySpark 4.3.0 と Delta Lake 4.5.0 RC1 を使い、全 30 章の本文と第 2 ～ 30 章の練習を実行しました。各章は専用のデータベースで検証しています。以下は実行時の HTML 記録と SQL の照合結果です。

## インストールの確認範囲

今回の移行では、新しい仮想環境で依存関係の導入と pip check、同梱 JAR の SHA-256 を確認しました。以下は Windows・Ubuntu の初回準備を含む旧環境での検証記録です。

- Windows 側の一覧で Ubuntu-24.04 が Running、VERSION が 2 であることを確認しました。WSL の新規インストールと再起動は既設の端末では実行していません。
- 提供された Ubuntu の端末記録で、第 1 章の `sudo apt install -y git curl nano python3-venv openjdk-21-jdk-headless` の完了を確認しました。git、curl、nano は導入済みで、JDK と venv 関連の計 5 パッケージが新たに入りました。`sudo apt update` の実行記録は未確認です。
- 導入後、新しい作業ディレクトリで `python3 -m venv .venv` を実行し、Python 3.12.3 と pip 24.0 が使えることを確認しました。この環境で requirements.txt の依存関係を導入し、準備済みの JAR を使って第 2 章を実行すると、最初の SQL は 2400 を返しました。
- 新しいクローンと仮想環境で pip による依存関係の導入、JAR のダウンロード、Java と Python の版、Spark の起動を実際に確認しました。別のクローンで ensurepip のエラーを再現し、付録の pip.pyz による復旧後、第 1・2 章を実行しました。

## 第1章　Ubuntu に実習環境を整える

### 本文

```text
uname -r
```

```text
6.18.58.1-microsoft-standard-WSL2
```

```text
python --version
```

```text
Python 3.12.3
```

```text
java --version
```

```text
openjdk 21.0.13.1 2026-11-17
```

```text
インストール済みパッケージのバージョン
```

```text
pyspark  4.3.0
delta-spark  4.5.0rc1.dev0
```

## 第2章　計算を一つ、Spark に頼んでみる

### 本文

```sql
SELECT 1200 * 2 AS yen;
```

```text
yen
2400
```

```sql
SELECT shop, yen
FROM VALUES ('Kanda', 2400) AS sales(shop, yen);
```

```text
shop   yen
Kanda  2400
```

### 章末の練習

[実行した SQL](../course/practice/ch02.sql)

ステップ 1

```text
yen
2700
```

ステップ 2

```text
shop   yen
Kanda  2400
```

## 第3章　最初の Delta テーブルを作る

### 本文

```sql
CREATE TABLE orders (id INT, amount INT) USING DELTA;
SELECT count(*) AS orders_received FROM orders;
```

```text
orders_received
0
```

```sql
INSERT INTO orders VALUES (101, 1200);
SELECT id, amount FROM orders;
```

```text
id   amount
101  1200
```

### 章末の練習

[実行した SQL](../course/practice/ch03.sql)

ステップ 1

```text
orders_received
0
```

ステップ 2

```text
n
2

id   amount
101  1200
102  800
```

## 第4章　注文帳から必要な列を取り出す

### 本文

```sql
SELECT id, shop, amount FROM orders ORDER BY id;
```

```text
id   shop   amount
101  Kanda  1200
102  Ueno   800
103  Kanda  2000
```

```sql
SELECT id FROM orders ORDER BY id;
```

```text
id
101
102
103
```

### 章末の練習

[実行した SQL](../course/practice/ch04.sql)

ステップ 1

```text
id   shop   amount
101  Kanda  1200
102  Ueno   800
103  Kanda  2000
```

ステップ 2

```text
id   shop
101  Kanda
102  Ueno
103  Kanda
```

## 第5章　条件に合う注文を探す

### 本文

```sql
SELECT id, amount FROM orders
WHERE shop = 'Kanda' ORDER BY id;
```

```text
id   amount
101  1200
103  2000
```

```sql
SELECT id, amount FROM orders
WHERE shop = 'Kanda' AND amount >= 2000;
```

```text
id   amount
103  2000
```

### 章末の練習

[実行した SQL](../course/practice/ch05.sql)

ステップ 1

```text
id   amount
101  1200
103  2000
```

ステップ 2

```text
id   amount
102  800
```

## 第6章　届いた注文を追記する

### 本文

```sql
SELECT count(*) AS n, sum(amount) AS yen FROM orders;
```

```text
n  yen
3  4000
```

```sql
INSERT INTO orders (id, shop, amount)
VALUES (104, 'Ueno', 500);
SELECT count(*) AS n, sum(amount) AS yen FROM orders;
```

```text
n  yen
4  4500
```

### 章末の練習

[実行した SQL](../course/practice/ch06.sql)

ステップ 1

```text
n  yen
3  4000
```

ステップ 2

```text
n  yen
4  4650
```

## 第7章　店ごとの売上を締める

### 本文

```sql
SELECT shop, count(*) AS n, sum(amount) AS yen
FROM orders GROUP BY shop ORDER BY shop;
```

```text
shop   n  yen
Kanda  2  3200
Ueno   1  800
```

```sql
SELECT sum(amount) AS total_yen FROM orders;
```

```text
total_yen
4000
```

### 章末の練習

[実行した SQL](../course/practice/ch07.sql)

ステップ 1

```text
shop   n  yen
Kanda  2  3200
```

ステップ 2

```text
total_yen
4000
```

## 第8章　入力を間違えた金額を直す

### 本文

```sql
SELECT id, amount FROM orders WHERE id = 102;
```

```text
id   amount
102  800
```

```sql
UPDATE orders SET amount = 850 WHERE id = 102;
SELECT id, amount FROM orders ORDER BY id;
```

```text
id   amount
101  1200
102  850
103  2000
```

### 章末の練習

[実行した SQL](../course/practice/ch08.sql)

ステップ 1

```text
id   amount
102  800
```

ステップ 2

```text
id   amount
101  1200
102  850
103  2000
```

## 第9章　取り消された注文を除く

### 本文

```sql
SELECT * FROM orders WHERE id = 102;
```

```text
id   shop  amount
102  Ueno  800
```

```sql
DELETE FROM orders WHERE id = 102;
SELECT count(*) AS n, sum(amount) AS yen FROM orders;
```

```text
n  yen
2  3200
```

### 章末の練習

[実行した SQL](../course/practice/ch09.sql)

ステップ 1

```text
id   shop  amount
102  Ueno  800
```

ステップ 2

```text
n  yen
2  2000
```

## 第10章　帳簿の変更履歴をたどる

### 本文

```sql
DESCRIBE HISTORY orders;
```

```text
version  operation
0        CREATE TABLE
1        WRITE
```

```sql
UPDATE orders SET amount = 850 WHERE id = 102;
DESCRIBE HISTORY orders;
```

```text
version  operation
0        CREATE TABLE
1        WRITE
2        UPDATE
```

### 章末の練習

[実行した SQL](../course/practice/ch10.sql)

ステップ 1

```text
version  operation
0        CREATE TABLE
1        WRITE
```

ステップ 2

```text
version  operation
0        CREATE TABLE
1        WRITE
2        UPDATE

version  operation
0        CREATE TABLE
1        WRITE
2        UPDATE
3        WRITE
```

## 第11章　昨日の状態を読み返す

### 本文

```sql
UPDATE orders SET amount = 850 WHERE id = 102;
SELECT amount FROM orders WHERE id = 102;
```

```text
amount
850
```

```sql
SELECT amount FROM orders VERSION AS OF 1
WHERE id = 102;
```

```text
amount
800
```

### 章末の練習

[実行した SQL](../course/practice/ch11.sql)

ステップ 1

```text
amount
850
```

ステップ 2

```text
amount
（0 件）
```

## 第12章　配送方法の列を追加する

### 本文

```sql
ALTER TABLE orders ADD COLUMNS (delivery STRING);
SELECT id, delivery FROM orders ORDER BY id;
```

```text
id   delivery
101  NULL
102  NULL
103  NULL
```

```sql
UPDATE orders SET delivery = 'pickup' WHERE id = 101;
SELECT id FROM orders WHERE delivery IS NULL ORDER BY id;
```

```text
id
102
103
```

### 章末の練習

[実行した SQL](../course/practice/ch12.sql)

ステップ 1

```text
id   delivery
101  NULL
102  NULL
103  NULL
```

ステップ 2

```text
id
101
```

## 第13章　金額の条件をテーブルに持たせる

### 本文

```sql
SELECT count(*) AS violations FROM orders
WHERE amount IS NULL OR amount < 0;
```

```text
violations
0
```

```sql
ALTER TABLE orders ADD CONSTRAINT amount_valid
CHECK (amount IS NOT NULL AND amount >= 0);
INSERT INTO orders VALUES (104, 'Ueno', 0);
SELECT id, amount FROM orders WHERE id = 104;
```

```text
id   amount
104  0
```

### 章末の練習

[実行した SQL](../course/practice/ch13.sql)

書き込みが拒否された後、同じ実行で次の 2 文を実行しました。

```sql
SELECT id, amount FROM orders WHERE id = 104;
SELECT count(*) AS n, sum(amount) AS yen FROM orders;
```

```text
制約 amount_valid により書き込みが拒否されました。

id  amount
（0 件）

n  yen
3  4000
```

## 第14章　新規注文と訂正を一度に取り込む

### 本文

```sql
CREATE TEMP VIEW incoming AS
SELECT * FROM VALUES (102,'Ueno',850),(104,'Ueno',500)
AS t(id,shop,amount);
SELECT * FROM incoming ORDER BY id;
```

```text
id   shop  amount
102  Ueno  850
104  Ueno  500
```

```sql
MERGE INTO orders t USING incoming s ON t.id = s.id
WHEN MATCHED THEN UPDATE SET amount = s.amount
WHEN NOT MATCHED THEN INSERT *;
SELECT id, amount FROM orders ORDER BY id;
```

```text
id   amount
101  1200
102  850
103  2000
104  500
```

### 章末の練習

[実行した SQL](../course/practice/ch14.sql)

ステップ 1

```text
id   shop  amount
102  Ueno  850
104  Ueno  500
```

ステップ 2

```text
id   amount
101  1200
102  850
103  2000
104  500

version  operation
0        CREATE TABLE
1        WRITE
2        MERGE
```

## 第15章　同じ注文の更新順を決める

### 本文

```sql
CREATE TEMP VIEW ranked AS
SELECT *, row_number() OVER
 (PARTITION BY id ORDER BY seq DESC) AS pos
FROM VALUES (102,1,830),(102,2,850) AS e(id,seq,amount);
SELECT * FROM ranked ORDER BY pos;
```

```text
id   seq  amount  pos
102  2    850     1
102  1    830     2
```

```sql
MERGE INTO orders t USING
 (SELECT * FROM ranked WHERE pos = 1) s ON t.id = s.id
WHEN MATCHED THEN UPDATE SET amount = s.amount;
SELECT id, amount FROM orders WHERE id = 102;
```

```text
id   amount
102  850
```

### 章末の練習

[実行した SQL](../course/practice/ch15.sql)

ステップ 1

```text
id   seq  amount  pos
102  3    870     1
102  2    850     2
102  1    830     3
```

ステップ 2

```text
id   amount
102  870
```

## 第16章　店名をマスターと突き合わせる

### 本文

```sql
CREATE TEMP VIEW shops AS
SELECT * FROM VALUES ('Kanda','神田店') AS m(shop,label);
SELECT * FROM shops;
```

```text
shop   label
Kanda  神田店
```

```sql
SELECT o.id, coalesce(m.label,'未登録') AS store
FROM orders o LEFT JOIN shops m ON o.shop = m.shop
ORDER BY o.id;
```

```text
id   store
101  神田店
102  未登録
103  神田店
```

### 章末の練習

[実行した SQL](../course/practice/ch16.sql)

ステップ 1

```text
shop   label
Kanda  神田店
Ueno   上野店
```

ステップ 2

```text
id   store
101  神田店
102  上野店
103  神田店
```

## 第17章　店舗別のパーティションを試す

### 本文

```sql
CREATE TABLE by_shop USING DELTA PARTITIONED BY (shop)
AS SELECT * FROM orders;
SELECT DISTINCT regexp_extract(input_file_name(),
 'shop=([^/]+)', 1) AS directory FROM by_shop ORDER BY directory;
```

```text
directory
Kanda
Ueno
```

```sql
SELECT id, amount FROM by_shop
WHERE shop = 'Kanda' ORDER BY id;
```

```text
id   amount
101  1200
103  2000
```

### 章末の練習

[実行した SQL](../course/practice/ch17.sql)

ステップ 1

```text
directory
Kanda
Ueno
```

ステップ 2

```text
id   amount
102  800
```

## 第18章　一つの店舗だけを入れ替える

### 本文

```sql
SELECT shop, sum(amount) AS yen
FROM orders GROUP BY shop ORDER BY shop;
```

```text
shop   yen
Kanda  3200
Ueno   800
```

```sql
INSERT INTO orders REPLACE WHERE shop = 'Ueno'
SELECT * FROM VALUES (105,'Ueno',900) AS v(id,shop,amount);
SELECT id, shop, amount FROM orders ORDER BY id;
```

```text
id   shop   amount
101  Kanda  1200
103  Kanda  2000
105  Ueno   900
```

### 章末の練習

[実行した SQL](../course/practice/ch18.sql)

ステップ 1

```text
shop   yen
Kanda  3200
Ueno   800
```

ステップ 2

```text
id   shop   amount
101  Kanda  1200
103  Kanda  2000
105  Ueno   900

shop   yen
Kanda  3200
Ueno   900
```

## 第19章　売上表を同じ入力から作り直す

### 本文

```sql
CREATE TABLE daily (shop STRING, yen BIGINT) USING DELTA;
INSERT OVERWRITE daily
SELECT shop, sum(amount) FROM orders GROUP BY shop;
SELECT * FROM daily ORDER BY shop;
```

```text
shop   yen
Kanda  3200
Ueno   800
```

```sql
INSERT OVERWRITE daily
SELECT shop, sum(amount) FROM orders GROUP BY shop;
SELECT count(*) AS shops, sum(yen) AS total FROM daily;
```

```text
shops  total
2      4000
```

### 章末の練習

[実行した SQL](../course/practice/ch19.sql)

ステップ 1

```text
shop   yen
Kanda  3200
Ueno   800
```

ステップ 2

```text
shops  total
4      8000
```

## 第20章　誤った更新を復元する

### 本文

```sql
UPDATE orders SET amount = 0;
SELECT count(*) AS n, sum(amount) AS yen FROM orders;
```

```text
n  yen
3  0
```

```sql
RESTORE TABLE orders TO VERSION AS OF 1;
SELECT sum(amount) AS yen FROM orders;
DESCRIBE HISTORY orders;
```

```text
yen
4000

version  operation
0        CREATE TABLE
1        WRITE
2        UPDATE
3        RESTORE
```

### 章末の練習

[実行した SQL](../course/practice/ch20.sql)

ステップ 1

```text
n  yen
3  0
```

ステップ 2

```text
yen
4000

version  operation
0        CREATE TABLE
1        WRITE
2        UPDATE
3        RESTORE

mistaken_total
0
```

## 第21章　コミットの中の add と remove を読む

### 本文

```sql
UPDATE orders SET amount = 850 WHERE id = 102;
DESCRIBE HISTORY orders;
```

```text
version  operation
0        CREATE TABLE
1        WRITE
2        UPDATE
```

```sql
CREATE TEMP VIEW actions USING json OPTIONS
(path '${lab.orders}/_delta_log/00000000000000000002.json');
SELECT count(add.path) AS added_files,
       count(remove.path) AS removed_files FROM actions;
```

```text
added_files  removed_files
1            1
```

### 章末の練習

[実行した SQL](../course/practice/ch21.sql)

ステップ 1

```text
version  operation
0        CREATE TABLE
1        WRITE
2        UPDATE
```

ステップ 2

```text
added_files  removed_files
1            1

corrected_orders
1
```

## 第22章　変更データフィードで訂正を届ける

### 本文

```sql
ALTER TABLE orders SET TBLPROPERTIES
('delta.enableChangeDataFeed' = 'true');
UPDATE orders SET amount = 850 WHERE id = 102;
DESCRIBE HISTORY orders;
```

```text
version  operation
0        CREATE TABLE
1        WRITE
2        SET TBLPROPERTIES
3        UPDATE
```

```sql
SELECT id, amount, _change_type, _commit_version
FROM table_changes('orders', 3, 3) ORDER BY amount;
```

```text
id   amount  _change_type      _commit_version
102  800     update_preimage   3
102  850     update_postimage  3
```

### 章末の練習

[実行した SQL](../course/practice/ch22.sql)

ステップ 1

```text
version  operation
0        CREATE TABLE
1        WRITE
2        SET TBLPROPERTIES
3        UPDATE
```

ステップ 2

```text
id   amount  _change_type      _commit_version
102  850     update_postimage  3
```

## 第23章　小さなファイルをまとめる

### 本文

```sql
INSERT INTO orders VALUES (104,'Ueno',500);
INSERT INTO orders VALUES (105,'Ueno',900);
DESCRIBE DETAIL orders;
```

```text
format  numFiles  minReaderVersion  minWriterVersion
delta   4         1                 2
```

```sql
OPTIMIZE orders;
DESCRIBE DETAIL orders;
SELECT count(*) AS n, sum(amount) AS yen FROM orders;
```

```text
format  numFiles  minReaderVersion  minWriterVersion
delta   1         1                 2

n  yen
5  5400
```

### 章末の練習

[実行した SQL](../course/practice/ch23.sql)

ステップ 1

```text
format  numFiles  minReaderVersion  minWriterVersion
delta   4         1                 2
```

ステップ 2

```text
format  numFiles  minReaderVersion  minWriterVersion
delta   1         1                 2

n  yen
6  5500
```

## 第24章　古いファイルの保持期間を確かめる

### 本文

```sql
DELETE FROM orders WHERE id = 102;
SELECT id, amount FROM orders VERSION AS OF 1 WHERE id = 102;
```

```text
id   amount
102  800
```

```sql
ALTER TABLE orders SET TBLPROPERTIES
('delta.deletedFileRetentionDuration' = 'interval 7 days');
VACUUM orders DRY RUN;
SELECT count(*) AS current_orders FROM orders;
```

```text
path
（0 件）

current_orders
2
```

### 章末の練習

[実行した SQL](../course/practice/ch24.sql)

ステップ 1

```text
id   amount
102  800
```

ステップ 2

```text
path
（0 件）

current_orders
2

previous_orders
3
```

## 第25章　プロトコルと機能の互換性を調べる

### 本文

```sql
DESCRIBE DETAIL orders;
```

```text
format  numFiles  minReaderVersion  minWriterVersion
delta   2         1                 2
```

```sql
ALTER TABLE orders ADD CONSTRAINT nonnegative
CHECK (amount >= 0);
DESCRIBE DETAIL orders;
```

```text
format  numFiles  minReaderVersion  minWriterVersion
delta   2         1                 3
```

### 章末の練習

[実行した SQL](../course/practice/ch25.sql)

ステップ 1

```text
format  numFiles  minReaderVersion  minWriterVersion
delta   2         1                 2
```

ステップ 2

```text
format  numFiles  minReaderVersion  minWriterVersion
delta   2         1                 3

key                            value
delta.constraints.nonnegative  amount >= 0
delta.minReaderVersion         1
delta.minWriterVersion         3
```

## 第26章　読み取り中に新しい注文が届いたら

### 本文

```sql
SELECT count(*) AS report_rows FROM orders VERSION AS OF 1;
```

```text
report_rows
3
```

```sql
INSERT INTO orders VALUES (104,'Ueno',500);
SELECT 'closing' AS basis, count(*) AS n
FROM orders VERSION AS OF 1
UNION ALL
SELECT 'current', count(*) FROM orders ORDER BY basis;
```

```text
basis    n
closing  3
current  4
```

### 章末の練習

[実行した SQL](../course/practice/ch26.sql)

ステップ 1

```text
report_rows
3
```

ステップ 2

```text
basis    yen
closing  4000
current  4500
```

## 第27章　増分の読み取りを途中から再開する

### 本文

```sql
ALTER TABLE orders SET TBLPROPERTIES
('delta.enableChangeDataFeed' = 'true');
INSERT INTO orders VALUES (104,'Ueno',500);
INSERT INTO orders VALUES (105,'Kanda',900);
SELECT id, _commit_version FROM table_changes('orders',3,3);
```

```text
id   _commit_version
104  3
```

```sql
SELECT id, _commit_version FROM table_changes('orders',4,4);
```

```text
id   _commit_version
105  4
```

### 章末の練習

[実行した SQL](../course/practice/ch27.sql)

ステップ 1

```text
id   _commit_version
104  3
```

ステップ 2

```text
id   _commit_version
105  4
104  3
```

## 第28章　遅れて届いた訂正から売上を守る

### 本文

```sql
CREATE TABLE ledger USING DELTA AS
SELECT 102 AS id, 850 AS amount, 2 AS rev;
SELECT * FROM ledger;
```

```text
id   amount  rev
102  850     2
```

```sql
MERGE INTO ledger t USING (SELECT 102 id, 830 amount, 1 rev) s
ON t.id = s.id WHEN MATCHED AND s.rev > t.rev
THEN UPDATE SET *;
SELECT * FROM ledger;
MERGE INTO ledger t USING (SELECT 102 id, 870 amount, 3 rev) s
ON t.id = s.id WHEN MATCHED AND s.rev > t.rev
THEN UPDATE SET *;
SELECT * FROM ledger;
```

```text
id   amount  rev
102  850     2

id   amount  rev
102  870     3
```

### 章末の練習

[実行した SQL](../course/practice/ch28.sql)

ステップ 1

```text
id   amount  rev
102  850     2
```

ステップ 2

```text
id   amount  rev
102  850     2

id   amount  rev
102  870     3

id   amount  rev
102  870     3
```

## 第29章　受信・検査・集計を分ける

### 本文

```sql
CREATE TABLE bronze USING DELTA AS
SELECT * FROM orders UNION ALL SELECT 104,'Ueno',NULL;
SELECT count(*) AS received, count(amount) AS priced FROM bronze;
```

```text
received  priced
4         3
```

```sql
CREATE TABLE silver USING DELTA AS
SELECT * FROM bronze WHERE amount IS NOT NULL AND amount >= 0;
CREATE TABLE gold USING DELTA AS
SELECT shop, sum(amount) AS yen FROM silver GROUP BY shop;
SELECT * FROM gold ORDER BY shop;
SELECT id, shop FROM bronze WHERE amount IS NULL OR amount < 0;
```

```text
shop   yen
Kanda  3200
Ueno   800

id   shop
104  Ueno
```

### 章末の練習

[実行した SQL](../course/practice/ch29.sql)

ステップ 1

```text
received  priced
5         4
```

ステップ 2

```text
shop   yen
Kanda  3200
Ueno   800

id   shop
105  Kanda
104  Ueno
```

## 第30章　総合演習　閉店報告を再現する

### 本文

```sql
MERGE INTO orders t USING
 (SELECT * FROM VALUES (101,'Kanda',1300),(104,'Ueno',500)
  AS v(id,shop,amount)) s ON t.id = s.id
WHEN MATCHED THEN UPDATE SET amount = s.amount
WHEN NOT MATCHED THEN INSERT *;
DESCRIBE HISTORY orders;
```

```text
version  operation
0        CREATE TABLE
1        WRITE
2        MERGE
```

```sql
SELECT shop, count(*) AS n, sum(amount) AS yen
FROM orders VERSION AS OF 2 GROUP BY shop ORDER BY shop;
SELECT count(*) AS slips, sum(amount) AS total_yen
FROM orders VERSION AS OF 2;
```

```text
shop   n  yen
Kanda  2  3300
Ueno   2  1300

slips  total_yen
4      4600
```

### 章末の練習

[実行した SQL](../course/practice/ch30.sql)

ステップ 1

```text
version  operation
0        CREATE TABLE
1        WRITE
2        MERGE
```

ステップ 2

```text
shop   n  yen
Kanda  2  3300
Ueno   2  1300

slips  total_yen
4      4600

closing
4600

current_yen
5300
```

## 確認問題の追加照合

本文や章末の見本とは別の条件を使う問題も、同じ実習データで照合しました。左が章番号、右がその問い合わせで取得した行です。

```text
照合 2 [(3600,)]
照合 4 [(103,), (101,), (102,)]
照合 5 [(0,)]
照合 6 [(5,)]
照合 7 [('Kanda', 1600.0), ('Ueno', 800.0)]
照合 8 [(4050, 3)]
照合 9 [(2,)]
照合 11 [(850,)]
照合 12 [(1,)]
照合 14 [(4550,)]
照合 16 [(3200,)]
照合 28 [(870,)]
```

第 13 章では、負の金額を書き込もうとして失敗した直後、同じ表で件数と売上を確認しました。3 件、合計 4,000 円のままでした。

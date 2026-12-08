# 注文帳で学ぶ Delta Lake

**WSL Ubuntu で始める、全 30 章の実践入門**

神田と上野に店を構える書店の注文帳を作ります。たった 3 件の伝票でも、金額の訂正、重複した更新、閉店後に届く注文など、実務で悩む場面を再現できます。最後に、どの時点の数字かを示せる閉店報告を仕上げます。

[第1章から始める](course/01-beginner/ch01.md)　｜　[書籍版 PDF を開く](book/learn-delta-ja.pdf)

### 本書の使い方

1. 第 1 章で Ubuntu に実習環境を整えます。準備するのは WSL2、Ubuntu 24.04、Java 21、Python 3.12 です。クラウドアカウントや有料サービスの登録は不要です。
2. 第 2 章からは Ubuntu のターミナルで、教材のディレクトリに移動し、仮想環境を有効にした状態で進めます。本文のコマンドは章の SQL を表示し、Enter キーを押すたびに一段階ずつ実行します。
3. まず本文の結果を確認し、章末の「自分で確かめる」に進みます。第 2 章で SQL のコピーを編集し、保存して試す方法を練習します。各章には変更済みの見本もあります。見本と自分の SQL を別々に実行すれば、結果を照合できます。
4. 一度実行するたびに、.lab の中に新しい作業場所と HTML の記録ができます。第 4 章からは毎回、元の注文 3 件がそろった状態で始まります。昨日の続きは、Ubuntu を開き、教材のフォルダーに移動して仮想環境を有効にするところから始めましょう。

### 二つの用語から

**Spark SQL** は表を読み書きするための言葉です。`SELECT` で読む、`INSERT` で書き足す、というように、帳簿に対する操作を書きます。実習ツールが Apache Spark を Ubuntu 上で起動し、その SQL を実行します。

**Delta テーブル** はデータファイルと変更の記録をひとまとめにした表です。変更の記録をトランザクションログと呼び、一まとまりの変更が確定することをコミットといいます。コミットごとに表の版が生まれます。

### 第1部　初級編

- [第1章　Ubuntu に実習環境を整える](course/01-beginner/ch01.md)
- [第2章　計算を一つ、Spark に頼んでみる](course/01-beginner/ch02.md)
- [第3章　最初の Delta テーブルを作る](course/01-beginner/ch03.md)
- [第4章　注文帳から必要な列を取り出す](course/01-beginner/ch04.md)
- [第5章　条件に合う注文を探す](course/01-beginner/ch05.md)
- [第6章　届いた注文を追記する](course/01-beginner/ch06.md)
- [第7章　店ごとの売上を締める](course/01-beginner/ch07.md)
- [第8章　入力を間違えた金額を直す](course/01-beginner/ch08.md)
- [第9章　取り消された注文を除く](course/01-beginner/ch09.md)
- [第10章　帳簿の変更履歴をたどる](course/01-beginner/ch10.md)

### 第2部　中級編

- [第11章　昨日の状態を読み返す](course/02-intermediate/ch11.md)
- [第12章　配送方法の列を追加する](course/02-intermediate/ch12.md)
- [第13章　金額の条件をテーブルに持たせる](course/02-intermediate/ch13.md)
- [第14章　新規注文と訂正を一度に取り込む](course/02-intermediate/ch14.md)
- [第15章　同じ注文の更新順を決める](course/02-intermediate/ch15.md)
- [第16章　店名をマスターと突き合わせる](course/02-intermediate/ch16.md)
- [第17章　店舗別のパーティションを試す](course/02-intermediate/ch17.md)
- [第18章　一つの店舗だけを入れ替える](course/02-intermediate/ch18.md)
- [第19章　売上表を同じ入力から作り直す](course/02-intermediate/ch19.md)
- [第20章　誤った更新を復元する](course/02-intermediate/ch20.md)

### 第3部　上級編

- [第21章　コミットの中の add と remove を読む](course/03-advanced/ch21.md)
- [第22章　変更データフィードで訂正を届ける](course/03-advanced/ch22.md)
- [第23章　小さなファイルをまとめる](course/03-advanced/ch23.md)
- [第24章　古いファイルの保持期間を確かめる](course/03-advanced/ch24.md)
- [第25章　プロトコルと機能の互換性を調べる](course/03-advanced/ch25.md)
- [第26章　読み取り中に新しい注文が届いたら](course/03-advanced/ch26.md)
- [第27章　増分の読み取りを途中から再開する](course/03-advanced/ch27.md)
- [第28章　遅れて届いた訂正から売上を守る](course/03-advanced/ch28.md)
- [第29章　受信・検査・集計を分ける](course/03-advanced/ch29.md)
- [第30章　総合演習　閉店報告を再現する](course/03-advanced/ch30.md)

### 実行環境と図版

実習には OSS 版 Delta Lake の Spark コネクター 4.5.0 RC1（リリース候補版）と PySpark 4.3.0 を使用しています。入力やエラーの読み方を示す図は、Windows PowerShell と WSL 2 の Bash で操作中の端末を撮影しました。数値を照合する図には、同じ実習の HTML 実行記録を使っています。環境によってファイル数やソフトウェアの更新番号は異なります。紙面の仕様と再生成方法は[制作ノート](book/README.md)にまとめました。

[全 30 章の実行結果と検証範囲](book/results.md)　｜　[用語・トラブルシューティング・章別の参考資料](book/guide.md)

### さらに深く読む

- [Delta Lake 本体と公式サンプル](https://github.com/delta-io/delta/tree/v4.5.0rc1)
- [Delta Lake クイックスタート](https://docs.delta.io/quick-start/)
- [Delta トランザクションログの仕様](https://github.com/delta-io/delta/blob/v4.5.0rc1/PROTOCOL.md)
- [WSL のインストール手順](https://learn.microsoft.com/ja-jp/windows/wsl/install)

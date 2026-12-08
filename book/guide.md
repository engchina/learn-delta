# 付録　用語・実習の手引き

## 注文帳から読み解く Delta Lake

**スナップショット**　ある版のテーブル全体を読み取った姿です。注文を 1 件訂正しても、読み手には前の状態か、訂正が完了した後の状態が見えます。半分だけ訂正された帳簿を公開しないために、データの配置とコミットを分けています。

**Parquet とログ**　各注文の値を格納するのが Parquet ファイルです。どのファイルを現行の帳簿として読むかは、同じテーブルの _delta_log に記録します。フォルダー中のすべての Parquet を直接合算すると、書き換え前のファイルまで数えてしまうことがあります。第 21 章では、この切り替えを実物のログで調べます。

**ACID**　一つの表への書き込みがまとめて成立する性質が原子性、制約などの整合条件を守る性質が一貫性です。分離性によって同時進行の操作にも一貫した読み取り状態が与えられます。永続性はコミットした結果を保存する性質です。第 29 章の bronze、silver、gold は別々の表です。一つの表のコミットが、三つの表をまとめて締めるわけではありません。

**競合と再試行**　Delta Lake の書き手は基準の版を読み、更新用ファイルを準備し、コミット時に他の書き込みとの競合を検査します。競合で失敗したときは最新の状態から処理を組み直します。第 15 章の入力重複、第 28 章の遅延到着は、同時書き込みとは別に、業務上の順序を決める必要がある例です。

**版の保存期間**　ログに版番号が載っていても、必要なデータファイルがすでに削除されていれば、その版を完全には読めません。第 24 章の DRY RUN は削除候補を調べる手段です。長期保管が必要な報告には、版番号の記録とともに保管・復旧の方針を決めます。

## 手が止まったとき

**Windows の画面で sudo が動かない**　スタートメニューから Ubuntu を開きます。第 1 章で WSL のインストールと版の確認が終わったら、Ubuntu 側で操作します。

**tools/lab.py が見つからない**　pwd で現在地を確認し、教材をホームに置いた場合は次を実行します。すでにある作業フォルダーを利用した場合は、その場所に読み替えてください。

```bash
cd ~/learn-delta
source .venv/bin/activate
ls course/sql/ch05.sql
python tools/lab.py 5 --step
```

**Spark が起動しない**　java --version と which python を同じターミナルで確認します。Java 21 が選ばれ、Python のパスが .venv/bin/python で終わることを確かめます。JAR が見つからない場合は bash tools/setup-jars.sh を再実行します。

**途中で止めたとき**　Ctrl と C を同時に押すと、その回の実行を中断できます。再開は、同じ章のコマンドをもう一度実行するところからです。途中まで書き込んだ表は前回の作業場所に残り、今回は新しい表から始まります。

**最初に WARN が表示された**　Spark の起動メッセージは計算結果より先に表示されることがあります。最後に章番号の付いた HTML の保存場所が表示されれば、その章は最後まで実行されています。Traceback で止まったら末尾にあるエラー文と、直前に表示された SQL を確認してください。

**Windows で実行記録を読みたい**　Ubuntu で次のコマンドを実行し、表示されたパスを Windows のエクスプローラーのアドレスバーに貼り付けます。端末に出た run_ で始まるフォルダーを開き、章番号の付いた HTML をダブルクリックします。

```bash
wslpath -w "$PWD/.lab"
```

**変更した SQL を元に戻したい**　GitHub の同じ章の「実習 SQL」を開いて元の内容と照合できます。条件の変更を試すときは、編集前のファイルを別名で保存すると便利です。実習を再実行するたびに練習用の表が新しくなるので、前回の行を手作業で消す必要はありません。

## 管理者権限がなく、ensurepip を使えないとき

組織で管理された Ubuntu で、Python 3.12、Java 21、git、curl がすでに利用できる場合の手順です。第 1 章で教材のディレクトリまで移動し、通常の仮想環境の作成が ensurepip のエラーで止まった場合に使います。

```bash
python3 -m venv --without-pip .venv
curl -fsSLo .venv/pip.pyz https://bootstrap.pypa.io/pip/pip.pyz
.venv/bin/python .venv/pip.pyz install pip
source .venv/bin/activate
which python
```

![ensurepip が見つからずに仮想環境の作成が止まった端末](../course/images/ch01/term-ensurepip.png)

*付図 1　ensurepip が使えない場合の表示。画面では、実習用の仮想環境を保ったまま別のディレクトリで再現した。*

1 行目で仮想環境だけを作り、続く 2 行で Python Packaging Authority が配布する pip をその中に導入します。which python の結果が .venv/bin/python で終わったら、第 1 章の「python -m pip install -r requirements.txt」から続けます。

## 仕様と実装をたどる

- [Delta Lake 4.5.0 RC1 のソースコード](https://github.com/delta-io/delta/tree/v4.5.0rc1)　本書と同じ版の実装です。公式の examples ディレクトリには、Spark でテーブルを作成・更新する例があります。
- [ログの仕様書](https://github.com/delta-io/delta/blob/v4.5.0rc1/PROTOCOL.md)　第 21 章の add と remove は「Add File and Remove File」、第 25 章の最低読み手版・書き手版は「Protocol Evolution」に対応します。
- [テーブルの更新と MERGE](https://docs.delta.io/delta-update/)　第 14・15・28 章で扱う照合条件、入力の重複、更新句の挙動を確認できます。
- [変更データフィード](https://docs.delta.io/delta-change-data-feed/)　第 22・27 章の変更種別と版の範囲を調べるときに参照してください。
- [テーブルの保守](https://docs.delta.io/delta-utility/)　履歴、復元、古いファイルの削除を運用に組み込むときの参照先です。
- [同時実行制御](https://docs.delta.io/concurrency-control/)　競合が起きる操作の組み合わせと、書き手がコミットに至るまでの段階が説明されています。

本書の実行環境は WSL2、Ubuntu 24.04、Python 3.12、OpenJDK 21、Apache Spark 4.3.0、Delta Lake 4.5.0 RC1 です。図版は教材のサンプルデータをこの環境で処理した実行記録から作成しました。

今回の追試では、公開リポジトリを新たに取得し、全 30 章の本文と第 2 ～ 30 章の章末の見本を実行しました。WSL は導入済みのため、Windows の新規インストールと再起動は追試の対象外です。提供された端末記録で apt install の完了を確認しました。導入後は通常の手順で仮想環境を新しく作成し、第 2 章を実行できました。apt update の実行は未確認です。[章ごとの SQL と実測結果](https://github.com/engchina/learn-delta/blob/main/book/results.md)

# 制作ノート

書籍版は JIS B5 判（182 × 257 mm）、横組み、左右のページで綴じ側を入れ替えたレイアウトです。目次の各章名から本文に移動できます。PDF の本文・見出し・コードは文字情報を保ち、実行画面だけを PNG で配置しています。

## 図版の出所

図は Ubuntu 24.04 の WSL2 上で実行した本教材の記録です。図 1-1 ～ 1-3 は環境確認画面を、第 2 ～ 30 章は各ステップの結果欄を Chromium で撮影しています。元画像は course/images に収録しました。横幅は環境確認画面が 2,160 ピクセル、結果欄が 2,010 ピクセルです。本文幅 148 mm での実効解像度はそれぞれ約 371 ppi、345 ppi です。生成画像や製品画面の模写は使用していません。

## 書籍版と図版を再生成する

Ubuntu で第 1 章の準備を済ませ、リポジトリ直下で実行します。日本語本文には Noto Serif CJK JP、見出しには Noto Sans CJK JP を使います。

```bash
sudo apt install -y fonts-noto-cjk fonts-dejavu-core
python -m pip install markdown==3.11.4 playwright==1.65.3
python -m playwright install --with-deps chromium
python tools/lab.py $(seq 1 30)
```

最後に表示される ch30.html の親ディレクトリが、その回の実行記録です。次の run_XXXX をその名前に置き換えます。

```bash
python tools/publish.py --run .lab/run_XXXX
```

撮影済みの図版をそのまま使って再組版する場合は、引数なしで python tools/publish.py を実行します。版面から本文があふれたり、画像が欠けたりした場合は PDF の生成を中断します。出力は book/learn-delta-ja.pdf です。印刷所に入稿する場合は、指定の PDF 規格、色空間、表紙の背幅・塗り足しに合わせて仕上げてください。

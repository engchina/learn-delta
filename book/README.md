# 制作ノート

書籍版は JIS B5 判（182 × 257 mm）、横組み、左右のページで綴じ側を入れ替えたレイアウトです。目次の各章名から本文に移動できます。PDF の本文・見出し・コードは文字情報を保ち、実行画面だけを PNG で配置しています。

## 図版の出所

端末の図（term- で始まる PNG）は、WSL 2 の Ubuntu 24.04 で疑似端末を xterm.js に接続し、実行中の画面を Chromium で撮影したものです。図 1-1 では Windows PowerShell を起動し、それ以降の端末図では Bash を使用しました。シェルの入力、nano の編集画面、Spark の待ち受けと結果、エラーの表示を含みます。図 1-3 などでパスが /tmp から始まるのは、読者の作業を追試するために新しくクローンした場所を使ったためです。

白地の結果欄は各章の実行記録を撮影したものです。図版の元データは course/images に収録しています。本文幅 148 mm で、端末の図は約 434 ppi、HTML 記録の図は約 345 ～ 371 ppi です。下の再生成コマンドは結果欄を撮り直し、端末の図には収録済みの PNG を使います。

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

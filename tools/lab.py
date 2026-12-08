"""各章を独立した作業場所で実行し、SQL と実測値を HTML に記録する。"""
import argparse
import html
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / ".lab"


def start_spark(work):
    from pyspark.sql import SparkSession
    jars = [DATA / "jars" / "4.5.0-rc1" / (a + "-4.5.0-rc1-SNAPSHOT.jar") for a in ("delta-spark_4.3_2.13", "delta-storage")]
    if not all(p.is_file() for p in jars):
        sys.exit("先に bash tools/setup-jars.sh を実行してください。")
    os.environ.setdefault("SPARK_LOCAL_IP", "127.0.0.1")
    return (SparkSession.builder.master("local[2]").appName("learn-delta")
            .config("spark.jars", ",".join(map(str, jars)))
            .config("spark.sql.extensions", "io.delta.sql.DeltaSparkSessionExtension")
            .config("spark.sql.catalog.spark_catalog", "org.apache.spark.sql.delta.catalog.DeltaCatalog")
            .config("spark.sql.warehouse.dir", str(work / "warehouse"))
            .config("spark.sql.shuffle.partitions", "2")
            .config("spark.databricks.delta.snapshotPartitions", "2")
            .config("spark.sql.sources.parallelPartitionDiscovery.parallelism", "4")
            .config("spark.ui.enabled", "false").getOrCreate())


def report(work, number, records):
    parts = []
    for i, (command, output) in enumerate(records, 1):
        parts.append(f'<section id="step-{i}"><header>DELTA LAKE　／　第{number}章　実行記録 {i}</header>'
                     f'<pre>{html.escape(command)}</pre><article><h2>実行結果</h2>'
                     f'<pre>{html.escape(output)}</pre></article></section>')
    page = work / f"ch{number:02}.html"
    page.write_text('<!doctype html><html lang="ja"><meta charset="utf-8"><title>実行記録</title>'
                    '<style>*{box-sizing:border-box}body{background:#eceeea;margin:20px}'
                    'section{width:720px;background:white;border:1px solid #a9b7af;margin:0 0 20px;padding:24px}'
                    'header,h2{color:#165543;font:600 16px sans-serif}header{border-bottom:2px solid;padding-bottom:8px}'
                    'pre{font:17px/1.5 monospace;white-space:pre-wrap;overflow-wrap:anywhere;margin:12px 0 0}'
                    'article{background:#f4f7f5;padding:16px 20px;margin-top:18px;border-left:4px solid #286453}h2{margin:0}</style>' + ''.join(parts))
    print(page.as_uri())


def check_rejected_insert(spark, sql, constraint):
    from py4j.protocol import Py4JJavaError

    try:
        spark.sql(sql).collect()
    except Py4JJavaError as error:
        cause = error.java_exception
        prefix = f"[DELTA_VIOLATE_CONSTRAINT_WITH_VALUES] CHECK constraint {constraint} "
        while cause is not None:
            if cause.getClass().getSimpleName() == "DeltaInvariantViolationException":
                message = cause.getMessage()
                if message.startswith(prefix):
                    return f"制約 {constraint} により書き込みが拒否されました。"
            cause = cause.getCause()
        raise
    raise RuntimeError(f"制約 {constraint} に違反するはずの書き込みが成功しました。")


def run_chapter(spark, work, n, pause, sql_file):
    chapter = work / f"ch{n:02}"
    chapter.mkdir()
    records = []
    if n == 1:
        import importlib.metadata as md
        commands = [["uname", "-r"], ["python", "--version"], ["java", "--version"]]
        commands[1][0] = sys.executable
        for cmd in commands:
            output = subprocess.check_output(cmd, text=True).splitlines()[0]
            records.append(("python --version" if cmd[0] == sys.executable else " ".join(cmd), output))
        records.append(("インストール済みパッケージのバージョン",
                        "\n".join(f"{p}  {md.version(p)}" for p in ("pyspark", "delta-spark"))))
    else:
        db = f"lab_{work.name.replace('-', '_')}_{n}"
        spark.sql(f"CREATE DATABASE {db} LOCATION '{chapter.as_uri()}'")
        spark.sql(f"USE {db}")
        spark.conf.set("lab.orders", (chapter / "orders").as_uri())
        if n >= 4:
            for sql in (ROOT / "course/sql/seed.sql").read_text().split(";"):
                if sql.strip():
                    spark.sql(sql).collect()
        source = (sql_file or ROOT / f"course/sql/ch{n:02}.sql").read_text()
        for block in re.split(r"^-- Step \d+.*\n", source, flags=re.M):
            if not block.strip():
                continue
            outputs = []
            print(block.strip(), flush=True)
            if pause:
                input("Enter キーで実行します … ")
            for sql in block.split(";"):
                if not sql.strip():
                    continue
                expected = re.fullmatch(r"-- expect-check ([A-Za-z_][A-Za-z_0-9]*)\n(INSERT\b.+)", sql.strip(), re.S | re.I)
                if expected:
                    constraint, insert = expected.groups()
                    outputs.append(check_rejected_insert(spark, insert, constraint))
                    continue
                frame = spark.sql(sql)
                upper = sql.strip().upper()
                if upper.startswith("DESCRIBE HISTORY"):
                    frame = frame.select("version", "operation").orderBy("version")
                if upper.startswith("DESCRIBE DETAIL"):
                    frame = frame.select("format", "numFiles", "minReaderVersion", "minWriterVersion")
                rows = frame.collect()
                if upper.startswith(("SELECT", "DESCRIBE", "SHOW", "VACUUM")):
                    table = [frame.columns]
                    table.extend(["NULL" if v is None else str(v) for v in row] for row in rows)
                    widths = [max(map(len, col)) for col in zip(*table)]
                    lines = ["  ".join(v.ljust(w) for v, w in zip(row, widths)).rstrip() for row in table]
                    if not rows:
                        lines.append("（0 件）")
                    outputs.append("\n".join(lines))
            output = "\n\n".join(outputs) or "実行しました。"
            print(output, flush=True)
            records.append((block.strip(), output))
    if n == 1:
        for command, output in records:
            print(command, output, sep="\n")
    report(work, n, records)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("chapter", nargs="+", type=int, choices=range(1, 31))
    p.add_argument("--step", action="store_true", help="SQL を実行する前に一時停止")
    p.add_argument("--sql-file", type=Path, help="練習用に編集した SQL ファイル")
    args = p.parse_args()
    if args.sql_file and (len(args.chapter) != 1 or args.chapter == [1] or not args.sql_file.is_file()):
        p.error("--sql-file には、第 2 ～ 30 章のうち 1 章と、保存済みの SQL ファイルを指定してください。")
    DATA.mkdir(exist_ok=True)
    work = Path(tempfile.mkdtemp(prefix="run_", dir=DATA))
    spark = start_spark(work) if any(n > 1 for n in args.chapter) else None
    try:
        for n in dict.fromkeys(args.chapter):
            run_chapter(spark, work, n, args.step, args.sql_file)
    finally:
        if spark:
            spark.stop()


if __name__ == "__main__":
    main()

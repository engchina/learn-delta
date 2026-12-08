#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p .lab/jars
base=https://repo.maven.apache.org/maven2/io/delta
for artifact in delta-spark_2.13 delta-storage; do
  jar="$artifact-4.0.0.jar"
  target=".lab/jars/$jar"
  curl -fsSL --retry 2 "$base/$artifact/4.0.0/$jar" -o "$target.part"
  mv "$target.part" "$target"
done

#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
(cd tools/delta-jars && sha256sum -c SHA256SUMS)
dest=.lab/jars/4.5.0-rc1
mkdir -p "$dest"
cp tools/delta-jars/*.jar "$dest/"

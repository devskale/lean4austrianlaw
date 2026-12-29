#!/usr/bin/env bash
# Website mit allen verlinkten Dateien in ein leeres Verzeichnis legen (GitHub Pages und scripts/deploy.sh).
# Aufruf: bash scripts/site_bundle.sh ZIEL
set -euo pipefail
target="${1:?Zielverzeichnis fehlt}"
mkdir -p "$target"
target="$(cd "$target" && pwd)"
cd "$(dirname "$0")/.."
mkdir -p "$target/docs/site" "$target/sources"
cp -r docs/site/. "$target/docs/site/"
cp -r reports "$target/reports"
cp -r results "$target/results"
cp formalisation.json LICENSE NOTICE "$target/"
cp -r scripts "$target/scripts"
rm -rf -- "$target/scripts/__pycache__"
cp sources/manifest.json "$target/sources/"

#!/usr/bin/env bash
# Quellenarchiv aktualisieren: alle normativen Quellen am heutigen Stichtag im RIS erneut abrufen,
# mit der gespeicherten Fassung vergleichen und eine neuere Fassung als eigenen Abruf archivieren.
# Aufruf: bash scripts/update_sources.sh [--stichtag JJJJ-MM-TT] [--only ABKÜRZUNG]
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p reports
python3 scripts/fetch_sources.py refresh --report reports/quellenabgleich.md "$@"
python3 scripts/fetch_sources.py verify

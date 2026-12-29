#!/usr/bin/env bash
# Quellenarchiv aktualisieren: alle normativen Quellen am heutigen Stichtag im RIS erneut abrufen,
# mit der gespeicherten Fassung vergleichen und eine neuere Fassung als eigenen Abruf archivieren.
# Aufruf: bash scripts/update_sources.sh [--stichtag JJJJ-MM-TT] [--only ABKÜRZUNG]
# Rückgabewert: 0 ohne Abweichung, 3 mit Abweichung vom Archiv, sonst Fehler. Geprüft wird in beiden ersten Fällen.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p reports
status=0
python3 scripts/fetch_sources.py refresh --report reports/quellenabgleich.md "$@" || status=$?
if [[ "$status" != 0 && "$status" != 3 ]]; then
  exit "$status"
fi
python3 scripts/fetch_sources.py verify
exit "$status"

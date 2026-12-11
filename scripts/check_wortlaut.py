#!/usr/bin/env python3
"""Prüft die Wortlaut-Zitate in den Lean-Dateien und im Review-Bogen gegen das Quellenmanifest.

Ein Zitat hat die Form  Wortlaut [aussage-id]: „…“  und muss dem Quellausschnitt der
Aussage im Manifest entsprechen (Leerraum wird vereinheitlicht). Jede modellierte Aussage
muss in mindestens einer Lean-Datei zitiert sein. Die Quellausschnitte selbst prüft
fetch_sources.py gegen das archivierte RIS-XML.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
QUOTE = re.compile(r"Wortlaut \[([^\]]+)\]: „([^“]*)“")


def normal(text):
    return " ".join(text.split())


def main():
    manifest = json.loads((ROOT / "sources/manifest.json").read_text())
    excerpts, modeled = {}, set()
    for section in manifest["sections"]:
        for statement in section["statements"]:
            excerpts[statement["id"]] = normal(statement["excerpt"])
            if statement["status"] == "modeled":
                modeled.add(statement["id"])
    errors, cited_in_lean, count = [], set(), 0
    files = sorted((ROOT / "AustrianLegalLean").rglob("*.lean")) + [ROOT / "docs/review-bogen.md"]
    for path in files:
        if not path.exists():
            continue
        text = path.read_text()
        # Kommentar- und Zitatzeichen am Zeilenanfang gehören nicht zum Zitat.
        text = re.sub(r"\n[ \t]*(?:>[ \t]*)?", "\n", text)
        for statement_id, quote in QUOTE.findall(text):
            count += 1
            name = path.relative_to(ROOT)
            if statement_id not in excerpts:
                errors.append(f"{name}: unbekannte Aussage {statement_id}")
            elif normal(quote) != excerpts[statement_id]:
                errors.append(f"{name}: Wortlaut weicht ab für {statement_id}")
            if path.suffix == ".lean":
                cited_in_lean.add(statement_id)
    for statement_id in sorted(modeled - cited_in_lean):
        errors.append(f"Modellierte Aussage ohne Wortlaut in einer Lean-Datei: {statement_id}")
    if errors:
        print("\n".join(errors), file=sys.stderr)
        raise SystemExit(1)
    print(f"Wortlaut: {count} Zitate geprüft, alle {len(modeled)} modellierten Aussagen stehen neben ihrer Lean-Definition.")


if __name__ == "__main__":
    main()

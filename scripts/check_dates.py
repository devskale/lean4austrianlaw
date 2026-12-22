#!/usr/bin/env python3
"""Kalenderdaten in den archivierten Vorschriften auf Gültigkeit prüfen.

Gesucht werden die Schreibweisen "31. Dezember 2026", "31. Dezember" und "31.12.2026" im Normtext.
Das Skript prüft die geltende Fassung und den Fassungsverlauf. Die verschiedenen Daten mit Jahr aus
der geltenden Fassung schreibt es in eine Lean-Datei; dort prüft der Kernel sie mit `Date.calendar`.
Das Sammeln bleibt Sache des Skripts: Andere Schreibweisen findet es nicht.

  python3 scripts/check_dates.py <Lean-Datei> [--reports VERZEICHNIS]
"""
import argparse
import json
import re
from pathlib import Path

import ris_xml
from fetch_sources import load_capture

ROOT = Path(__file__).resolve().parents[1]
MONTHS = {"Jänner": 1, "Januar": 1, "Februar": 2, "Feber": 2, "März": 3, "April": 4, "Mai": 5, "Juni": 6, "Juli": 7,
          "August": 8, "September": 9, "Oktober": 10, "November": 11, "Dezember": 12}
WORDS = re.compile(r"(?<![\d.])(\d{1,2})\. ?(" + "|".join(MONTHS) + r")(?: (\d{4}))?(?!\w)")
DIGITS = re.compile(r"(?<![\d.])(\d{1,2})\. ?(\d{1,2})\. ?(\d{4})(?!\d)")


def days_in_month(year, month):
    if month == 2:
        return 29 if year % 4 == 0 and (year % 100 or year % 400 == 0) else 28
    return 30 if month in (4, 6, 9, 11) else 31


def possible(year, month, day):
    """Ohne Jahr gilt der 29. Februar als möglich."""
    return 1 <= month <= 12 and 1 <= day <= days_in_month(2000 if year is None else year, month)


def dates(text):
    for match in WORDS.finditer(text):
        yield (int(match[3]) if match[3] else None, MONTHS[match[2]], int(match[1])), match
    for match in DIGITS.finditer(text):
        yield (int(match[3]), int(match[2]), int(match[1])), match


def selftest():
    """Das Skript muss unmögliche Daten finden und mögliche durchlassen."""
    for text, good in (("bis 31. September 2020", False), ("am 31. Juni", False), ("ab 29.2.2023", False),
                       ("ab 1.13.2020", False), ("am 29. Februar 2024", True), ("ab 1.1.2026: 140 000", True)):
        found = [date for date, _ in dates(text)]
        if len(found) != 1 or possible(*found[0]) != good:
            raise ValueError(f"Gegenprobe der Datumsprüfung fehlgeschlagen: {text}")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("lean", type=Path, help="zu schreibende Lean-Datei")
    parser.add_argument("--reports", type=Path, default=ROOT / "reports", help="Verzeichnis für den Bericht")
    args = parser.parse_args()
    selftest()
    manifest = json.loads((ROOT / "sources/manifest.json").read_text(encoding="utf-8"))
    laws, invalid, current = [], [], set()
    for source in manifest["sources"]:
        if source["role"] != "normative_source":
            continue
        counts = {"fassung": 0, "verlauf": 0}
        for record in load_capture(source)["records"]:
            text = ris_xml.norm_text(ris_xml.parse((ROOT / record["path"]).read_bytes()))
            for date, match in dates(text):
                counts["fassung" if record["inFassung"] else "verlauf"] += 1
                if record["inFassung"] and date[0] is not None:
                    current.add(date)
                if not possible(*date):
                    invalid.append({"sourceId": source["id"], "document": record["id"], "paragraph": record["paragraph"],
                                    "inFassung": record["inFassung"],
                                    "quote": text[max(0, match.start() - 40):match.end() + 30]})
        laws.append({"sourceId": source["id"], "law": source["abbreviation"], **counts})
    ordered = sorted(current)
    listed = ",\n    ".join(", ".join(f"⟨{y}, {m}, {d}⟩" for y, m, d in ordered[i:i + 6]) for i in range(0, len(ordered), 6))
    args.lean.write_text(f"""import AustrianLegalLean.Core

/-!
ERZEUGT durch scripts/check_dates.py – nicht von Hand ändern.
Die {len(ordered)} verschiedenen Kalenderdaten mit Jahr in den geltenden Fassungen der archivierten Vorschriften.
Gesammelt hat sie das Skript; Lean prüft, dass es jeden dieser Tage im Kalender gibt.
-/
namespace AustrianLegalLean.Dates

set_option maxRecDepth 65536

/-- Verschiedene Kalenderdaten, aufsteigend. -/
def citedDates : List Date :=
  [ {listed} ]

/-- Jeder genannte Tag besteht im Kalender (Monatslängen und Schaltjahre). -/
theorem citedDates_calendar : citedDates.all Date.calendar = true := by decide

/-- Gegenprobe: Den 31. September lehnt dieselbe Prüfung ab. -/
theorem september31_rejected : Date.calendar ⟨2026, 9, 31⟩ = false := by decide

end AustrianLegalLean.Dates
""", encoding="utf-8")
    total = {key: sum(law[key] for law in laws) for key in ("fassung", "verlauf")}
    (args.reports / "kalenderdaten.json").write_text(json.dumps({"laws": laws, "total": total, "distinctInForce": len(ordered), "invalid": invalid},
                                 ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(f"Kalenderdaten: {total['fassung']} Nennungen in den geltenden Fassungen, {total['verlauf']} im "
          f"Fassungsverlauf; unmögliche Tage: {len(invalid)}.")
    for item in invalid:
        print(f"  {item['document']} {item['paragraph']}: {item['quote']}")


if __name__ == "__main__":
    main()

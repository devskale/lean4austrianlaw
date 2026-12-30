#!/usr/bin/env python3
"""Befunde und Selbstausweis nach dem Standards-Entwurf 0.1 von lexifina/awesome-formal-law schreiben.

Aus `findings` in reports/demo.json entstehen results/faults.csv, results/faults.jsonl und
results/summary.json, aus dem Quellenmanifest formalisation.json. Jedes Zitat wird vorher im
archivierten RIS-Dokument gesucht; mechanische Befunde werden hier nachgerechnet oder im Gesamtlauf
(Inventarprüfung).
"""
import csv
import json
from collections import Counter
from pathlib import Path

import ris_xml
from fetch_sources import load_capture

ROOT = Path(__file__).resolve().parents[1]
COLUMNS = ["id", "family", "kind", "basis", "claim", "citation", "official_url", "words", "target_citation",
           "explanation", "lean_decl", "second_reading", "as_of"]
FAMILIES = {"reference", "numbering", "wording", "logic", "outdated"}


def check_amounts(demo, records):
    """Gesetzesbetrag und letzter Fußnotenbetrag weichen bei Z 1, Z 3 und Z 4 voneinander ab."""
    for name in ("central", "other", "works"):
        rows = sorted((r for r in demo["thresholds"] if r["name"] == name), key=lambda r: r["validFrom"])
        if not rows[0]["statutory"] or rows[0]["amount"] == rows[-1]["amount"]:
            return False
    return True


def check_retroactive(demo, records):
    """Das RIS nennt ein späteres Inkrafttreten als den Anwendungsbeginn 1.1.2026, und der Betrag der Z 1 sinkt."""
    amounts = {r["validFrom"]: r["amount"] for r in demo["thresholds"] if r["name"] == "central"}
    document = next(f["document"] for f in demo["findings"] if f["id"] == "kschw2026-retroactive-application")
    return (records[document]["inKraftVon"] == "2026-07-21"
            and (amounts["2024-01-01"], amounts["2026-01-01"]) == (143000, 140000))


MECHANICAL = {"bvergg-12-amounts-in-footnotes": check_amounts, "kschw2026-retroactive-application": check_retroactive,
              "kschw2026b-numbering": lambda demo, records: True}  # prüft scripts/check_normsets.sh


# Kürzel der Abfrage im RIS je Bundesland.
LAND_QUERY = {"Burgenland": "LrBgld", "Kärnten": "LrK", "Niederösterreich": "LrNO", "Oberösterreich": "LrOO", "Salzburg": "LrSbg",
              "Steiermark": "LrStmk", "Tirol": "LrT", "Vorarlberg": "LrVbg", "Wien": "LrW"}


def law_url(source):
    query = LAND_QUERY[source["bundesland"]] if source.get("bundesland") else "Bundesnormen"
    return f"https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage={query}&Gesetzesnummer={source['gesetzesnummer']}"


def main():
    demo = json.loads((ROOT / "reports/demo.json").read_text(encoding="utf-8"))
    manifest = json.loads((ROOT / "sources/manifest.json").read_text(encoding="utf-8"))
    laws = [s for s in manifest["sources"] if s["role"] == "normative_source"]
    records = {r["id"]: r for s in laws for r in load_capture(s)["records"] if r["inFassung"]}
    # Jeder feine Verweis ohne Ziel muss in einem Befund vorkommen: Gesetz und Fundstelle im Text.
    for audit in demo["fineReferences"]:
        for item in audit["dangling"]:
            if not any(audit["law"] in f["text"] and item["source"] in f["text"] for f in demo["findings"]):
                raise SystemExit(f"Verweis ohne Ziel ohne Befund: {audit['law']} {item['source']} → {item['target']}")
    rows = []
    for finding in demo["findings"]:
        record = records[finding["document"]]
        text = ris_xml.norm_text(ris_xml.parse((ROOT / record["path"]).read_bytes()))
        if ris_xml.normalized(finding["words"]) not in text:
            raise SystemExit(f"Befund {finding['id']}: Zitat steht nicht in {finding['document']}")
        if finding["family"] not in FAMILIES or finding["claim"] not in ("fault", "observation"):
            raise SystemExit(f"Befund {finding['id']}: unbekannte Familie oder Einstufung")
        if finding["basis"] == "mechanical" and not MECHANICAL[finding["id"]](demo, records):
            raise SystemExit(f"Befund {finding['id']}: mechanische Prüfung schlägt fehl")
        rows.append({
            "id": finding["id"], "family": finding["family"], "kind": finding["kind"], "basis": finding["basis"],
            "claim": finding["claim"], "citation": finding["citation"], "official_url": record["dokumentUrl"],
            "words": finding["words"], "target_citation": finding["targetCitation"], "explanation": finding["text"],
            "lean_decl": " ".join(finding["theorems"]),
            # Der Entwurf verlangt für "reading" eine zweite, unabhängige Lesung. Die steht aus.
            "second_reading": "pending" if finding["basis"] == "reading" else "not applicable",
            "as_of": demo["source"]["fassungVom"]})
    target = ROOT / "results"
    target.mkdir(exist_ok=True)
    with (target / "faults.csv").open("w", encoding="utf-8", newline="") as output:
        writer = csv.DictWriter(output, COLUMNS, lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)
    (target / "faults.jsonl").write_text(
        "".join(json.dumps(row, ensure_ascii=False) + "\n" for row in rows), encoding="utf-8")
    summary = {"as_of": demo["source"]["fassungVom"], "total": len(rows),
               **{f"by_{key}": dict(sorted(Counter(row[key] for row in rows).items()))
                  for key in ("family", "kind", "basis", "claim")},
               "by_family_and_basis": {f: dict(Counter(r["basis"] for r in rows if r["family"] == f))
                                       for f in sorted({r["family"] for r in rows})},
               "note": "claim=fault: presumed error in the statutory text; claim=observation: noteworthy, not claimed to be "
                       "an error. Readings have not yet had a second, independent reading. Own kinds: ambiguousScope, "
                       "retroactiveApplication, supersededFigure."}
    (target / "summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    formalisation = {
        "jurisdiction": "AT", "scope": ["statutes", "regulations"], "as_of": demo["source"]["fassungVom"],
        "sources": [{"law": s["abbreviation"],
                     "url": law_url(s),
                     "retrieved": s["retrievedAt"][:10], "sha256": s["aggregateSha256"]} for s in laws],
        "sources_note": "sha256 is the aggregate over the hashes of all archived RIS documents of that law; "
                        "hashes per file are in the capture.json files listed in sources/manifest.json",
        "levels": ["structure", "references", "rules"],
        "levels_note": "structure and references: " + ", ".join(audit["law"] for audit in demo["references"]) + "; "
                       "rules: BVergG 2018 §§ 12-16, 79, 81 and 82 (dates of evidence), 48, 126, 127 and 165 (signatures), 143, 144, 343, 344 and 354 (standstill, award and time limits for review), 2, 20, 78, 80, 85, 86, 87, 109, 141 and annexes X and XI (disputed points of suitability), MRG §§ 29 and 49k",
        "prover": "lean " + (ROOT / "lean-toolchain").read_text().strip().rsplit(":v", 1)[-1],
        "results": "results/", "licence": {"code": "Apache-2.0", "data": "CC-BY-4.0"},
        "licence_note": "see NOTICE for third-party parts"}
    (ROOT / "formalisation.json").write_text(
        json.dumps(formalisation, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(f"Befunde im gemeinsamen Format: {len(rows)} in results/, jedes Zitat im RIS-Dokument gefunden; "
          "formalisation.json geschrieben.")


if __name__ == "__main__":
    main()

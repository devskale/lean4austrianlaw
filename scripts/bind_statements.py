#!/usr/bin/env python3
"""Aussagen einer Abschnittsdatei an das Manifest binden.

Die Abschnittsdatei nennt Kennung, Fundstelle und Quellausschnitt jeder
Aussage. Dieses Werkzeug löst die RIS-Dokumentnummer und die Dateiprüfsumme
auf, prüft jeden Ausschnitt gegen das archivierte XML und übernimmt die Regel-,
Theorem- und Fallbezüge aus dem JSON-Bericht der Lean-Auswertung.
"""

import argparse
import json
import sys
from pathlib import Path

import ris_xml
import statements
from fetch_sources import MANIFEST, ROOT, load_capture


def bind(section_file, demo_path):
    definitions = json.loads(section_file.read_text(encoding="utf-8"))
    demo = json.loads(demo_path.read_text(encoding="utf-8"))
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    rules, theorems, cases = statements.demo_links(demo)
    paragraphs = {}
    sections = []
    for definition in definitions["sections"]:
        source_id = definition.get("sourceId", definitions["sourceId"])
        if source_id not in paragraphs:
            source = next(item for item in manifest["sources"] if item["id"] == source_id)
            paragraphs[source_id] = {record["paragraph"]: record for record in load_capture(source)["records"]
                                     if record["inFassung"]}
        source = next(item for item in manifest["sources"] if item["id"] == source_id)
        by_paragraph = paragraphs[source_id]
        label = ris_xml.place(definition["paragraph"])
        if label not in by_paragraph:
            raise ValueError(f'{label} gehört nicht zur Fassung {source_id}.')
        record = by_paragraph[label]
        # Eine frühere Fassung nennt ihr Dokument ausdrücklich (Übergangsrecht).
        if definition.get("documentId"):
            record = next(item for item in load_capture(source)["records"] if item["id"] == definition["documentId"])
            if record["paragraph"] != label:
                raise ValueError(f'{record["id"]} ist nicht {label}.')
        document = ris_xml.parse((ROOT / record["path"]).read_bytes())
        bound = []
        for statement in definition["statements"]:
            if not ris_xml.matches_excerpt(document, statement):
                raise ValueError(f'Quellausschnitt fehlt für {statement["id"]}.')
            links = {
                "leanRules": sorted(rules[statement["id"]]),
                "leanTheorems": sorted(theorems[statement["id"]]),
                "caseIds": sorted(cases[statement["id"]]),
            }
            if statement["status"] == "modeled" and not links["leanRules"]:
                raise ValueError(f'Für die modellierte Aussage {statement["id"]} zitiert keine Regel eine Quelle.')
            bound.append({key: value for key, value in statement.items()} | {"formalizationLinks": links})
        sections.append({
            "sourceId": source["id"],
            "paragraph": definition["paragraph"],
            "documentId": record["id"],
            "fileSha256": record["sha256"],
            "role": definition["role"],
            "statements": bound,
        })
    replaced = {(s["sourceId"], s["documentId"]) for s in sections}
    others = [section for section in manifest.get("sections", [])
              if (section["sourceId"], section["documentId"]) not in replaced]
    manifest["sections"] = others + sections
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    statements.check_statements(manifest, demo)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sections", type=Path)
    parser.add_argument("demo", type=Path, help="JSON-Bericht der Lean-Auswertung")
    args = parser.parse_args()
    try:
        bind(args.sections, args.demo)
    except (OSError, ValueError, KeyError, StopIteration) as error:
        print(str(error), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

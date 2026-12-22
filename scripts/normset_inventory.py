#!/usr/bin/env python3
"""Inventar eines Normenstands (RIS, Bundes- und Landesrecht konsolidiert) vorbereiten und berichten.

``prepare`` liest die archivierten RIS-XML-Dokumente einer Fassung und schreibt
eine tabulatorgetrennte Datei für die Strukturprüfung in Lean. ``report`` führt
das Prüfergebnis mit den gelesenen Daten zu einem JSON- und Markdown-Bericht
zusammen.
"""

import argparse
import hashlib
import json
import re
import sys
from collections import Counter, OrderedDict
from pathlib import Path

import ris_xml

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "sources/manifest.json"
INPUT_SCHEMA = "all-ris-v1"
CHECKED_SCHEMA = "all-ris-checked-v1"
COLUMNS = ["ordinal", "documentId", "kind", "key", "label", "heading", "inForceFrom", "inForceTo",
           "status", "textLength", "textSha256", "noteCount", "fileSha256", "coverage", "structure"]
ROLES = {"mvp", "dependency", "interface"}
LEVELS = {"Teil": 1, "Buch": 1, "Kapitel": 2, "Titel": 2, "Hauptstück": 3, "Abschnitt": 4,
          "Unterabschnitt": 5, "Unterabsatz": 5}
KEY_PATTERN = re.compile(r"([1-9][0-9]*)([a-z]*)")
PROVISION_PATTERN = re.compile(r"Art\. ([1-9][0-9]*[a-z]?)(?: § ([1-9][0-9]*))?$")
ELI_PATTERN = re.compile(
    r"(?:https?://(?:www\.)?ris\.bka\.gv\.at/eli/)?([a-z]+/(?:(?:[ivx]+|[A-Z]{2})/)?[0-9]{4}/[0-9]+/A[0-9]+[a-z]?(?:P[0-9]+)?)/(?:NOR|L[A-Z]{2})[0-9]+")


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def load_capture(source):
    path = ROOT / source["path"]
    data = path.read_bytes()
    if sha256(data) != source["sha256"]:
        raise ValueError(f'Abweichende SHA-256-Prüfsumme für {source["id"]}.')
    return json.loads(data.decode("utf-8"))


def bound_sections(manifest, source, in_force):
    bound = OrderedDict()
    for section in manifest.get("sections", []):
        if section["sourceId"] != source["id"]:
            continue
        # Aussagen aus früheren Fassungen (Übergangsrecht) gehören nicht zum Inventar der geltenden.
        if section["documentId"] not in in_force:
            continue
        if section["paragraph"] in bound or section["role"] not in ROLES:
            raise ValueError(f'Mehrdeutige oder ungültige Manifestbindung für {ris_xml.place(section["paragraph"])}.')
        bound[section["paragraph"]] = section
    return bound


def paragraph_key(label):
    match = re.fullmatch(r"§ ([1-9][0-9]*[a-z]*)", label)
    return match[1] if match else None


def sort_key(key):
    """Paragraphen und Anlagen nach Nummer, angefügte Bestimmungen nach ELI-Adresse."""
    match = KEY_PATTERN.fullmatch(key)
    if match:
        return (0, int(match[1]), match[2])
    match = re.fullmatch(r"Anl\. ([1-9][0-9]*)", key)
    return (0, int(match[1]), "") if match else (1, 0, key)


class Trail:
    """Gliederung: nummerierte Einheiten mit ihrem Titel, je Ebene die letzte Überschrift."""

    UNITS = [("Teil", 1), ("Buch", 1), ("Kapitel", 2), ("Titel", 2), ("Hauptstück", 3),
             ("Unterabschnitt", 5), ("Unterabsatz", 5), ("Abschnitt", 4)]

    def __init__(self):
        self.units = {}

    def heading(self, block):
        text = block.text
        level = None
        for word, candidate in self.UNITS:
            if re.search(rf"\b{word}s?\b", text):
                level = candidate
                break
        if level is None:
            level = {"g1": 1, "kap": 2, "g1min": 3, "art": 3, "g2": None}.get(block.typ)
            if level is None:
                if self.units:
                    deepest = max(self.units)
                    self.units[deepest] = (self.units[deepest][0], text)
                return
        self.units = {k: v for k, v in self.units.items() if k < level}
        if block.typ == "g2":
            if not self.units:
                return
            previous = max(self.units)
            self.units[previous] = (self.units[previous][0], text)
        else:
            self.units[level] = (text, "")

    def text(self):
        parts = []
        for level in sorted(self.units):
            number, title = self.units[level]
            parts.append(f"{number} – {title}" if title else number)
        return " / ".join(parts)


def row_for(record, document, kind, key, coverage, trail, text):
    fields = document["fields"]
    return {
        "ordinal": 0,
        "documentId": record["id"],
        "kind": kind,
        "key": key,
        "label": record["paragraph"],
        "heading": ris_xml.paragraph_heading(document),
        "inForceFrom": record["inKraftVon"],
        "inForceTo": record["inKraftBis"],
        "status": "",
        "textLength": len(text),
        "textSha256": sha256(text.encode("utf-8")),
        "noteCount": ris_xml.note_count(document),
        "fileSha256": record["sha256"],
        "coverage": coverage,
        "structure": trail,
    }


def prepare(source_id, destination):
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    source = next(item for item in manifest["sources"] if item["id"] == source_id)
    capture = load_capture(source)
    directory = ROOT / source["directory"]
    records = capture["records"]
    bound = bound_sections(manifest, source, {record["id"] for record in records if record["inFassung"]})
    in_force = [record for record in records if record["inFassung"]]
    documents = {}
    for record in in_force:
        data = (directory / f"{record['id']}.xml").read_bytes()
        if sha256(data) != record["sha256"]:
            raise ValueError(f'Abweichendes Dokument {record["id"]} in {source_id}.')
        documents[record["id"]] = ris_xml.parse(data)
        if documents[record["id"]]["fields"].get("artikel_anlage") != record["paragraph"]:
            raise ValueError(f'Paragrafenbezeichnung weicht ab: {record["id"]}.')

    groups = {"document": [], "paragraph": [], "annex": [], "provision": []}
    for record in in_force:
        label = record["paragraph"]
        if record["dokumenttyp"] == "Norm" or label == "§ 0":
            kind, key = "document", "0"
        elif (key := paragraph_key(label)) is not None:
            kind = "paragraph"
        elif re.fullmatch(r"Anl\. [1-9][0-9]*", label):
            kind, key = "annex", label
        elif PROVISION_PATTERN.fullmatch(label):
            match = ELI_PATTERN.fullmatch(record["eli"])
            if not match:
                raise ValueError(f'Keine ELI-Adresse für die angefügte Bestimmung {record["id"]}.')
            path = match.group(1)
            tail = re.fullmatch(r"A([1-9][0-9]*[a-z]?)(?:P([1-9][0-9]*))?", path.rsplit("/", 1)[1])
            expected = f"Art. {tail[1]}" + (f" § {tail[2]}" if tail[2] else "")
            if expected != label:
                raise ValueError(f'ELI-Adresse {record["eli"]} passt nicht zu {label!r}.')
            kind, key = "provision", path

        else:
            raise ValueError(f'Unbekannte Bezeichnung {label!r} bei {record["id"]}.')
        groups[kind].append((key, record))

    # Mehrere Novellen können je einen "Art. 2" unter derselben ELI-Adresse anfügen (Oö. BauO 1994):
    # Dann gehört die Dokumentnummer zum Schlüssel.
    shared = {key for key, count in Counter(key for key, _ in groups["provision"]).items() if count > 1}
    groups["provision"] = [(f"{key.rsplit('/', 1)[0]}/{record['id']}/{key.rsplit('/', 1)[1]}" if key in shared else key, record)
                           for key, record in groups["provision"]]

    rows = []
    trail = Trail()
    bound_seen = set()
    for kind in ("document", "paragraph", "annex", "provision"):
        for key, record in sorted(groups[kind], key=lambda item: (sort_key(item[0]), item[0])):
            document = documents[record["id"]]
            text = ris_xml.norm_text(document)
            if kind == "document":
                coverage, status = "structure", "structure"
            elif kind == "paragraph":
                for block in ris_xml.structure(document):
                    trail.heading(block)
                coverage, status = "source", "text" if text else "empty"
            else:
                coverage, status = "source", "text" if text else "empty"
                trail = Trail()
            if kind in ("paragraph", "annex") and key in bound:
                section = bound[key]
                if (section["documentId"] != record["id"]
                        or section["fileSha256"] != record["sha256"]
                        or status != "text"):
                    raise ValueError(f'Die Manifestbindung für {ris_xml.place(key)} weicht vom archivierten Dokument ab.')
                coverage = section["role"]
                bound_seen.add(key)
            row = row_for(record, document, kind, key, coverage, trail.text(), text)
            row["status"] = status
            rows.append(row)
    if bound_seen != set(bound):
        raise ValueError(f'Im Normenstand fehlen gebundene Paragraphen: {sorted(set(bound) - bound_seen)}')

    # Außer Kraft getretene Paragraphen des Fassungsverlaufs erklären Nummernlücken.
    current_keys = {row["key"] for row in rows}
    lapsed = {}
    for record in records:
        if record["inFassung"]:
            continue
        key = paragraph_key(record["paragraph"])
        if key is None or key in current_keys:
            continue
        previous = lapsed.get(key)
        if previous is None or (previous["inKraftVon"], previous["id"]) < (record["inKraftVon"], record["id"]):
            lapsed[key] = record
    for key in sorted(lapsed, key=sort_key):
        record = lapsed[key]
        data = (directory / f"{record['id']}.xml").read_bytes()
        if sha256(data) != record["sha256"]:
            raise ValueError(f'Abweichendes Dokument {record["id"]} in {source_id}.')
        document = ris_xml.parse(data)
        text = ris_xml.norm_text(document)
        repealed = "aufgehoben durch" in record["kundmachungsorgan"] or ris_xml.repealed(document)
        status = "repealed" if repealed else "historic"
        row = row_for(record, document, "lapsed", key, "structure", "", text)
        row["status"] = status
        rows.append(row)

    lines = ["\t".join([INPUT_SCHEMA, source_id, source["fassungVom"], source["fassungAggregateSha256"],
                        str(len(rows))])]
    for index, row in enumerate(rows, start=1):
        row["ordinal"] = index
        for name in ("heading", "structure"):
            row[name] = " ".join(row[name].split())
        lines.append("\t".join(str(row[name]) for name in COLUMNS))
    Path(destination).write_text("\n".join(lines) + "\n", encoding="utf-8")
    return rows


def report(source_id, checked_path, rows_json, rows_markdown, rejected=None):
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    source = next(item for item in manifest["sources"] if item["id"] == source_id)
    lines = Path(checked_path).read_text(encoding="utf-8").splitlines()
    summary = OrderedDict()
    if rejected is None:
        header = lines[0].split("\t")
        if len(header) != 5 or header[0] != CHECKED_SCHEMA or header[1] != source_id:
            raise ValueError("Das Prüfergebnis gehört nicht zum angegebenen Normenstand.")
    for line in ([] if rejected is not None else lines[1:]):
        fields = line.split("\t")
        summary[fields[0]] = {"records": int(fields[1]), "text": int(fields[2]), "empty": int(fields[3]),
                              "repealed": int(fields[4]), "historic": int(fields[5]), "maxStem": int(fields[6]),
                              "coverage": dict(zip(("source", "mvp", "dependency", "interface", "structure"),
                                                   map(int, fields[7:12])))}
    capture = load_capture(source)
    bound = [section for section in manifest.get("sections", []) if section["sourceId"] == source_id]
    report = OrderedDict([
        ("schemaVersion", 1), ("sourceId", source_id), ("law", source["law"]),
        ("abbreviation", source["abbreviation"]), ("gesetzesnummer", source["gesetzesnummer"]),
        ("fassungVom", source["fassungVom"]), ("fassungAggregateSha256", source["fassungAggregateSha256"]),
        ("documents", source["fassungDocuments"]),
        ("inventoryStatus", "rejected" if rejected is not None else "checked"),
        ("inventoryMessage", rejected or ""),
        ("inventoryNote", source.get("inventoryNote", "")), ("checked", summary),
        ("statementCount", sum(len(section["statements"]) for section in bound)),
        ("boundSections", [OrderedDict([
            ("paragraph", section["paragraph"]), ("documentId", section["documentId"]),
            ("role", section["role"]), ("statements", len(section["statements"]))]) for section in bound]),
        ("verlauf", OrderedDict([("documents", source["documents"]),
                                 ("versions", dict(Counter(
                                     record["paragraph"] for record in capture["records"]).most_common(12)))])),
    ])
    Path(rows_json).write_text(json.dumps(report, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    out = [f"# Inventar {source['abbreviation']} – Fassung vom {source['fassungVom']}", "",
           f"Quelle: `{source_id}`, {source['fassungDocuments']} Dokumente der Fassung, "
           f"Fassungsverlauf mit {source['documents']} Dokumenten. Sammelhash "
           f"`{source['fassungAggregateSha256']}`.", "",
           "| Datensatzart | Einträge | mit Text | ohne Text | aufgehoben | frühere Fassung | höchste Stammnummer | Quelle | MVP | Abhängigkeit | Schnittstelle | Struktur |",
           "|---|---|---|---|---|---|---|---|---|---|---|---|"]
    for kind, item in summary.items():
        c = item["coverage"]
        out.append(f"| {kind} | {item['records']} | {item['text']} | {item['empty']} | {item['repealed']} | "
                   f"{item['historic']} | {item['maxStem']} | {c['source']} | {c['mvp']} | {c['dependency']} | "
                   f"{c['interface']} | {c['structure']} |")
    if rejected is not None:
        out += ["", f"**Befund:** Die Inventarprüfung lehnt den Normenstand erwartungsgemäß ab: {rejected}", "",
                source.get("inventoryNote", "")]
    out += ["", "Gebundene Paragraphen mit Quellausschnitten im Manifest:", ""]
    out += [f"- {ris_xml.place(section['paragraph'])} (`{section['documentId']}`, {section['role']}, "
            f"{len(section['statements'])} Aussagen)" for section in bound] or ["– keine –"]
    Path(rows_markdown).write_text("\n".join(out) + "\n", encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    prepare_command = commands.add_parser("prepare", help="Inventardatei für Lean schreiben")
    prepare_command.add_argument("source", help="Quellen-ID im Manifest")
    prepare_command.add_argument("destination", type=Path)
    report_command = commands.add_parser("report", help="Bericht aus dem Lean-Prüfergebnis schreiben")
    report_command.add_argument("source", help="Quellen-ID im Manifest")
    report_command.add_argument("checked", type=Path, help="geprüfte Inventardatei aus Lean")
    report_command.add_argument("json", type=Path)
    report_command.add_argument("markdown", type=Path)
    report_command.add_argument("--rejected", help="Ablehnung des Inventars als erwarteter Befund")
    args = parser.parse_args()
    try:
        if args.command == "prepare":
            rows = prepare(args.source, args.destination)
            print(f"{args.source}: {len(rows)} Datensätze nach {args.destination}")
        else:
            report(args.source, args.checked, args.json, args.markdown, args.rejected)
    except (OSError, ValueError, KeyError, StopIteration) as error:
        print(str(error), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

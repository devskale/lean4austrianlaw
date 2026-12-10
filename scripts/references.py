#!/usr/bin/env python3
"""Querverweise einer Fassung sammeln, einordnen und für die Prüfung in Lean aufbereiten.

Die Sammlung und Einordnung ist eine Heistik des Skripts und damit "gelesen",
nicht bewiesen: Sie entscheidet, welche Fundstellen als Verweis gelten und ob
ein Verweis die eigene Vorschrift meint. Lean prüft nur die so ausgewählten
inneren Verweise: Jeder muss eine in Kraft stehende Stelle derselben
Vorschrift nennen. Die nicht geprüften Verweise werden mit ihrer Art gezählt.
"""

import argparse
import hashlib
import json
import re
import sys
from collections import Counter
from pathlib import Path

import ris_xml

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "sources/manifest.json"

REFERENCE = re.compile(
    r"§§?\s*((?:\d+[a-z]?)(?:\s*(?:bis|und|oder|bzw|sowie|,)\s*\d+[a-z]?)*)")
CONNECTOR = re.compile(r"\s*(bis|und|oder|bzw|sowie|,|–|—|-)\s*")
STOP = {"Abs", "Z", "Satz", "Sätze", "Art", "Anl", "lit", "subpkt", "HG", "BG", "BGBl", "Nr", "S",
        "Fassung", "idF", "idgF", "ABl", "EU", "EWR", "Nr.", "Abs.", "Z.", "Art.", "Anl.", "lit.", "bzw", "a", "b",
        "c", "d", "e", "f", "g", "h", "Sa", "Hs", "Teil", "Kapitel", "Hauptstück", "Abschnitt", "Zeile", "Spalte"}
LAW_ENDING = re.compile(
    r"(gesetz|gesetzes|gesetzbuch|gesetzbuches|ordnung|buch|buches|blatt|abkommen|pakt|richtlinie|verordnung|"
    r"konvention|vertrag|code|statut)$", re.I)
HISTORIC = re.compile(
    r"Fassung|Entfall|Aufhebung|aufgehoben|außer Kraft|außerkraft|galten|galt|Inkrafttreten|in Kraft|Übergang|"
    r"Weitergeltung|\(Anm\.|bisherigen|früheren", re.I)
INSTRUCTION = re.compile(
    r"Inhaltsverzeichnis|lautet|entfällt|entfallen|aufgehoben|eingefügt|angehängt|Kundmachungsorgan|"
    r"Bundesgesetzblatt|BGBl\.|Novelle|treten (?:mit|ab|am|beginnend)", re.I)


def law_token(token):
    """Eine Gesetzesabkürzung (mindestens zwei Großbuchstaben) oder ein Gesetzestitel."""
    word = token.strip(".,;:)„“\"'(")
    if not word or word in STOP or len(word) < 2:
        return False
    if sum(1 for c in word if c.isupper()) >= 2:
        return True
    return bool(LAW_ENDING.search(word))


def external(before, after, own):
    """Nennt der Zusammenhang eine andere Vorschrift? Gesucht wird bis zum Satzende
    nach dem Verweis und im unmittelbar vorangestellten Wort."""
    for token in after.split()[:9]:
        word = token.strip(".,;:)„“\"'(")
        if word in STOP or re.fullmatch(r"\d+[a-z]?|[1-9]", word):
            continue
        if law_token(token) and word != own:
            return True
        if token.endswith((".", ":", ";", "?", "!")) and not re.fullmatch(r"\d+\.", token):
            break
    tail = before.split()[-2:]
    if tail and law_token(tail[-1]) and tail[-1].strip(".,;:)„“\"'(") != own:
        return True
    return False


def expand(expression):
    """Die Ziffernfolge eines Verweises auflösen; `bis` mit reinen Nummern wird zum Bereich."""
    parts = [p for p in CONNECTOR.split(expression) if p.strip()]
    keys = []
    index = 0
    while index < len(parts):
        part = parts[index].strip()
        if re.fullmatch(r"\d+[a-z]?", part):
            if index + 2 < len(parts) and parts[index + 1] in ("bis", "–", "—", "-") \
                    and re.fullmatch(r"\d+", part) and re.fullmatch(r"\d+", parts[index + 2].strip()):
                first, last = int(part), int(parts[index + 2].strip())
                keys.extend(str(n) for n in range(first, min(last, first + 400) + 1))
                index += 3
                continue
            keys.append(part)
        index += 1
    return keys


def classify(kind, before, after, own):
    if kind == "provision":
        return "instruction"
    if external(before, after, own):
        return "external"
    context = before + after
    if INSTRUCTION.search(context):
        return "instruction"
    if HISTORIC.search(context):
        return "historic"
    return "plain"


def collect(source):
    """Alle Verweise der Fassung mit Quelle, Ziel, Art und Fundstelle."""
    sys.path.insert(0, str(ROOT / "scripts"))
    from fetch_sources import load_capture
    capture = load_capture(source)
    directory = ROOT / source["directory"]
    records = [record for record in capture["records"] if record["inFassung"]]
    kinds = {}
    for record in records:
        label = record["paragraph"]
        if record["dokumenttyp"] == "Norm" or label == "§ 0":
            kinds[record["id"]] = "document"
        elif re.fullmatch(r"§ [1-9][0-9]*[a-z]*", label):
            kinds[record["id"]] = "paragraph"
        elif re.fullmatch(r"Anl\. [1-9][0-9]*", label):
            kinds[record["id"]] = "annex"
        else:
            kinds[record["id"]] = "provision"
    own = source["abbreviation"].split(" ")[0]
    references = []
    for record in records:
        kind = kinds[record["id"]]
        if kind == "document":
            continue
        text = ris_xml.norm_text(ris_xml.parse((directory / f"{record['id']}.xml").read_bytes()))
        label = record["paragraph"]
        for match in REFERENCE.finditer(text):
            before = text[max(0, match.start() - 90):match.start()]
            after = text[match.end():match.end() + 80]
            category = classify(kind, before, after, own)
            for key in expand(match.group(1)):
                quote_start = max(0, match.start() - 60)
                quote = text[quote_start:min(len(text), match.end() + 40)]
                references.append({
                    "source": label, "sourceKind": kind, "documentId": record["id"], "target": key,
                    "kind": category, "quote": quote,
                })
    return references, {record["paragraph"][2:] for record in records if kinds[record["id"]] == "paragraph"}


def lean_string(text):
    return json.dumps(text, ensure_ascii=False)


def write_lean(source, references, in_force, target):
    """Lean-Datei mit den inneren Verweisen, den geltenden Stellen und dem Prüfsatz schreiben."""
    plain = [reference for reference in references if reference["kind"] == "plain"]
    dangling = sorted({(r["source"], r["target"]) for r in plain if r["target"] not in in_force},
                      key=lambda pair: (int(re.sub(r"\D", "", pair[0]) or 0), pair[0], int(re.sub(r"\D", "", pair[1]) or 0), pair[1]))
    namespace = "AustrianLegalLean.Refs." + source["abbreviation"].replace(" ", "")
    lines = ["import AustrianLegalLean.Statutes.References", "", "/-!",
             f"ERZEUGT durch scripts/references.py aus {source['id']} – nicht von Hand ändern.",
             f"Innere Verweise ({len(plain)}), geprüft gegen die {len(in_force)} geltenden Stellen der Fassung.",
             "Die Auswahl der Verweise und ihre Einordnung als innerlich trifft das Skript.", "-/",
             f"namespace {namespace}", "", "open AustrianLegalLean.Refs", "",
             "/-- Geltende Paragraphen der Fassung nach Schlüssel. -/",
             "def inForce : List String :="]
    keys = sorted(in_force, key=lambda key: (int(re.sub(r"\D", "", key)), key))
    lines += ["  [" + ", ".join(lean_string(key) for key in keys) + "]", "",
              "/-- Innere Verweise: Quelle, Ziel und Fundstelle. -/", "def references : List Ref :="]
    for index, reference in enumerate(plain):
        head = "  [" if index == 0 else ""
        tail = "," if index < len(plain) - 1 else "]"
        lines.append(f"{head}⟨{lean_string(reference['source'])}, {lean_string(reference['target'])}, "
                     f"{lean_string(reference['quote'])}⟩{tail}")
    lines += ["", "set_option maxRecDepth 65536", "set_option maxHeartbeats 4000000", ""]
    if not dangling:
        lines += ["/-- Jeder innere Verweis nennt eine geltende Stelle derselben Vorschrift. -/",
                  "theorem allResolve : references.all (Ref.ok inForce) = true := by decide", ""]
    else:
        lines += ["/-- Die inneren Verweise ohne geltendes Ziel, bewiesen durch Rechnung. -/",
                  "theorem dangling : (references.filter fun r => !(Ref.ok inForce r)).map Ref.target =",
                  "  [" + ", ".join(lean_string(target) for _, target in dangling) + "] := by decide", ""]
    lines += ["end " + namespace, ""]
    Path(target).write_text("\n".join(lines), encoding="utf-8")
    return plain, dangling


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", help="Quellen-ID im Manifest")
    parser.add_argument("lean", type=Path, help="zu schreibende Lean-Datei")
    args = parser.parse_args()
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    source = next(item for item in manifest["sources"] if item["id"] == args.source)
    references, in_force = collect(source)
    plain, dangling = write_lean(source, references, in_force, args.lean)
    counts = Counter(reference["kind"] for reference in references)
    print(f"{source['abbreviation']}: {len(references)} Einzelverweise, davon {counts.get('external', 0)} äußere, "
          f"{counts.get('historic', 0)} zeitlich bestimmte, {counts.get('instruction', 0)} in Änderungsanweisungen, "
          f"{len(plain)} innerliche; davon {len(dangling)} ohne geltendes Ziel.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, StopIteration) as error:
        print(str(error), file=sys.stderr)
        raise SystemExit(1)

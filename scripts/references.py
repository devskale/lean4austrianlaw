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
from fetch_sources import lean_name, slug

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "sources/manifest.json"

REFERENCE = re.compile(
    r"§§?\.*\)?\s*((?:\d+[a-z]?)(?:\s*(?:bis|und|u\.|oder|bzw|sowie|,|–|—|-)\s*\d+[a-z]?)*)")
# "§§ 2 Abs 2, (§) 3": das eingeklammerte Zeichen steht im Salzburger Baupolizeigesetz so.
CONNECTOR = re.compile(r"\s*(bis|und|u\.|oder|bzw|sowie|,|–|—|-)\s*")
# §-Zeichen ohne Nummer, gelesen: "in den vorhergehenden §§.in Rücksicht einer neuen Bauführung".
UNNUMBERED = {("ABGB", "§ 342")}
STOP = {"Abs", "Z", "Satz", "Sätze", "Art", "Anl", "lit", "subpkt", "HG", "BG", "BGBl", "Nr", "S",
        "Fassung", "idF", "idgF", "ABl", "EU", "EWR", "Nr.", "Abs.", "Z.", "Art.", "Anl.", "lit.", "bzw", "a", "b",
        "c", "d", "e", "f", "g", "h", "Sa", "Hs", "Teil", "Kapitel", "Hauptstück", "Abschnitt", "Zeile", "Spalte"}
SKIP = {"ff", "Oö", "NÖ", "Stmk", "Bgld", "Sbg", "Vbg"}
# Einzeln gelesen: Das andere Gesetz steht erst am Ende einer langen Aufzählung.
READ_EXTERNAL = {("MRG", "§ 37", "62"): "AußStrG", ("MRG", "§ 37", "65"): "AußStrG",
                 **{("TBO 2022", "§ 34", key): "Tiroler Raumordnungsgesetz 2022" for key in ("44", "55", "75", "84", "120")},
                 **{("TBO 2022", "§ 8", key): "Tiroler Raumordnungsgesetz 2022" for key in ("43", "47a", "48", "50")},
                 ("Sbg. BauPolG", "§ 2", "36"): "Salzburger Raumordnungsgesetz 2009",
                 ("Vbg. BauG", "§ 26", "12"): "Raumplanungsgesetz", ("Vbg. BauG", "§ 26a", "12"): "Raumplanungsgesetz",
                 ("Vbg. BauG", "§ 38", "36"): "Bauproduktegesetz",
                 ("Bgld. BauG", "§ 30", "81"): "Eisenstädter Stadtrecht",
                 **{("Bgld. BauG", "§ 33", key): "Burgenländisches Raumplanungsgesetz" for key in ("14b", "20", "25")},
                 ("Bgld. BauG", "§ 35", "52"): "Burgenländische Bauordnung 1969"}
# Inkrafttreten von Novellen: Die Bestimmung zählt geänderte Stellen auf, auch später wieder entfallene.
COMMENCEMENT = {("Stmk. BauG", "§ 120a"), ("Sbg. BauPolG", "§ 24"), ("Sbg. BauPolG", "§ 24a"),
                ("Sbg. BauPolG", "§ 24b"), ("Sbg. BauTG 2015", "§ 57"), ("Bgld. BauG", "§ 35")}
LAW_ENDING = re.compile(
    r"(gesetz|gesetzes|gesetzbuch|gesetzbuchs|gesetzbuches|ordnung|buch|buches|blatt|abkommen|pakt|richtlinie|verordnung|"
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
        if word in STOP or word in SKIP or re.fullmatch(r"\d+[a-z]?|[1-9]", word):
            continue  # "ff." und Länderkürzel wie "Oö." beenden den Satz nicht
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
        read = [match.span() for match in REFERENCE.finditer(text)]
        for sign in re.finditer("§+", text):
            if not any(start <= sign.start() < end for start, end in read) and (own, label) not in UNNUMBERED:
                raise ValueError(f"{own} {label}: §-Zeichen nicht als Verweis gelesen: "
                                 f"{text[max(0, sign.start() - 40):sign.end() + 40]}")
        for match in REFERENCE.finditer(text):
            before = text[max(0, match.start() - 90):match.start()]
            after = text[match.end():match.end() + 80]
            category = classify(kind, before, after, own)
            if (source["abbreviation"], label) in COMMENCEMENT and category == "plain":
                category = "historic"
            if match.start() == 0 and label == "§ " + match.group(1):
                continue  # Der Text beginnt mit der eigenen Paragraphenzahl (Sbg. BauPolG), kein Verweis.
            for key in expand(match.group(1)):
                quote_start = max(0, match.start() - 60)
                quote = text[quote_start:min(len(text), match.end() + 40)]
                references.append({
                    "source": label, "sourceKind": kind, "documentId": record["id"], "target": key,
                    "kind": "external" if (source["abbreviation"], label, key) in READ_EXTERNAL else category,
                    "quote": quote,
                })
    return references, {record["paragraph"][2:] for record in records if kinds[record["id"]] == "paragraph"}


def lean_string(text):
    return json.dumps(text, ensure_ascii=False)


def dedup_first(keys):
    """Verschiedene Schlüssel in der Reihenfolge ihres ersten Auftretens."""
    seen, out = set(), []
    for key in keys:
        if key not in seen:
            seen.add(key)
            out.append(key)
    return out


def key_number(key):
    stem, suffix = re.fullmatch(r"(\d+)([a-z]*)", key).groups()
    code = 0
    for letter in suffix:
        code = code * 27 + (ord(letter) - 96)
    return int(stem) * 1048576 + code


# Dieselben Beispiele wie `keyOf_examples` in References.lean: beide Kodierungen müssen übereinstimmen.
if [key_number(key) for key in ("55", "17a", "2ab")] != [55 * 1048576, 17 * 1048576 + 1, 2 * 1048576 + 29]:
    raise ValueError("key_number weicht von keyOf in References.lean ab.")


def balanced_tree(numbers):
    """Aus aufsteigenden Zahlen einen möglichst ausgeglichenen Suchbaum als Lean-Literal.
    Der Kernel geht Listen nur langsam durch; im Baum braucht jede Suche einen Weg von der Wurzel."""
    if not numbers:
        return "Tree.leaf"
    middle = len(numbers) // 2
    return f"(Tree.node {balanced_tree(numbers[:middle])} {numbers[middle]} {balanced_tree(numbers[middle + 1:])})"


def write_lean(source, references, in_force, target):
    """Lean-Datei mit den inneren Verweisen, den geltenden Stellen und den Prüfsätzen schreiben.
    Das Skript sammelt die Verweise, setzt die Zahlen der geltenden Stellen in einen Suchbaum
    und nennt die Verweise ohne Ziel; Lean prüft: Der Baum ist sortiert und trägt genau die
    Schlüssel der Fassung, die Zahlen unterscheiden die Schlüssel, und jeder Verweis findet
    sein Ziel im Baum oder steht in der Liste ohne Ziel."""
    plain = [reference for reference in references if reference["kind"] == "plain"]
    keys = sorted(in_force, key=key_number)
    numbers = sorted({key_number(key) for key in keys})
    dangling_refs = [reference for reference in plain if reference["target"] not in in_force]
    namespace = "AustrianLegalLean.Refs." + lean_name(source["abbreviation"])
    lines = ["import AustrianLegalLean.Statutes.References", "", "/-!",
             f"ERZEUGT durch scripts/references.py aus {source['id']} – nicht von Hand ändern.",
             f"Innere Verweise ({len(plain)}), geprüft gegen die {len(keys)} geltenden Stellen der Fassung.",
             "Die Auswahl der Verweise und ihre Einordnung als innerlich trifft das Skript; die",
             "Zahlen und den Baum setzt das Skript, die Prüfungen trifft Lean.", "-/",
             f"namespace {namespace}", "", "open AustrianLegalLean.Refs", "",
             "set_option maxRecDepth 65536", "set_option maxHeartbeats 4000000", "",
             "/-- Geltende Paragraphen der Fassung nach Schlüssel. -/",
             "def inForceKeys : List String :=", "  [" + ", ".join(lean_string(key) for key in keys) + "]", "",
             "/-- Ihre Zahlen als Suchbaum. -/",
             "def inForceTree : Tree := " + balanced_tree(numbers), "",
             "/-- Innere Verweise: Quelle, Ziel und Fundstelle. -/", "def references : List Ref :="]
    for index, reference in enumerate(plain):
        head = "  [" if index == 0 else ""
        tail = "," if index < len(plain) - 1 else "]"
        lines.append(f"{head}⟨{lean_string(reference['source'])}, {lean_string(reference['target'])}, "
                     f"{lean_string(reference['quote'])}⟩{tail}")
    lines += ["",
              "/-- Der Baum ist sortiert. -/",
              "theorem inForce_sorted : inForceTree.ok none none = true := by decide", "",
              "/-- Er trägt genau die Zahlen der geltenden Schlüssel, aufsteigend. -/",
              "theorem inForce_keys : inForceTree.toList = inForceKeys.map keyOf := by",
              "  rw [← Tree.keys_eq]",
              "  decide", "",
              "/-- Die Zahlen unterscheiden die geltenden Schlüssel und die Ziele der Verweise. -/",
              "theorem keys_distinct : (inForceKeys ++ references.map Ref.target).all (fun key => "
              "decide (nameOf (keyOf key) = key)) = true := by decide", "",
              "/-- Die Verweise ohne geltendes Ziel, in der Reihenfolge ihres Auftretens. -/",
              "def danglingRefs : List Ref := ["
              + ", ".join(f"⟨{lean_string(reference['source'])}, {lean_string(reference['target'])}, "
                          f"{lean_string(reference['quote'])}⟩" for reference in dangling_refs) + "]", "",
              "/-- Der Suchweg findet genau diese Verweise nicht. -/",
              "theorem dangling_refs : references.filter (fun r => !inForceTree.contains (keyOf r.target)) = danglingRefs := by",
              "  decide", "",
              "/-- Dieselben Verweise: ihre Ziele. -/",
              "theorem dangling_targets : (references.filter fun r => !inForceTree.contains (keyOf r.target)).map Ref.target = ["
              + ", ".join(lean_string(reference["target"]) for reference in dangling_refs) + "] := by",
              "  rw [dangling_refs]",
              "  rfl", "",
              "/-- Dieselben Verweise: ihre Quellen. -/",
              "theorem dangling_sources : (references.filter fun r => !inForceTree.contains (keyOf r.target)).map Ref.source = ["
              + ", ".join(lean_string(reference["source"]) for reference in dangling_refs) + "] := by",
              "  rw [dangling_refs]",
              "  rfl", ""]
    targets = ", ".join(lean_string(reference["target"]) for reference in dangling_refs)
    if not dangling_refs:
        lines += ["/-- Jeder innere Verweis nennt eine geltende Stelle derselben Vorschrift. -/",
                  "theorem allResolve : ∀ ref ∈ references, ref.target ∈ inForceKeys :=",
                  "  all_resolve references inForceTree inForceKeys inForce_sorted inForce_keys keys_distinct dangling_targets",
                  ""]
    else:
        lines += ["/-- Jeder innere Verweis nennt eine geltende Stelle oder ein Ziel aus der bewiesenen Liste ohne Ziel. -/",
                  f"theorem everyReference : ∀ ref ∈ references, ref.target ∈ inForceKeys ∨ ref.target ∈ [{targets}] :=",
                  "  every_reference references _ inForceTree inForceKeys inForce_sorted inForce_keys keys_distinct dangling_targets",
                  ""]
    lines += ["end " + namespace, ""]
    Path(target).write_text("\n".join(lines), encoding="utf-8")
    return {"plain": len(plain), "inForce": len(keys),
            "targets": len({key_number(reference["target"]) for reference in plain}),
            "danglingTargets": dedup_first([reference["target"] for reference in dangling_refs]),
            "danglingReferences": [{"source": reference["source"], "target": reference["target"],
                                    "quote": reference["quote"]} for reference in dangling_refs],
            "kinds": dict(Counter(reference["kind"] for reference in references)), "total": len(references)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", help="Quellen-ID im Manifest")
    parser.add_argument("lean", type=Path, help="zu schreibende Lean-Datei")
    parser.add_argument("--reports", type=Path, default=Path("reports"), help="Verzeichnis für den Bericht")
    args = parser.parse_args()
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    source = next(item for item in manifest["sources"] if item["id"] == args.source)
    references, in_force = collect(source)
    summary = write_lean(source, references, in_force, args.lean)
    summary.update({"sourceId": source["id"], "abbreviation": source["abbreviation"],
                    "note": "Sammlung und Einordnung der Verweise trifft das Skript; die Auflösung der inneren "
                            "Verweise prüft Lean (siehe die erzeugte Datei)."})
    dangling = [reference["target"] for reference in summary["danglingReferences"]]
    report = args.reports / f"verweise-{slug(source['abbreviation'])}.json"
    report.write_text(json.dumps(summary, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    kinds = summary["kinds"]
    print(f"{source['abbreviation']}: {summary['total']} Einzelverweise, davon {kinds.get('external', 0)} äußere, "
          f"{kinds.get('historic', 0)} zeitlich bestimmte, {kinds.get('instruction', 0)} in Änderungsanweisungen, "
          f"{summary['plain']} innerliche mit {summary['targets']} verschiedenen Zielen; "
          f"davon {len(summary['danglingReferences'])} ohne geltendes Ziel.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, StopIteration) as error:
        print(str(error), file=sys.stderr)
        raise SystemExit(1)

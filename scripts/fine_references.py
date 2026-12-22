#!/usr/bin/env python3
"""Querverweise auf Absatz-, Ziffern- und Buchstabenebene prüfen.

Ergänzt scripts/references.py, das nur ganze Paragraphen prüft. Gelesen werden Ketten wie
"§§ 35 Abs. 1 Z 4, 36 Abs. 1 Z 4, 7 oder 8" und Verweise ohne Paragraph ("Abs. 2", "Z 1", "lit. a");
diese beziehen sich auf den Paragraphen und Absatz, in dem sie stehen. Sammlung und Einordnung trifft
das Skript. Ob die genannten Stellen bestehen, prüft Lean an der erzeugten Datei noch einmal.

Nicht erkannt wird ein Verweis, dessen Ziel noch besteht, aber einen anderen Inhalt bekommen hat.
Nicht geprüft werden: Verweise auf andere Vorschriften, Inkrafttretens- und Änderungsbestimmungen
(sie nennen auch frühere Fassungen), Verweise auf einzelne Sätze, sublit. und Anlagen.

  python3 scripts/fine_references.py <Verzeichnis für die Lean-Dateien> [--reports VERZEICHNIS] [-v]
"""
import argparse
import json
import re
from collections import Counter
from pathlib import Path

import ris_xml
from fetch_sources import load_capture
from references import HISTORIC, INSTRUCTION, balanced_tree, external, key_number, law_token, lean_string

ROOT = Path(__file__).resolve().parents[1]
LAWS = {"ABGB": "ABGB", "BVergG 2018": "BVergG2018", "BVergGKonz 2018": "BVergGKonz2018",
        "BVergGVS 2012": "BVergGVS2012", "MRG": "MRG"}
# Schluss- und Übergangsbestimmungen: Sie zählen geänderte Stellen auf, oft in früheren Fassungen.
COMMENCEMENT = {"ABGB": {"1503"}, "BVergG": {"376"}, "BVergGKonz": {"118"}, "BVergGVS": {"145"},
                # § 49i erklärt den aufgehobenen § 16 Abs. 6a für frühere Valorisierungen weiter anwendbar; § 58 regelt
                # das Inkrafttreten, auch zu § 57 Abs. 2 (Änderung des EStG 1972), den das RIS nicht wiedergibt.
                "MRG": {"49i", "58"}}
# "die Bestimmungen des Abs. 2 Z 1 bis 4 des § 57": Der Paragraph steht hinter der Kette.
PARAGRAPH_AFTER = re.compile(r"\s*des § (\d+[a-z]*)(?!\w)")

HEAD = (r"§§?\.*|(?<!\w)(?:Abs(?:ätze[ns]?|atz(?:es)?|\.)|Z(?:iffern?)?(?=\s*\d)|lit\.?(?=\s*[a-z]\b)"
        r"|sublit\.?(?=\s*[a-z]))")
ORDINAL = r"(?:(?:ers|zwei|drit|vier|fünf|sechs|sieben|ach|neun|letz|vorletz)te[rn]?)"
TOKEN = re.compile(
    r"\s*(?:(?P<head>" + HEAD + r")"
    r"|(?P<num>\d+[a-z]*(?![\w%])(?!\.\s?\d)(?!,\d))"
    r"|(?P<let>(?P<one>[a-z])(?P=one)?(?![\w.]))"
    r"|(?P<satz>" + ORDINAL + r"(?:(?:,\s*|\s+(?:und|oder|bis)\s+)" + ORDINAL + r")*\s+(?:Satz|Halbsatz|Fall)|Satz\s+\d)"
    r"|(?P<conn>(?:in Verbindung mit|iVm|jeweils|bis|und|oder|bzw\.|sowie|,|–|-)(?!\w)"
    r"(?:\s+(?:den|die|der|des|dem|in|nach|gemäß))*(?=\s*(?:§|Abs|Z\s?\d|lit|sublit|\d|[a-z]\b|bis|und|oder|bzw|" + ORDINAL + r"))))")
START = re.compile(r"(?:" + HEAD + r")(?=\s*[\da-z])")
FOREIGN_HEAD = re.compile(r"(?:Art\.|Artikels?|Anhang(?:s|es)?|Anl\.|Anlage)\s*[\dIVX]*[a-z]?,?\s*$")


def head_level(head):
    if head.startswith("§"):
        return 0
    if head.startswith("sublit"):
        return 4
    return {"A": 1, "Z": 2, "l": 3}[head[0]]


def span(first, last):
    """Bereich `first bis last`; mit Buchstabenzusätzen nur die Enden."""
    if first.isdigit() and last.isdigit() and int(first) < int(last) < int(first) + 400:
        return [str(n) for n in range(int(first), int(last) + 1)]
    if len(first) == len(last) == 1 and first.isalpha() and last.isalpha() and first < last:
        return [chr(c) for c in range(ord(first), ord(last) + 1)]
    return [first, last]


def number(key):
    return int(re.match(r"\d+", key)[0])


def parse_chain(text, start, units, reread):
    """Eine Verweiskette ab `start` lesen: Pfade (§, Abs, Z, lit) und Ende. None heißt: nicht genannt."""
    tokens, position = [], start
    while True:
        match = TOKEN.match(text, position)
        if not match:
            break
        kind = next(k for k in ("head", "num", "let", "satz", "conn") if match[k])
        tokens.append((kind, match[kind], match.end()))
        position = match.end()
    while tokens and tokens[-1][0] in ("conn", "head"):
        tokens.pop()
    path, level, plural, out, previous, end = [None] * 5, None, False, [], None, start
    for index, (kind, value, stop) in enumerate(tokens):
        if kind == "head":
            level = head_level(value)
            plural = plural or value.startswith("§§")
            path[level:] = [None] * (5 - level)
            previous = None
        elif kind in ("num", "let"):
            if (kind == "let") != (level >= 3):
                break
            follow = tokens[index + 1] if index + 1 < len(tokens) else None
            deeper = head_level(follow[1]) if follow and follow[0] == "head" else None
            if level > 0 and previous is not None and path[0]:
                # "§§ 89 Abs. 3 bzw. 260 Abs. 3" und "§§ 4 Abs. 1 bzw. 167": wieder ein Paragraph.
                here = (value, None, None) if level == 1 else (path[1], value, None)
                if (deeper and 0 < deeper <= level) or (
                        plural and kind == "num" and value in units and number(value) > number(path[0])
                        and here not in units.get(path[0], ())):
                    reread.append({"after": f"§ {path[0]}", "read": f"§ {value}", "quote": text[start:tokens[-1][2]]})
                    level, previous = 0, None
            values = [value]
            if previous is not None and tokens[index - 1][0] == "conn" and tokens[index - 1][1].split()[0] in ("bis", "–", "-"):
                values = span(previous, value)[1:]
            path[level + 1:] = [None] * (4 - level)
            for item in values:
                path[level] = item
                if not (deeper and deeper > level and item == values[-1]):  # sonst folgt die genauere Angabe
                    out.append(tuple(path[:4]))
            previous = value
        end = stop
    return out, end


def walk(document):
    """Textstücke mit ihrem Ort: (Abs, Z, lit, Text). Fußnoten und Anmerkungen des RIS bleiben weg."""
    for absatz, text, items in ris_xml.absaetze(document):
        if absatz == "fn" or re.match(r"\(?Anm\.", text):
            continue
        yield absatz, None, None, ris_xml.normalized(text)
        ziffer = None
        for item in items:
            if re.match(r"\(?Anm\.", item.text):
                continue
            symbol = item.symbol.strip().rstrip(".)")
            buchstabe = None
            if item.level <= 1:
                ziffer = symbol if re.fullmatch(r"\d+[a-z]*", symbol) else None
            if re.fullmatch(r"[a-z]", symbol) and item.level <= 2:
                buchstabe = symbol
            yield absatz, ziffer, buchstabe, ris_xml.normalized(item.text)


def units_of(document):
    """Vorhandene Stellen eines Paragraphen als Pfade (Abs, Z, lit); None = ohne Nummer."""
    return {(absatz, ziffer, buchstabe) for absatz, ziffer, buchstabe, _ in walk(document)}


def read(record):
    return ris_xml.parse((ROOT / record["path"]).read_bytes())


def classify(key, path, before, after, own):
    if key in COMMENCEMENT.get(own, ()):
        return "commencement"
    if FOREIGN_HEAD.search(before):
        return "external"
    if path[0] is not None:
        if external(before, after, own):
            return "external"
    elif after.split() and law_token(after.split()[0]) and after.split()[0].strip(".,;:)") != own:
        return "external"
    near = before[-60:] + after[:60]
    if INSTRUCTION.search(near):
        return "instruction"
    return "historic" if HISTORIC.search(near) else "plain"


def collect(records, own):
    """Feine Verweise der geltenden Paragraphen, ihre Stellen und die umgedeuteten Nummern."""
    current = {r["paragraph"][2:]: r for r in records
               if r["inFassung"] and re.fullmatch(r"§ [1-9]\d*[a-z]*", r["paragraph"])}
    documents = {key: read(record) for key, record in current.items()}
    units = {key: units_of(document) for key, document in documents.items()}
    references, reread = [], []
    for key, document in documents.items():
        for absatz, ziffer, buchstabe, text in walk(document):
            position = 0
            while match := START.search(text, position):
                chain, end = parse_chain(text, match.start(), units, reread)
                position = max(end, match.end())
                before, after = text[max(0, match.start() - 90):match.start()], text[end:end + 80]
                behind = PARAGRAPH_AFTER.match(after)
                if behind and behind[1] in units and chain and all(p[0] is None and p[1] for p in chain):
                    chain = [(behind[1], *path[1:]) for path in chain]
                for path in chain:
                    if path[1:] == (None, None, None):
                        continue  # ganzer Paragraph: references.py
                    target = list(path)
                    if path[0] is None:
                        target[0] = key
                        if path[1] is None:
                            target[1] = absatz
                            if path[2] is None:
                                target[2] = ziffer
                    references.append({
                        "source": (key, absatz, ziffer, buchstabe), "document": current[key]["id"], "target": tuple(target),
                        "kind": classify(key, path, before, after, own),
                        "quote": text[max(0, match.start() - 60):end + 40]})
    return references, units, reread


def exists(target, units):
    return target[1:] in units.get(target[0], ())


def show(place):
    return f"§ {place[0]}" + "".join(f" {name} {value}" for name, value in zip(("Abs.", "Z", "lit."), place[1:]) if value)


def history(records, target):
    """Bis wann gab es das Ziel, und gibt es dieselbe Ziffer heute ohne oder mit einem einzigen anderen Absatz?"""
    versions = sorted((r for r in records if r["paragraph"] == f"§ {target[0]}"), key=lambda r: r["inKraftVon"])
    units = {r["id"]: units_of(read(r)) for r in versions}
    had = [r for r in versions if not r["inFassung"] and target[1:] in units[r["id"]]]
    now = next((r for r in versions if r["inFassung"]), None)
    same = sorted({u[0] or "" for u in units[now["id"]] if u[1:] == target[2:]}) if now and target[2] else []
    return {"targetDocument": now and now["id"], "targetInForceSince": now and now["inKraftVon"],
            "lastVersionWithTarget": had[-1] and {"document": had[-1]["id"], "until": had[-1]["inKraftBis"]} if had else None,
            "sameNumberElsewhere": show((target[0], same[0] or None, *target[2:])) if len(same) == 1 else None}


def selftest():
    """Der Leser muss bekannte Ketten richtig zerlegen und die fehlenden Ziele der fremden Befunde selbst finden."""
    units = {"4": {("1", None, None)}, "167": set(), "168": set(), "169": set()}
    for text, expected in (
            ("§§ 35 Abs. 1 Z 4, 36 Abs. 1 Z 4, 7 oder 8 und", ["35/1/4/", "36/1/4/", "36/1/7/", "36/1/8/"]),
            ("§§ 4 Abs. 1 bzw. 167 bis 169 oder", ["4/1//", "167///", "168///", "169///"]),
            ("§ 54 Abs. 1 und Abs. 2 letzter Satz sowie 223 Abs. 1 und", ["54/1//", "54/2//", "223/1//"]),
            ("Abs. 4 Z 1 lit. a oder b in Verbindung stehen", ["/4/1/a", "/4/1/b"]),
            ("§§. 35 Abs. 1 und 36 Abs. 2 und", ["35/1//", "36/2//"]),
            ("Z 2 bis 4 genannten", ["//2/", "//3/", "//4/"])):
        got = ["/".join(v or "" for v in path) for path in parse_chain(text, 0, units, [])[0]]
        if got != expected:
            raise ValueError(f"Gegenprobe der Verweisketten fehlgeschlagen: {text}: {got}")
    records = json.loads((ROOT / "sources/fremdbefunde/capture.json").read_text(encoding="utf-8"))["records"]
    claims = json.loads((ROOT / "reports/fremdbefunde.json").read_text(encoding="utf-8"))["results"]
    found = set()
    for law in {r["law"] for r in records}:
        references, units, _ = collect([r for r in records if r["law"] == law], law)
        found |= {(law, show((*r["source"][:3], None))) for r in references
                  if r["kind"] == "plain" and r["target"][0] in units and not exists(r["target"], units)}
    absent = {(c["law"], c["source"]) for c in claims if c["verdict"] == "absent"}
    if found != absent:
        raise ValueError(f"Gegenprobe an den fremden Befunden: gefunden {sorted(found)}, erwartet {sorted(absent)}")
    return len(absent)


def code(place):
    """Wie `Stelle.code` in Lean."""
    result = 0
    for part in place:
        stem, suffix = re.fullmatch(r"(\d*)([a-z]*)", part or "").groups()
        result = result * 2 ** 32 + key_number((stem or "0") + suffix)
    return result


def write_lean(law, references, units, target):
    places = sorted({(key, *unit) for key, found in units.items() for unit in found if any(unit)}, key=code)
    if len({code(p) for p in places} | {code(r["target"]) for r in references}) != \
            len(set(places) | {r["target"] for r in references}):
        raise ValueError(f"{law}: Zwei Stellen haben dieselbe Zahl.")

    def ref(r):
        return f"⟨{lean_string(show(r['source']))}, ⟨{', '.join(lean_string(v or '') for v in r['target'])}⟩⟩"
    dangling = [r for r in references if not exists(r["target"], units)]
    target.write_text(f"""import AustrianLegalLean.Statutes.FineReferences

/-!
ERZEUGT durch scripts/fine_references.py – nicht von Hand ändern.
{law}: {len(references)} innere Verweise auf Absätze, Ziffern und Buchstaben, geprüft gegen die {len(places)}
bezeichneten Stellen der geltenden Fassung. Gesammelt und eingeordnet hat sie das Skript.
-/
namespace AustrianLegalLean.FineRefs.{LAWS[law]}

open AustrianLegalLean.Refs

set_option maxRecDepth 65536
set_option maxHeartbeats 4000000

/-- Die Zahlen der geltenden Absätze, Ziffern und Buchstaben (`Stelle.code`) als Suchbaum. -/
def units : Tree := {balanced_tree([code(p) for p in places])}

/-- Innere Verweise: Fundstelle und Ziel. -/
def references : List FineRef := [
  {(","+chr(10)+"  ").join(ref(r) for r in references)}]

/-- Verweise, deren Ziel es in der geltenden Fassung nicht gibt. -/
def dangling : List FineRef := [{(","+chr(10)+"  ").join(ref(r) for r in dangling)}]

theorem units_sorted : units.ok none none = true := by decide

/-- Genau diese Verweise finden ihr Ziel nicht. -/
theorem dangling_exact : references.filter (fun r => !units.contains r.target.code) = dangling := by decide

/-- Jeder andere Verweis nennt eine geltende Stelle. -/
theorem everyReference : ∀ r ∈ references, r.target.code ∈ units.toList ∨ r ∈ dangling :=
  resolved_or_dangling units references dangling units_sorted dangling_exact

end AustrianLegalLean.FineRefs.{LAWS[law]}
""", encoding="utf-8")
    return len(places), dangling


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("directory", type=Path, help="Verzeichnis für die Lean-Dateien")
    parser.add_argument("--reports", type=Path, default=ROOT / "reports", help="Verzeichnis für den Bericht")
    parser.add_argument("-v", "--verbose", action="store_true", help="einzelne Verweise ausgeben")
    args = parser.parse_args()
    confirmed = selftest()
    laws = []
    for source in json.loads((ROOT / "sources/manifest.json").read_text(encoding="utf-8"))["sources"]:
        law = source.get("abbreviation")
        if law not in LAWS:
            continue
        records = load_capture(source)["records"]
        references, units, reread = collect(records, law.split(" ")[0])
        plain = [r for r in references if r["kind"] == "plain"]
        places, dangling = write_lean(law, plain, units, args.directory / f"{LAWS[law]}Fine.lean")
        laws.append({"law": law, "sourceId": source["id"], "total": len(references), "plain": len(plain), "units": places,
                     "kinds": dict(Counter(r["kind"] for r in references)),
                     "readAsParagraph": len(reread),
                     "dangling": [{"source": show(r["source"]), "document": r["document"], "target": show(r["target"]),
                                   "quote": r["quote"], **history(records, r["target"])} for r in dangling]})
        print(f"{law}: {len(references)} feine Verweise, davon {len(plain)} innere geprüft; ohne Ziel: {len(dangling)}.")
        if args.verbose:
            for d in laws[-1]["dangling"]:
                print("  ", json.dumps(d, ensure_ascii=False))
            for r in reread:
                if number(r["read"][2:]) <= 30:
                    print("   umgedeutet", r)
    (args.reports / "verweise-fein.json").write_text(json.dumps({"basis": "mechanical", "selftestForeignFindings": confirmed, "laws": laws},
                                 ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError) as error:
        print(f"{type(error).__name__}: {error}", file=sys.stderr)
        raise SystemExit(1)

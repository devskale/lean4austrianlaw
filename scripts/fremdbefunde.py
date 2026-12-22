#!/usr/bin/env python3
"""Fremde Verweisbefunde nachrechnen (austrian-law-lean, Seite "Fehler").

Geprüft wird auf Absatz- und Ziffernebene am eigenen RIS-Abruf: Steht der Verweis
wörtlich in der geltenden Quelle, und gibt es sein Ziel in der geltenden Fassung und
in den früheren Fassungen des Zielparagraphen? Die Auswahl der Stellen stammt aus dem
fremden Projekt, der Text und die Prüfung nicht. Das Ergebnis ist mechanisch, kein Lean-Beweis.

  python3 scripts/fremdbefunde.py fetch [--stichtag JJJJ-MM-TT]   RIS-Abruf (Netz), legt das Archiv neu an
  python3 scripts/fremdbefunde.py check                           Prüfung am Archiv (offline)
"""
import argparse
import json
import sys
import tempfile
from datetime import date
from pathlib import Path

import fetch_sources as ris
import ris_xml

ROOT = Path(__file__).resolve().parents[1]
ARCHIVE = ROOT / "sources/fremdbefunde"
PROJECT = "https://github.com/haraldschilly/austrian-law-lean"
PROJECT_COMMIT = "88aa046"

# verdict: "absent" = das Ziel fehlt in der geltenden Fassung; "moved" = das Ziel besteht, sein früherer
# Inhalt steht aber an anderer Stelle (movedTo), der Verweis wurde nicht nachgezogen.
CLAIMS = [
    {"id": "aussstrg-131c-abs-1", "law": "AußStrG", "gesetzesnummer": "20003047",
     "source": ("§ 131c", "1", None), "quote": "einer Maßnahme zum Schutz eines Erwachsenen (§ 131a Abs. 2)",
     "target": ("§ 131a", "2", None), "verdict": "absent"},
    {"id": "epg-5-abs-2", "law": "EPG", "gesetzesnummer": "20006586",
     "source": ("§ 5", "2", None), "quote": "Das Verbot des Abs. 1 Z 2",
     "target": ("§ 5", "1", ["2"]), "verdict": "moved", "movedTo": ("1", "1"),
     "movedWords": "mit einer Person, die bereits verheiratet ist"},
    {"id": "epg-19-abs-2-z-4", "law": "EPG", "gesetzesnummer": "20006586",
     "source": ("§ 19", "2", "4"), "quote": "den Verboten des § 5 Abs. 1 Z 3 zuwider",
     "target": ("§ 5", "1", ["3"]), "verdict": "absent"},
    {"id": "teg-21-abs-2", "law": "TEG", "gesetzesnummer": "10001905",
     "source": ("§ 21", "2", None), "quote": "die Bestimmungen des § 13 Abs. 2",
     "target": ("§ 13", "2", None), "verdict": "absent"},
    {"id": "teg-23-abs-2", "law": "TEG", "gesetzesnummer": "10001905",
     "source": ("§ 23", "2", None), "quote": "Das Gericht (§ 13 Abs. 2)",
     "target": ("§ 13", "2", None), "verdict": "absent"},
    {"id": "arbvg-237-abs-6", "law": "ArbVG", "gesetzesnummer": "10008329",
     "source": ("§ 237", "6", None), "quote": "In den Fällen des Abs. 4 Z 2 bis 5",
     "target": ("§ 237", "4", ["2", "3", "4", "5"]), "verdict": "absent"},
]


def fetch(stichtag):
    wanted = {}
    for claim in CLAIMS:
        wanted.setdefault((claim["law"], claim["gesetzesnummer"]), set()).update(
            {claim["source"][0], claim["target"][0]})
    records = []
    ARCHIVE.mkdir(parents=True, exist_ok=True)
    for (law, number), paragraphs in wanted.items():
        ris.log(f"{law} ({number}): {', '.join(sorted(paragraphs))}")
        # Die Listen des ganzen Gesetzes werden vollständig gelesen, aber nicht archiviert.
        with tempfile.TemporaryDirectory() as lists:
            documents, _ = ris.capture_list(number, None, Path(lists))
        chosen = [d for d in documents if d["paragraph"] in paragraphs]
        found = {d["paragraph"] for d in chosen}
        if found != paragraphs:
            raise ValueError(f"{law}: nicht im RIS gefunden: {sorted(paragraphs - found)}")
        for document in chosen:
            document["inFassung"] = ris.in_force_on(document, stichtag)
            document["law"] = law
        records.extend(ris.capture_documents(chosen, ARCHIVE))
    laws = {d["id"]: claim["law"] for claim in CLAIMS for d in records
            if d["gesetzesnummer"] == claim["gesetzesnummer"]}
    for record in records:
        record["law"] = laws[record["id"]]
    listed = {Path(r["path"]).name for r in records}
    for stale in ARCHIVE.glob("*.xml"):
        if stale.name not in listed:
            stale.unlink()
    (ARCHIVE / "capture.json").write_text(json.dumps(
        {"provider": "RIS – Rechtsinformationssystem des Bundes, OGD-RIS API", "fassungVom": stichtag,
         "note": "Nur die Paragraphen der nachgerechneten Befunde, mit allen Fassungen. Kein Normenstand des Modells.",
         "records": records}, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


def units(record):
    """Vorhandene Absätze mit den Nummern ihrer Ziffern der ersten Ebene und deren Text."""
    document = ris_xml.parse((ROOT / record["path"]).read_bytes())
    result = {}
    for number, text, items in ris_xml.absaetze(document):
        if number == "fn":
            continue
        entry = result.setdefault(number, {"text": text, "items": {}})
        for item in items:
            if item.level <= 1 and item.symbol.rstrip(".").isalnum() and item.symbol:
                entry["items"][item.symbol.rstrip(".")] = item.text
    return result


def missing(found, absatz, numbers):
    """Welche der genannten Stellen gibt es nicht?"""
    if absatz not in found:
        return [f"Abs. {absatz}"] if numbers is None else [f"Abs. {absatz} Z {n}" for n in numbers]
    return [f"Abs. {absatz} Z {n}" for n in (numbers or []) if n not in found[absatz]["items"]]


def check(reports):
    capture = json.loads((ARCHIVE / "capture.json").read_text(encoding="utf-8"))
    records = capture["records"]
    for record in records:
        data = (ROOT / record["path"]).read_bytes()
        if ris.sha256(data) != record["sha256"]:
            raise ValueError(f"Abweichende Prüfsumme: {record['id']}")
        if record["inFassung"] != ris.in_force_on(record, capture["fassungVom"]):
            raise ValueError(f"Zeitgrenzen passen nicht zum Stichtag: {record['id']}")
    results = []
    for claim in CLAIMS:
        def versions(paragraph):
            return sorted((r for r in records if r["law"] == claim["law"] and r["paragraph"] == paragraph),
                          key=lambda r: r["inKraftVon"])

        def current(paragraph):
            inside = [r for r in versions(paragraph) if r["inFassung"]]
            if len(inside) != 1:
                raise ValueError(f"{claim['id']}: {paragraph} hat {len(inside)} geltende Dokumente")
            return inside[0]
        (s_par, s_abs, s_nr), (t_par, t_abs, t_nrs) = claim["source"], claim["target"]
        source, target = current(s_par), current(t_par)
        quoted = ris_xml.matches_excerpt(ris_xml.parse((ROOT / source["path"]).read_bytes()),
                                         {"excerpt": claim["quote"], "absatz": s_abs, "nummer": s_nr})
        now = units(target)
        gone = missing(now, t_abs, t_nrs)
        earlier = [r for r in versions(t_par) if not r["inFassung"] and not missing(units(r), t_abs, t_nrs)]
        last = earlier[-1] if earlier else None
        if claim["verdict"] == "absent":
            confirmed = quoted and bool(gone)
        else:
            to_abs, to_nr = claim["movedTo"]
            words = claim["movedWords"]
            confirmed = (quoted and not gone and last is not None
                         and words in units(last)[t_abs]["items"][t_nrs[0]]
                         and words not in now[t_abs]["items"][t_nrs[0]]
                         and words in now[to_abs]["items"].get(to_nr, ""))
        results.append({
            "id": claim["id"], "law": claim["law"], "confirmed": confirmed, "verdict": claim["verdict"],
            "quote": claim["quote"], "quoteFound": quoted,
            "source": f"{s_par} Abs. {s_abs}" + (f" Z {s_nr}" if s_nr else ""), "sourceDocument": source["id"],
            "target": f"{t_par} Abs. {t_abs}" + (f" Z {t_nrs[0]}" if t_nrs else "")
                      + (f" bis {t_nrs[-1]}" if t_nrs and len(t_nrs) > 1 else ""),
            "targetDocument": target["id"], "targetInForceSince": target["inKraftVon"], "missing": gone,
            "lastVersionWithTarget": last and {"document": last["id"], "until": last["inKraftBis"]},
            "currentUnits": {f"Abs. {a}" if a else "ohne Absatz": sorted(u["items"]) for a, u in now.items()}})
    report = {"project": PROJECT, "projectCommit": PROJECT_COMMIT, "basis": "mechanical",
              "fassungVom": capture["fassungVom"], "documents": len(records), "results": results}
    (reports / "fremdbefunde.json").write_text(json.dumps(report, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    failed = [r["id"] for r in results if not r["confirmed"]]
    print(f"Fremde Befunde: {len(results) - len(failed)} von {len(results)} Verweisstellen am eigenen RIS-Abruf "
          f"vom {capture['fassungVom']} bestätigt.")
    if failed:
        raise SystemExit(f"Nicht bestätigt: {', '.join(failed)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("command", choices=["fetch", "check"])
    parser.add_argument("--stichtag", default=date.today().isoformat())
    parser.add_argument("--reports", type=Path, default=ROOT / "reports", help="Verzeichnis für den Bericht")
    args = parser.parse_args()
    if args.command == "fetch":
        fetch(args.stichtag)
    check(args.reports)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError) as error:
        print(f"{type(error).__name__}: {error}", file=sys.stderr)
        raise SystemExit(1)

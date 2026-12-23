#!/usr/bin/env python3
"""Vergaberecht als einfache Dateien ausgeben, damit andere Programme es ohne RIS-XML lesen können.

Quelle ist allein das Archiv (sources/originals). Je Vorschrift entstehen in reports/gesetze/:
  <kennung>.json  alle Fassungen jedes Paragraphen mit Geltungszeitraum, gegliedert nach Absätzen
  <kennung>.md    die Fassung vom Stichtag des Archivs zum Lesen
dazu index.json mit Stand, Umfang und Adresse jeder Datei. Nie von Hand ändern.
"""

import json
import re
import sys
from pathlib import Path

import ris_xml
from fetch_sources import MANIFEST, ROOT, load_capture, slug

# Vorschriften des Vergaberechts im Archiv, nach Gesetzesnummer.
VERGABERECHT = {"20010295", "20010294", "20007693", "20011618",
                "20010829", "20011760", "20012435", "20013245", "20013246"}
SEITEN = "https://devskale.github.io/lean4austrianlaw/reports/gesetze/"
HINWEIS = "Konsolidierte Fassung des RIS; rechtlich nicht verbindlich. Verbindlich ist das Bundesgesetzblatt."
LIZENZ = "Quelle: Rechtsinformationssystem des Bundes (RIS), Bundeskanzleramt, CC BY 4.0"


def reihenfolge(eintrag):
    """Zuerst der Kopf (§ 0) und die Paragraphen, danach Artikel und Anlagen; je Einheit nach Geltung."""
    art, zahl, rest = re.match(r"(\D*)(\d*)(.*)", eintrag["bezeichnung"]).groups()
    rang = {"§": 0, "Art.": 1, "Anl.": 2}.get(art.strip(), 3)
    return rang, int(zahl or 0), rest, eintrag["ab"] or "", eintrag["dokument"]


def einheit(record, directory):
    document = ris_xml.parse((directory / f'{record["id"]}.xml').read_bytes())
    absaetze = []
    for nummer, text, punkte in ris_xml.absaetze(document):
        absatz = {"nr": nummer, "text": text}
        if punkte:
            absatz["punkte"] = [{"ebene": p.level, "zeichen": p.symbol, "text": p.text} for p in punkte]
        absaetze.append(absatz)
    ab, bis = record["inKraftVon"], record["inKraftBis"]
    return {
        "bezeichnung": record["paragraph"],
        "dokument": record["id"],
        "titel": ris_xml.paragraph_heading(document),
        "ab": ab,
        "bis": bis,
        "amStichtag": record["inFassung"],
        "text": ris_xml.norm_text(document),
        "absaetze": absaetze,
    }


def markdown(kopf, einheiten):
    zeilen = [f'# {kopf["titel"]} ({kopf["abkuerzung"]})', "",
              f'Fassung vom {kopf["stand"]}. {HINWEIS} {LIZENZ}.', ""]
    for e in einheiten:
        if not e["amStichtag"]:
            continue
        zeilen += [f'## {e["bezeichnung"]} {e["titel"]}'.rstrip(), ""]
        for a in e["absaetze"]:
            nummer = f'({a["nr"]}) ' if a["nr"] and a["nr"] != "fn" else ""
            zeilen += [f'{nummer}{a["text"]}'.strip(), ""]
            for p in a.get("punkte", []):
                if p["zeichen"]:
                    zeilen.append(f'{"  " * max(p["ebene"] - 1, 0)}- {p["zeichen"]} {p["text"]}'.rstrip())
                else:  # Schlusssatz nach der Aufzählung oder Tabelle
                    zeilen += ["", p["text"], ""]
            if a.get("punkte"):
                zeilen.append("")
        if not e["absaetze"] and e["text"]:
            zeilen += [e["text"], ""]
    return "\n".join(zeilen).rstrip() + "\n"


def main():
    ziel = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "reports/gesetze"
    ziel.mkdir(parents=True, exist_ok=True)
    quellen = [s for s in json.loads(MANIFEST.read_text(encoding="utf-8"))["sources"]
               if s["role"] == "normative_source" and not s.get("bundesland") and s["gesetzesnummer"] in VERGABERECHT]
    # Liegen mehrere Abrufe einer Vorschrift im Archiv, gilt der juengste.
    juengste = {}
    for s in sorted(quellen, key=lambda s: s["fassungVom"]):
        juengste[s["gesetzesnummer"]] = s
    if fehlt := VERGABERECHT - set(juengste):
        raise SystemExit(f"Nicht im Archiv: Gesetzesnummer {sorted(fehlt)}")
    index, namen = [], {"index.json"}
    for s in sorted(juengste.values(), key=lambda s: s["abbreviation"]):
        name = slug(s["abbreviation"])
        einheiten = sorted((einheit(r, ROOT / s["directory"]) for r in load_capture(s)["records"]), key=reihenfolge)
        kopf = {"kennung": name, "titel": " ".join(s["law"].split()), "abkuerzung": s["abbreviation"],
                "gesetzesnummer": s["gesetzesnummer"], "stammfassung": s["stammfassung"], "stand": s["fassungVom"],
                "archiv": s["id"], "sammelhash": s["aggregateSha256"], "hinweis": HINWEIS, "quelle": LIZENZ}
        am_stichtag = sum(e["amStichtag"] for e in einheiten)
        if len(einheiten) != s["documents"] or am_stichtag != s["fassungDocuments"]:
            raise SystemExit(f'{s["id"]}: Zahl der Einheiten weicht vom Manifest ab.')
        (ziel / f"{name}.json").write_text(
            json.dumps({"schemaVersion": 1, **kopf, "einheiten": einheiten}, ensure_ascii=False, indent=0) + "\n", encoding="utf-8")
        (ziel / f"{name}.md").write_text(markdown(kopf, einheiten), encoding="utf-8")
        namen |= {f"{name}.json", f"{name}.md"}
        index.append({**{k: kopf[k] for k in ("kennung", "titel", "abkuerzung", "gesetzesnummer", "stand", "archiv")},
                      "einheitenAmStichtag": am_stichtag, "alleFassungen": len(einheiten),
                      "json": f"{SEITEN}{name}.json", "markdown": f"{SEITEN}{name}.md"})
    (ziel / "index.json").write_text(json.dumps({"schemaVersion": 1, "hinweis": HINWEIS, "quelle": LIZENZ, "gesetze": index},
                                                ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    for alt in ziel.iterdir():
        if alt.name not in namen:
            raise SystemExit(f"Unerwartete Datei: {alt}")
    print(f"Vergaberecht: {len(index)} Vorschriften nach {ziel} ausgegeben.")


if __name__ == "__main__":
    main()

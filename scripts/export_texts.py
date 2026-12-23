#!/usr/bin/env python3
"""Vergaberecht als einfache Dateien ausgeben, damit andere Programme es ohne RIS-XML lesen können.

Quelle ist allein das Archiv (sources/originals). Je Vorschrift entstehen in reports/gesetze/:
  <kennung>.json  alle Fassungen jedes Paragraphen mit Geltungszeitraum, gegliedert nach Absätzen;
                  das Format steht in docs/quellen.md
  <kennung>.md    die Fassung vom Stichtag des Archivs zum Lesen
dazu index.json mit Stand, Umfang und Adresse jeder Datei. Nie von Hand ändern.
"""

import json
import re
import sys
import xml.etree.ElementTree as ET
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


def vorspann(data):
    """Langtitel und Promulgationsklausel aus dem Dokumentkopf (§ 0)."""
    langtitel, klausel = [], []
    for element in ET.fromstring(data).iter(f"{ris_xml.NAMESPACE}absatz"):
        ziel = {"langtitel": langtitel, "prae_promul": klausel}.get(element.get("ct"))
        if ziel is not None and (text := ris_xml.element_text(element)):
            ziel.append(text)
    return (langtitel[0] if langtitel else ""), " ".join(klausel)


def absaetze_aus_bloecken(document):
    """Absätze von Anlagen und § 0: Listen und Tabellen stehen dort oft ohne Absatz davor, Zwischentitel gliedern."""
    ergebnis, haupttitel, titel, offen = [], [], [], None
    for block in document["blocks"]:
        if block.kind == "heading":
            if re.fullmatch(r"(Anhang|Anlage) \w+", ris_xml.normalized(block.text)):
                continue  # nur die Nummer der Anlage
            # Der Titel der Anlage steht als Gliederungsüberschrift am Anfang, Zwischentitel folgen.
            (haupttitel if not ergebnis and not titel and (block.typ == "anlage" or block.typ in ris_xml.GLIEDERUNG)
             else titel).append(block.text)
            offen = None
            continue
        if block.kind == "absatz" and block.text:
            text = ris_xml.normalized(block.text)
            treffer = re.match(r"^\((\d+[a-z]?)\) ", text)
            offen = {"nr": treffer[1] if treffer else None, "text": text[treffer.end():] if treffer else text, "punkte": []}
        elif block.kind in {"liste", "table", "schluss"}:
            punkte = [{"ebene": p.level, "zeichen": p.symbol, "text": p.text} for p in block.items]
            if block.text:
                punkte.insert(0, {"ebene": 0, "zeichen": "", "text": block.text})
            if offen is None:
                offen = {"nr": None, "text": "", "punkte": []}
            else:
                offen["punkte"] += punkte
                continue
            offen["punkte"] = punkte
        else:
            continue
        if titel:
            offen["ueberschrift"], titel = " ".join(titel), []
        ergebnis.append(offen)
    return ergebnis, " ".join(haupttitel)


def absaetze_aus_paragraph(document):
    return [{"nr": nummer, "text": text, "punkte": [{"ebene": p.level, "zeichen": p.symbol, "text": p.text} for p in punkte]}
            for nummer, text, punkte in ris_xml.absaetze(document)]


def mit_nummern(absaetze):
    teile = []
    for a in absaetze:
        teile += [f'({a["nr"]})' if a["nr"] and a["nr"] != "fn" else "", a["text"]]
        for p in a["punkte"]:
            teile += [p["zeichen"], p["text"]]
    return " ".join(t for t in teile if t)


def zeichen(text):
    """Nur Buchstaben und Ziffern, für den Vergleich zweier Fassungen desselben Textes."""
    return re.sub(r"[\W_]+", "", text)


def einheit(record, directory):
    data = (directory / f'{record["id"]}.xml').read_bytes()
    document = ris_xml.parse(data)
    bezeichnung = record["paragraph"]
    titel, text = ris_xml.paragraph_heading(document), ris_xml.norm_text(document)
    if bezeichnung == "§ 0" or bezeichnung.startswith("Anl"):
        absaetze, haupttitel = absaetze_aus_bloecken(document)
        if bezeichnung == "§ 0":
            titel, klausel = vorspann(data)
            if not text:
                text = klausel or titel
        else:
            titel = haupttitel or titel
            text = text or titel  # Anlage 12 des BVergG 2018 besteht nur aus ihrem Titel
        absaetze = absaetze or [{"nr": None, "text": text, "punkte": []}]
    else:
        absaetze = absaetze_aus_paragraph(document)
    # Nichts darf fehlen: Die Absätze ergeben zusammen den Text der Einheit.
    ganz = "".join((f'({a["nr"]})' if a["nr"] and a["nr"] != "fn" else "") + a["text"] + "".join(p["text"] for p in a["punkte"])
                   for a in absaetze)
    if not text or zeichen(ganz) != zeichen(re.sub(r"^§ \d+[a-z]*\. ", "", text)):
        raise ValueError(f'{record["id"]} ({bezeichnung}): Text leer oder Absätze unvollständig.')
    return {
        "bezeichnung": bezeichnung,
        "dokument": record["id"],
        "titel": titel,
        "gliederung": [],
        "ab": record["inKraftVon"],
        "bis": record["inKraftBis"] or None,
        "amStichtag": record["inFassung"],
        "text": text,
        "textMitNummern": mit_nummern(absaetze),
        "absaetze": [{k: v for k, v in a.items() if k != "punkte" or v} for a in absaetze],
        "_stufen": [b.text for b in ris_xml.structure(document)] if bezeichnung.startswith("§") else [],
    }


STUFEN = ("Teil", "Hauptstück", "Abschnitt", "Unterabschnitt")


def gliedern(einheiten, stichtag):
    """Teil, Hauptstück, Abschnitt je Paragraph. Das RIS nennt sie nur beim ersten Paragraphen; sie gelten bis zur nächsten."""
    def am(tag):
        return [e for e in einheiten if e["bezeichnung"].startswith("§") and e["bezeichnung"] != "§ 0"
                and e["ab"] <= tag and (not e["bis"] or tag <= e["bis"])]

    def lauf(reihe):
        stand, aus = {}, {}
        for e in reihe:
            stufe = None
            for text in e["_stufen"]:
                treffer = re.match(r"^\d+[a-z]?\. (Teil|Hauptstück|Abschnitt|Unterabschnitt)\b", text)
                if treffer:
                    stufe = STUFEN.index(treffer[1])
                    stand = {s: t for s, t in stand.items() if s < stufe} | {stufe: text}
                elif stufe is not None:
                    stand[stufe] += f" {text}"
            aus[e["dokument"]] = [stand[s] for s in sorted(stand)]
        return aus

    je_tag = {}
    for e in einheiten:
        if not e["bezeichnung"].startswith("§") or e["bezeichnung"] == "§ 0":
            continue
        tag = stichtag if e["amStichtag"] else e["ab"]
        if tag not in je_tag:
            je_tag[tag] = lauf(am(tag))
        if e["dokument"] not in je_tag[tag]:  # nie in Kraft getretene Fassung: an die Stelle ihres Paragraphen setzen
            andere = [a for a in am(tag) if a["bezeichnung"] != e["bezeichnung"]]
            je_tag[tag] = je_tag[tag] | {e["dokument"]: lauf(sorted([*andere, e], key=reihenfolge))[e["dokument"]]}
        e["gliederung"] = je_tag[tag][e["dokument"]]
    for e in einheiten:
        del e["_stufen"]


def markdown(kopf, einheiten):
    zeilen = [f'# {kopf["titel"]} ({kopf["abkuerzung"]})', "",
              f'Fassung vom {kopf["stand"]}. {HINWEIS} {LIZENZ}.', ""]
    for e in einheiten:
        if not e["amStichtag"]:
            continue
        zeilen += [f'## {e["bezeichnung"]} {e["titel"]}'.rstrip(), ""]
        for a in e["absaetze"]:
            if a.get("ueberschrift"):
                zeilen += [f'### {a["ueberschrift"]}', ""]
            nummer = f'({a["nr"]}) ' if a["nr"] and a["nr"] != "fn" else ""
            if a["text"]:
                zeilen += [f'{nummer}{a["text"]}'.strip(), ""]
            for p in a.get("punkte", []):
                if p["zeichen"]:
                    zeilen.append(f'{"  " * max(p["ebene"] - 1, 0)}- {p["zeichen"]} {p["text"]}'.rstrip())
                else:  # Schlusssatz nach der Aufzählung oder Tabelle
                    zeilen += ["", p["text"], ""]
            if a.get("punkte"):
                zeilen.append("")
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
        gliedern(einheiten, s["fassungVom"])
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
